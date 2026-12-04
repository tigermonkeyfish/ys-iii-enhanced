#!/usr/bin/env python3
"""Build the patched disc from your own dump.

    python3 tools/mkdisc.py [OUTDIR]        default OUTDIR: dist/disc

Reads .local/disc.cue and its track files. Assembles the stub, the boot test,
the disc modules and any Arcade Card module with pceas (from the PATH, or the
file named by the environment variable PCEAS), checks hook-site digests,
re-encodes EDC/ECC of every changed sector, and writes OUTDIR (plus
OUTDIR.store.json and OUTDIR-store when a release manifest pin is configured).
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import disc  # noqa: E402

RAW, USER, MIRROR = 2352, 2048, 12288      # raw and user bytes a sector; copy spacing
PCEAS = os.environ.get("PCEAS") or shutil.which("pceas") or "pceas"
CFG = json.loads((ROOT / "src/modules.json").read_text())
SITES = {k: (v["sector"], v["offset"], v["sha256_16"]) for k, v in CFG["hook_sites"].items()}
HOOKS = (("block_load", "areaload"), ("row_draw", "rowstub"), ("vsync_wait", "waitfix"), ("satb_req", "satstub"), ("satb_wait", "satwait"), ("vram_alloc", "allocstub"), ("satb_top", "objpass"), ("obj_emit", "objslot"))
HALTSEC, SLOT = 158, 4
FREE = {162} | set(range(177, 179)) | set(range(190, 194)) | set(range(213, 226)) | set(range(242, 258)) | set(range(438, 450))
FREE_TAIL = set(range(12000, 12264))               # Copy-0-only module sectors inside free_runs.pregen_store
RUN1, RUN2 = (0x6BA, 0x800), (0x1F47, 0x2000)     # own: stub byte offsets in resident bank
SBPART, SBPART2 = (0x2400, 0x2800), (0x4800, 0x4C00)     # own: stub bank image offsets
HALTMAX, PGFLAG_OFF = 0x400, 0x3FF
SBPIECE, SBRA = (0x6D0, 0x800), (0x000, 0x400)     # own: stub bank module piece and resident area offsets
SBANK = 0x7D
COLD, COLD3, COLD4 = 2, 3, 4
CHUNK3B, CHUNK4B, CHUNK5B, CHUNK6B, CHUNK7B = 3, 4, 5, 6, 7
CODE_BANKS = {0x7A, 0x7B, 0x7C, 0x7D, 0x7E, 0x7F}        # own: CD RAM code bank pool
DATA_BANKS = set(range(0x69, 0x7B))                # own: CD RAM data bank range
WIDE = 0x68
CARD_M = {0x69} | set(range(0x6B, 0x77))           # own: module bank window range
CARD_MAXBANKS = 8
CARDSYMS = "CMSEC = 0\n"


def user_bytes(trk, sector, off, n):
    out = b""
    while n > 0:
        k = min(n, USER - off)
        base = sector * RAW + 16
        out += bytes(trk[base + off:base + off + k])
        n, sector, off = n - k, sector + 1, 0
    return out


def put(trk, sector, off, data, changed):
    i = 0
    while i < len(data):
        k = min(len(data) - i, USER - off)
        base = sector * RAW + 16
        trk[base + off:base + off + k] = data[i:i + k]
        changed.add(sector)
        i, sector, off = i + k, sector + 1, 0


def mod_spans(m, rblob):
    """Return [(label, sector_range, payload)] of every sector span placed for module m."""
    spans = [("sector", range(m["sector"], m["sector"] + m["count"]), rblob + bytes(m["count"] * USER - len(rblob)))]
    for ck, sk, lbl in (("_cold", "sector2", "cold bank"), ("_cold3", "sector3", "second cold bank"), ("_cold4", "sector4", "third cold bank")):
        if m.get(ck):
            spans.append((lbl, range(m[sk], m[sk] + SLOT), m[ck] + bytes(SLOT * USER - len(m[ck]))))
    if m.get("_self_cold"):
        spans.append(("self_cold", range(m["self_cold"], m["self_cold"] + SLOT), m["_self_cold"] + bytes(SLOT * USER - len(m["_self_cold"]))))
    if m.get("_self_cold2"):
        spans.append(("self_cold2", range(m["self_cold2"], m["self_cold2"] + SLOT), m["_self_cold2"] + bytes(SLOT * USER - len(m["_self_cold2"]))))
    if m.get("chunk"):
        spans.append(("chunk", range(m["chunk"], m["chunk"] + 1), m["_chunk"]))
    if m.get("chunk2"):
        spans.append(("chunk2", range(m["chunk2"], m["chunk2"] + 1), m["_chunk2"] + bytes(USER - len(m["_chunk2"]))))
    for ck in ("chunk3", "chunk4", "chunk5", "chunk6", "chunk7"):
        if m.get(ck):
            spans.append((ck, range(m[ck], m[ck] + 2), m["_" + ck] + bytes(2 * USER - len(m["_" + ck]))))
    return spans


def assemble(src, build, banks=None, defs=None):
    """Assemble src in build/. defs overrides matching top-level equate assignments."""
    build.mkdir(parents=True, exist_ok=True)
    asm = build / Path(src).name
    text = Path(src).read_text()
    for name, value in (defs or {}).items():
        text, n = re.subn(rf"^({re.escape(name)}\s*=\s*)\S+", rf"\g<1>{value}", text, flags=re.M)
        assert n <= 1, f"{name} defined {n} times in {src}"
    asm.write_text(text)
    if not shutil.which(PCEAS):
        sys.exit("pceas not found: put it on the PATH or name it in PCEAS (see README.md)")
    r = subprocess.run([PCEAS, "-s", "--raw", asm.name], cwd=build, capture_output=True, text=True)
    if r.returncode or "error" in (r.stdout + r.stderr).lower():
        sys.exit(r.stdout + r.stderr)
    if banks is not None:
        for m in re.finditer(r"^BANK \$([0-9A-Fa-f]+)\s+(\d+)\s*/\s*(\d+)", r.stdout, re.M):
            banks[int(m[1], 16)] = (int(m[2]), int(m[3]))
    img = (build / asm.with_suffix(".pce").name).read_bytes()
    sym, const = {}, {}
    for line in (build / asm.with_suffix(".sym").name).read_text().splitlines():
        p = line.split()
        if len(p) >= 3 and re.fullmatch(r"[0-9a-fA-F]{2}", p[0]):
            sym[p[2]] = int(p[1], 16)
        elif len(p) >= 3 and p[0] == "-" and re.fullmatch(r"[0-9a-fA-F]+", p[1]):
            const[p[2]] = int(p[1], 16)
    return img, {**const, **sym}


def stub_local(build, glob, loc, name="disc_boot"):
    cur = None
    for line in (build / f"{name}.sym").read_text().splitlines():
        p = line.split()
        if len(p) >= 3 and re.fullmatch(r"[0-9a-fA-F]{2}", p[0]):
            if not p[2].startswith("."):
                cur = p[2]
            elif cur == glob and p[2] == loc:
                return int(p[1], 16)
    sys.exit(f"stub: no local label {glob}/{loc}")


def card_sum(b):
    s1 = s2 = 0
    for g in range(8):
        a = c = 0
        for y in range(256):
            for p in range(4):
                v = a + b[g * 1024 + p * 256 + y] + c
                a, c = v & 0xFF, v >> 8
        s1 = (s1 + a + c) & 0xFF
        s2 = (s2 + s1) & 0xFF
    return s1 | s2 << 8


def fsum(data):
    s1 = s2 = 0
    for b in data:
        s1 = (s1 + b) & 0xFF
        s2 = (s2 + s1) & 0xFF
    return bytes((s1, s2))


def site_proofs(m, blob, trk, simg, build):
    rs = m.get("ram_sites", {})

    def site(name):
        sec, off, sha = (rs[name]["sector"], rs[name]["offset"], rs[name]["sha256_16"]) if name in rs else SITES[name]
        assert hashlib.sha256(user_bytes(trk, sec, off, 16)).hexdigest().startswith(sha), f"{m['name']}: site {name} at {sec}:{off} differs"
        return sec, off

    for name in rs:
        site(name)
    blob = bytearray(blob)
    for name, (label, k, n) in m.get("site_sums", {}).items():
        sec, off = site(name)
        a = m["_sym"][label] - 0xA000 + k
        assert 0 < n <= 16 and a + 2 <= len(blob) and not any(blob[a:a + 2]), f"{m['name']}: reserve {label}+{k} not empty"
        blob[a:a + 2] = fsum(user_bytes(trk, sec, off, n))
    for name, v in m.get("site_instr", {}).items():
        sec, off = site(name)
        if v[0] == "jsr":
            t = m["_sym"][v[1]]
            made = bytes([0x20, t & 0xFF, t >> 8])
        else:
            a = stub_local(build, v[1], v[2]) - 0x4000
            made = bytes(simg[a:a + 3])
        assert made == user_bytes(trk, sec, off, 3), f"{m['name']}: site {name} mismatch"
    return bytes(blob)


def overflow_check(m, banks):
    name = m["name"]
    over = {b: u for b, (u, _f) in banks.items() if u and b > (2 if m.get("self_cold2") else (1 if m.get("chunk") or m.get("self_cold") else 0))
            and not (b == COLD and m.get("bank2")) and not (b == COLD3 and m.get("bank3"))
            and not (b == CHUNK3B and m.get("chunk3")) and not (b == CHUNK4B and m.get("chunk4"))
            and not (b == CHUNK5B and m.get("chunk5")) and not (b == CHUNK6B and m.get("chunk6"))
            and not (b == CHUNK7B and m.get("chunk7"))
            and not (b in (CHUNK7B + 1, CHUNK7B + 2, CHUNK7B + 3, CHUNK7B + 4) and m.get("chunk7"))
            and not (b == COLD4 and m.get("bank4"))}
    assert not over, f"{name}: code or data runs past bank limit in {sorted(over)}"
    if m.get("chunk") and 1 in banks:
        lim = 0x1000 if m.get("chunk2") else 0x800
        assert banks[1][0] <= lim, f"{name}: second bank over {lim}"


def module_blob(m, build):
    banks = {}
    pdefs = dict(m.get("_pdefs", {}))
    img, sym = assemble(ROOT / m["source"], build, banks, pdefs)

    def ovl(bk, org_k, len_k):
        org, n = sym[org_k], sym[len_k]
        assert n % 256 == 0 and 0 < n and (org & 0x1FFF) + n <= 0x2000
        return img[bk * 0x2000 + (org & 0x1FFF):bk * 0x2000 + (org & 0x1FFF) + n], org, n

    ovs = [(k, b, o, l, s_) for k, b, o, l, s_ in (("chunk5", CHUNK5B, "C6RAM", "C6LEN", "C6SUM"),
                                                  ("chunk6", CHUNK6B, "C7RAM", "C7LEN", "C7SUM"),
                                                  ("chunk7", CHUNK7B, "C8RAM", "C8LEN", "C8SUM")) if m.get(k)]
    defs = dict(pdefs)
    if "CBKEY" in sym and sym["CBKEY"] == 0:
        cbkey = int.from_bytes(hashlib.sha256(img).digest()[:2], "little") or 1
        defs["CBKEY"] = f"${cbkey:04X}"
        banks = {}
        img, sym = assemble(ROOT / m["source"], build, banks, defs)
    for _pass in range(4):
        want = {s_: sum(ovl(b, o, l)[0]) & 0xFFFF for _k, b, o, l, s_ in ovs}
        if "C6SUM1" in sym and any(k == "chunk5" for k, *_ in ovs):
            want["C6SUM1"] = sum(ovl(CHUNK5B, "C6RAM", "C6LEN")[0][:256]) & 0xFFFF
        if all(sym[s_] == w for s_, w in want.items()):
            break
        cur = dict(defs, **{s_: f"${w:04X}" for s_, w in want.items()})
        banks = {}
        img, sym = assemble(ROOT / m["source"], build, banks, cur)
    else:
        sys.exit(f"{m['name']}: overlay sums did not settle")

    for k, bk, o, l, s_ in ovs:
        ov, org, n = ovl(bk, o, l)
        bkb = img[bk * 0x2000:(bk + 1) * 0x2000] if len(img) > bk * 0x2000 else b""
        assert all(b == 0xFF for i, b in enumerate(bkb) if not (org & 0x1FFF) <= i < (org & 0x1FFF) + n)
        m["_" + k] = ov
        if k == "chunk7" and "C9LEN" in sym:
            n9 = sym["C9LEN"]
            b9 = img[(bk + 1) * 0x2000:(bk + 2) * 0x2000]
            assert n + n9 <= 0x1000 and all(b == 0xFF for i, b in enumerate(b9) if not (org & 0x1FFF) <= i < (org & 0x1FFF) + n9)
            m["_" + k] = ov + b9[org & 0x1FFF:(org & 0x1FFF) + n9].ljust(n9, b"\xff")
        if k == "chunk7" and "pgfast" in sym:
            b10 = img[(bk + 2) * 0x2000:(bk + 3) * 0x2000]
            pa, pb = (sym["cidle"] & 0x1FFF, sym["bready"] & 0x1FFF), (sym["q8hdr"] & 0x1FFF, sym["cup1"] & 0x1FFF)
            assert sym["pgfast"] == sym["cidle"] and sym["pgload"] == sym["q8hdr"] and sym["pgaend"] <= sym["bready"] and sym["pgbend"] <= sym["cup1"]
            m["_pgf"] = b10[pa[0]:pa[1]] + b10[pb[0]:pb[1]]
            m["_pgsec"], m["_pgdir"], m["_cbkey"] = sym["PGSEC"], sym["PGDIR"], sym["CBKEY"]
            if "sjt" in sym:
                b11 = img[(bk + 3) * 0x2000:(bk + 4) * 0x2000]
                o7, n7 = sym["C7RAM"] & 0x1FFF, sym["SLEN"]
                m["_seam"] = (sym["C6CH"] << 16 | 0x4000, b11[o7:o7 + n7])
                if "hjt" in sym:
                    b12 = img[(bk + 4) * 0x2000:(bk + 5) * 0x2000]
                    oh, nh = (sym["C8RAM"] + sym["C9LEN"]) & 0x1FFF, sym["HLEN"]
                    m["_seam"] = (m["_seam"][0], m["_seam"][1] + b12[oh:oh + nh])
    overflow_check(m, banks)
    first = img[:0x2000]
    blob = first[:max(i for i, b in enumerate(first) if b != 0xFF) + 1]
    assert all(blob[3 * k] == 0x4C for k in range(7)), f"{m['name']}: jump table entry invalid"
    assert len(blob) <= m["count"] * USER <= 0x2000
    print(f"module {m['name']}: block {m['block']} bank ${m['bank']:02X} sectors {m['sector']}-{m['sector'] + m['count'] - 1}: {len(blob)} bytes, bank headroom {0x2000 - len(blob)}")
    second = img[0x3800:0x4000] if len(img) > 0x3800 else b""
    third = img[0x3000:0x3800] if m.get("chunk2") and len(img) > 0x3000 else b""
    if m.get("chunk2"):
        m["_chunk2"] = third
    if m.get("chunk3"):
        m["_chunk3"] = img[0x7000:0x8000]
    if m.get("chunk4"):
        m["_chunk4"] = img[0x9000:0xA000]
        sra = img[0x8000 + SBRA[0]:0x8000 + SBRA[1]]
        sbp = img[0x8000 + SBPIECE[0]:0x8000 + SBPIECE[1]]
        if sra.count(0xFF) < len(sra):
            m["_sbra"] = sra
        if sbp.count(0xFF) < len(sbp):
            m["_sbpiece"] = sbp
    if m.get("chunk"):
        m["_chunk"] = second
    for ck, bk_idx in (("_cold", COLD), ("_cold3", COLD3), ("_cold4", COLD4)):
        need = {"_cold": "bank2", "_cold3": "bank3", "_cold4": "bank4"}[ck]
        if m.get(need):
            cb = img[bk_idx * 0x2000:(bk_idx + 1) * 0x2000]
            cb = cb[:max((i for i, b in enumerate(cb) if b != 0xFF), default=-1) + 1]
            assert cb[:1] == b"\x4C" and len(cb) <= SLOT * USER
            m[ck] = cb
    if m.get("self_cold"):
        raw1 = img[0x2000:0x4000] if len(img) >= 0x4000 else b""
        sc = raw1[:max((i for i, b in enumerate(raw1) if b != 0xFF), default=-1) + 1]
        assert sc[:1] == b"\x4C" and 0 < len(sc) < 0x2000 and len(sc) <= SLOT * USER, f"{m['name']}: self_cold bank"
        m["_self_cold"] = sc
    if m.get("self_cold2"):
        raw2 = img[0x4000:0x6000] if len(img) >= 0x6000 else b""
        sc2 = raw2[:max((i for i, b in enumerate(raw2) if b != 0xFF), default=-1) + 1]
        assert sc2[:1] == b"\x4C" and 0 < len(sc2) < 0x2000 and len(sc2) <= SLOT * USER, f"{m['name']}: self_cold2 bank"
        m["_self_cold2"] = sc2
    m["_sym"] = sym
    return blob


def card_module(m, build, simg):
    global CARDSYMS
    c = m["card"]
    defs = dict(kv.split("=", 1) for kv in m.get("set", []))
    banks = {}
    img, sym = assemble(ROOT / m["source"], build, banks, defs)
    opt = {int(e[0]): e[3].split(":")[1] for e in c["banks"] if len(e) > 3}
    kb = [(int(e[0]), int(e[1], 16), e[2]) for e in c["banks"] if not (int(e[0]) in opt and not banks.get(int(e[0]), (0, 0))[0])]
    assert 1 <= len(kb) <= CARD_MAXBANKS and kb[0][0] == 0
    parts = [bytearray(img[k * 0x2000:(k + 1) * 0x2000].ljust(0x2000, b"\xff")) for k, _r, _n in kb]
    m["_sym"] = sym
    trk0 = bytearray(disc.read_track(disc.data_track(disc.parse_cue(ROOT / ".local/disc.cue"))))
    parts[0] = bytearray(site_proofs(m, bytes(parts[0]), trk0, simg, build))
    ks, kk = sym["cmsums"] - 0xA000, sym["cmkey"] - 0xA000
    for i, p in enumerate(parts[1:]):
        parts[0][ks + 2 * i:ks + 2 * i + 2] = card_sum(p).to_bytes(2, "little")
    key = int.from_bytes(hashlib.sha256(b"".join(parts)).digest()[:2], "little") or 1
    parts[0][kk:kk + 2] = key.to_bytes(2, "little")
    s0 = card_sum(parts[0])
    image = b"".join(bytes(p) for p in parts)
    fr = CFG["free_runs"]["pregen_store"]
    n = len(kb) * SLOT
    sec = fr["sector"] + fr["count"] - n
    assert c["sector"] <= sec and sec + n == fr["sector"] + fr["count"] <= MIRROR
    run = [r for _k, r, _n in kb]
    CARDSYMS = (f"CMSEC = {sec}\nCMN = {len(kb)}\nCMBANK = ${run[0]:02X}\nCMADDR = ${c['addr']:02X}\nCMKEYA = ${sym['cmkey']:04X}\n"
                f"CMKEY = ${key:04X}\nCMSUM0 = ${s0:04X}\nCMSTG = $69\n")
    (build / "cardmod.inc").write_text(CARDSYMS)
    m["_image"], m["_cmsec"] = image, sec
    return image


def preload_syms(mods, rows, build, sym):
    q = [m for m in mods if m.get("preload")]
    if not q:
        return "PRELOAD = 0\n"
    q = q[0]
    o = [m for m in mods if m["name"] in q["preload"]][0]
    blk = q["blocks"][0]
    qrow = next(i for i, (m, b) in enumerate(rows) if m is q and b == blk)
    mrow = next(i for i, (m, b) in enumerate(rows) if m is o and b == blk)
    qsym = {}
    for line in (build / (Path(q["source"]).stem + ".sym")).read_text().splitlines():
        p = line.split()
        if len(p) >= 3 and re.fullmatch(r"[0-9a-f]{2}|-", p[0]) and re.fullmatch(r"[0-9a-f]{4}", p[1]):
            qsym[p[2]] = int(p[1], 16)
    return (f"PRELOAD = 1\nQSEC = {q['sector']}\nQBANK = ${q['bank']:02X}\nMSEC = {o['sector']}\nMBANK = ${o['bank']:02X}\nCSEC = {q['chunk2']}\n"
            f"CBK = ${q['chunk_bank']:02X}\nC4BK = ${qsym['SHBANK']:02X}\nC5BK = ${qsym['C5BANK']:02X}\nDL = ${sym['dl']:04X}\nQROW = {qrow}\nMROW = {mrow}\n"
            f"DGEN = ${sym['dgen']:04X}\nMGENA = ${qsym['mgen'] - 0xA000 + 0x8000:04X}\n"
            + (f"C6SEC = {q['chunk5']}\nC6LEN = ${qsym['C6LEN']:04X}\nC6CH = ${qsym['C6CH']:02X}\nCTIER = ${qsym['ctier']:04X}\n" if q.get("chunk5") else "C6SEC = 0\n")
            + (f"C7SEC = {q['chunk6']}\nC7LEN = ${qsym['C7LEN']:04X}\n" if q.get("chunk6") else "C7SEC = 0\n")
            + (f"C8SEC = {q['chunk7']}\nC8LEN = ${qsym['C8LEN'] + qsym.get('C9LEN', 0):04X}\n" if q.get("chunk7") else "C8SEC = 0\n")
            + (f"PGSEC = {qsym['PGSEC']}\nPGDIR = {qsym['PGDIR']}\nPGKEY = ${qsym['CBKEY']:04X}\nPGA = ${qsym['cidle']:04X}\nPGALEN = {qsym['bready'] - qsym['cidle']}\n"
               f"PGB = ${qsym['q8hdr']:04X}\nPGBLEN = {qsym['cup1'] - qsym['q8hdr']}\nBS_P5 = ${qsym['bs_p5']:04X}\nBS_PB = ${qsym['bs_pb']:04X}\nBS_LK = ${qsym['bs_lk']:04X}\n" if q.get("chunk7") and "pgfast" in qsym else "PGSEC = 0\n"))


def halt_blob(mods, build, sym, sbpart, rows, sbpart2=b"", ap=None):
    (build / "haltsyms.inc").write_text(f"SBOK = ${sym['sbok']:04X}\nSBANK = ${sym['SBANK']:02X}\nSBGO = ${sym['sbgo']:04X}\nAP_EN = ${sym['ap_en']:04X}\n" + preload_syms(mods, rows, build, sym) + CARDSYMS)
    img, _ = assemble(ROOT / "src/syscard_halt.asm", build, defs=({"AUTOPLAY": "1", "APSEC": str(ap[0]), "APN": str(ap[1])} if ap else None))
    code1 = img[0x800:0x1000].rstrip(b"\xff") if len(img) > 0x800 else b""
    code2 = img[0x1400:0x2000].rstrip(b"\xff") if len(img) > 0x1400 else b""
    code = img[:0x400].rstrip(b"\xff")
    assert code[0] == 0x4C and len(code) <= HALTMAX
    slot = code + bytes(HALTMAX - len(code)) + sbpart
    pieces = [m["_sbpiece"] for m in mods if m.get("_sbpiece")]
    if pieces:
        slot = slot + bytes(SBPIECE[0] - len(slot)) + pieces[0]
    if code1:
        slot = slot + bytes(0x800 - len(slot)) + code1
    ras = [m["_sbra"] for m in mods if m.get("_sbra")]
    if ras:
        slot = slot + bytes(0xC00 - len(slot)) + ras[0]
    if sbpart2:
        slot = slot + bytes(0x1000 - len(slot)) + sbpart2
    if code2:
        slot = slot + bytes(0x1400 - len(slot)) + code2
    return slot


def write_disc(out, cue, dt, patched_bytes):
    out.mkdir(parents=True, exist_ok=True)
    for tr in cue:
        dst = out / tr["file"].name
        if dst.exists() or dst.is_symlink():
            dst.unlink()
        if tr is dt:
            dst.write_bytes(patched_bytes)
        else:
            try:
                os.link(tr["file"], dst)
            except OSError:
                shutil.copyfile(tr["file"], dst)
    shutil.copyfile(ROOT / ".local/disc.cue", out / "disc.cue")


def build_store_disc(out, cue, dt, patched, m, pd, used=None):
    sys.path.insert(0, str(ROOT / "tools/pregen"))
    import storestep
    fr = CFG["free_runs"]["pregen_store"]
    orig = dt["file"]
    a = out / dt["file"].name
    flags = [HALTSEC + 1, HALTSEC + 1 + MIRROR]
    mf = storestep.release_manifest(str(orig), str(a), m["_cbkey"], m.get("_seam"), pd, flags, PGFLAG_OFF, (fr["sector"], fr["count"]), notice=storestep.NOTICE)
    assert not used or not (set(used) & set(range(m["_pgsec"], pd + mf["store"]["sectors"]))), "module sectors overlap PGSEC..store"
    man = out.parent / f"{out.name}.store.json"
    man.write_text(storestep.dump_manifest(mf))
    man_sha = hashlib.sha256(man.read_bytes()).hexdigest()
    want_man = CFG.get("manifest_sha256")
    if want_man and man_sha != want_man:
        sys.exit(f"manifest sha256 {man_sha} differs from expected {want_man}")
    bdir = out.parent / f"{out.name}-store"
    write_disc(bdir, cue, dt, patched)
    b = bdir / dt["file"].name
    r = subprocess.run([sys.executable, str(ROOT / "tools/pregen/storestep.py"), "--manifest", str(man), "--store", str(orig), str(b)], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"store step failed (exit {r.returncode}): {(r.stderr or r.stdout).strip()}")
    hb = hashlib.sha256(b.read_bytes()).hexdigest()
    want_b = CFG.get("store_track_sha256")
    if want_b and hb != want_b:
        sys.exit(f"store track sha256 {hb} differs from expected {want_b}")
    storestep.check_structure(str(orig), str(a), str(b), storestep.load_manifest(str(man)))
    print(f"{bdir}: store disc (sha256 {hb}); manifest {man.name} (sha256 {man_sha})")


# (sector, byte, routine, prefix, SHA-256 of the 16 original bytes there): the save routines the Autoplay's Virtual BRAM stands in for
AP_BRAM_SITES = (
    (3,    0x0c2, "write", "vbm3",  "e283898b3b640d9234803da84ed14a153c2d33ae3b54daa36402e9ff3123bd5c"),
    (3,    0x0d5, "files", "vbm3",  "abdd4f1a538202250bfe6ed1df8c1b4417c5c0faa809955695cddc1d722514b8"),
    (3,    0x0f9, "free",  "vbm3",  "a0d154a9ab8403a072c210807f3240d8def2ff7db20eb86f936512387d9fd258"),
    (3,    0x130, "files", "vbm3",  "5338222dc234fb8fccc17e0b03e4dd26bdeb690641f79809a9d05583ca9f442d"),
    (3,    0x14d, "files", "vbm3",  "3aadd0f5df022badef17de4ef886d7f56b94d80c3d52549ca1f2dfb48a80114f"),
    (9,    0x246, "read",  "vbm3",  "dfcbde6541368a707afb9507e8b21e08f00375ffe08b9906274116a85b292f7f"),
    (9,    0x2c8, "write", "vbm3",  "750a83f1097d42f33dc63f1c2be7284204b913d57fadee617293b89860f570d4"),
    (9,    0x2db, "files", "vbm3",  "efbbeea0549af3e94c3c84414db680cad522db572fcdd3de09c1d02dab6d9564"),
    (9,    0x2ff, "free",  "vbm3",  "a0d154a9ab8403a072c210807f3240d8def2ff7db20eb86f936512387d9fd258"),
    (194,  0x1b2, "read",  "vbm6",  "5746c879da19c2a3649e51f92612448f571d0d215ce02bf08f1d3dd350d0ecec"),
    (194,  0x1fd, "write", "vbm6",  "bdc8b03388ad52198a6b6ec0c0e7a7ca538c5cb1f8c7c196dd248a67ee7d15b9"),
    (194,  0x210, "files", "vbm6",  "8d6448dba3fb8419f5e1484ddfa30129de1a139053259b669f7689a517874f5e"),
    (194,  0x234, "free",  "vbm6",  "a0d154a9ab8403a072c210807f3240d8def2ff7db20eb86f936512387d9fd258"),
    (457,  0x2b5, "read",  "vbm14", "6c46773bb2023dbd2937ecb3a2c472c7eda1d727a0684d69091455d95c048b1b"),
    (457,  0x2c2, "write", "vbm14", "a49c4ba1b4c024d38f71e273a996a6e610f5c8e300a52d0d8bb26bfbb6ce645a"),
    (2378, 0x123, "read",  "vbm74", "2554af2cb15a02f4fb70dc3046f080f89de3456e5ed34562530c3dd1c3b8946f"),
    (2378, 0x1a5, "write", "vbm74", "0e08f3e64533309e54e56deb1c0237a7bf2d409464559bd8c9783e536c6ebf1e"),
    (2378, 0x1b8, "files", "vbm74", "2afd2fcb3feaea9cb78249705711c338d1357d39980a3a295da1766daf461b7f"),
    (2378, 0x1dc, "free",  "vbm74", "a0d154a9ab8403a072c210807f3240d8def2ff7db20eb86f936512387d9fd258"),
)


def load_autoplay_payload(path):
    """The autoplay payload (Card $00C000 on): a `.bin`, or a plain-text script (`.txt`: our own input list, decimal numbers and
    button letters, no byte string): SLOT n b0..b50 (a Virtual BRAM slot's first 51 bytes, a comma list), ENTRY n ptr eq b4 (the dispatch table's
    4-byte entry n), then the bytecode: V count buttons (frames), P count buttons (game passes), S area scene rng_hi rng_lo flags
    (wait for the game's state), EOF. Buttons: letters of ABSTURDL, `-` none."""
    path = Path(path)
    if path.suffix != ".txt":
        return path.read_bytes()
    bit = {c: 1 << i for i, c in enumerate("ABSTURDL")}
    btn = lambda s: 0 if s == "-" else sum(bit[c] for c in s)
    slots, table, body = [bytearray(64) for _ in range(5)], bytearray(64), bytearray()
    for line in path.read_text().splitlines():
        w = line.split("#")[0].split()
        if not w:
            continue
        if w[0] == "SLOT":
            n = int(w[1])
            nums = " ".join(w[2:]).replace(",", " ").split()
            assert len(nums) == 51, f"{path}: SLOT {n} needs 51 numbers"
            slots[n][:51] = bytes(int(x) for x in nums)
        elif w[0] == "ENTRY":
            n, ptr, eq, b4 = (int(x) for x in w[1:5])
            table[n * 4:n * 4 + 4] = bytes((ptr & 0xFF, ptr >> 8, eq, b4))
        elif w[0] in ("V", "P"):
            n = int(w[1])
            assert 1 <= n <= 127, f"{path}: count {n}"
            body += bytes(((0x80 if w[0] == "P" else 0) | n, btn(w[2])))
        elif w[0] == "S":
            body += bytes([0x80] + [int(x) & 0xFF for x in " ".join(w[1:]).replace(",", " ").split()[:5]])
        elif w[0] == "EOF":
            body.append(0)
        else:
            raise AssertionError(f"{path}: unknown line {line!r}")
    return b"".join(bytes(s) for s in slots) + bytes(table) + bytes(body)


def main():
    out = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "dist/disc"
    build = ROOT / "build"
    build.mkdir(parents=True, exist_ok=True)
    if not (ROOT / ".local/disc.cue").exists():
        sys.exit(".local/disc.cue not found: put your dump in .local/ (see README.md)")
    cfg = json.loads((ROOT / "src/modules.json").read_text())["disc"]
    for m in cfg:
        m["bank"], m["data_banks"] = int(m["bank"], 16), [int(d, 16) for d in m["data_banks"]]
        for k in ("bank2", "bank3", "bank4", "chunk_bank", "self_cold_bank", "self_cold2_bank"):
            if m.get(k) is not None:
                m[k] = int(m[k], 16)
        m["blocks"] = m["block"] if isinstance(m["block"], list) else [m["block"]]
    cmods = [m for m in cfg if m.get("card")]
    mods = [m for m in cfg if not m.get("card")]
    by_name = {o["name"]: o for o in mods}
    for m in mods:      # a module's partners: the code bank of the module it is paired with, set as the constant it names
        m["_pdefs"] = {k: f"${by_name[v]['bank']:02X}" for k, v in m.get("partners", {}).items() if v in by_name}
    code = lambda m: {m["bank"]} | ({m["bank2"]} if m.get("bank2") else set()) | ({m["bank3"]} if m.get("bank3") else set()) | ({m["bank4"]} if m.get("bank4") else set()) | ({m["chunk_bank"]} if m.get("chunk_bank") is not None and not m.get("chunks_checked") else set())
    writes = lambda m: code(m) | set(m["data_banks"]) | ({m["self_cold_bank"]} if m.get("self_cold_bank") is not None else set()) | ({m["self_cold2_bank"]} if m.get("self_cold2_bank") is not None else set())
    for p in (ROOT / "src").glob("*.inc"):
        shutil.copyfile(p, build / p.name)

    rows = [(m, b) for m in mods for b in m["blocks"]] or [({"name": "-", "bank": 0, "sector": 0, "data_banks": [], "blocks": [255]}, 255)]
    assert len(rows) <= 16, f"{len(rows)} directory rows: dsame / dkill are 16-bit (max 16)"
    mask = lambda want: sum(1 << j for j, (o, _b) in enumerate(rows) if want(o))
    dsame = [mask(lambda o, m=m: o is m) for m, _b in rows]
    dkill = [mask(lambda o, m=m: o is not m and o["name"] != "-" and bool(code(o) & writes(m))) for m, _b in rows]
    dsbk = [int(m["name"] != "-" and SBANK in writes(m)) for m, _b in rows]
    bands = any(m.get("bands") for m in mods)
    (build / "directory.inc").write_text(
        f"NMOD = {len(rows)}\n"
        + "".join(f"D2MOD = {i}\nD2BANK = {m['bank2']}\nD2SEC = {m['sector2']}\n" for i, (m, _b) in enumerate(rows) if m.get("bank2"))
        + "".join(f"D3BANK = {m['bank3']}\nD3SEC = {m['sector3']}\n" for i, (m, _b) in enumerate(rows) if m.get("bank3"))
        + ("" if any(m.get("bank3") for m, _b in rows) else "D3BANK = 0\nD3SEC = 0\n")
        + "".join(f"D4BANK = {m['bank4']}\n" for i, (m, _b) in enumerate(rows) if m.get("bank4"))
        + ("" if any(m.get("bank4") for m, _b in rows) else "D4BANK = 0\n")
        + ("" if any(m.get("bank2") for m, _b in rows) else "D2MOD = 255\nD2BANK = 0\nD2SEC = 0\n"))
    (build / "dirdl.inc").write_text("dl:\t.db " + ", ".join("0" for _r in rows) + "\n")
    (build / "dirsb.inc").write_text(
        "dsbk:\t.db " + ", ".join(map(str, dsbk)) + "\n"
        + "dl:\t.db " + ", ".join("0" for _r in rows) + "\n")
    (build / "dirsec.inc").write_text(
        "dblk:\t.db " + ", ".join(str(b) for _m, b in rows) + "\n"
        + "dbank:\t.db " + ", ".join(str(m["bank"]) for m, _b in rows) + "\n"
        + "dsecl:\t.db " + ", ".join(str(m["sector"] & 0xFF) for m, _b in rows) + "\n"
        + "dsech:\t.db " + ", ".join(str(m["sector"] >> 8) for m, _b in rows) + "\n"
        + "dsamel:\t.db " + ", ".join(str(v & 0xFF) for v in dsame) + "\n"
        + "dsameh:\t.db " + ", ".join(str(v >> 8) for v in dsame) + "\n"
        + "dkilll:\t.db " + ", ".join(str(v & 0xFF) for v in dkill) + "\n"
        + "dkillh:\t.db " + ", ".join(str(v >> 8) for v in dkill) + "\n")

    ho = [(m, next(o for o in mods if o["name"] == m["handoff"]["from"])) for m in mods if m.get("handoff")]
    hsyms = f"HFROM = ${ho[0][1]['bank']:02X}\nHTO = ${ho[0][0]['bank']:02X}\nHSCA = {ho[0][0]['handoff']['scenes'][0]}\nHSCB = {ho[0][0]['handoff']['scenes'][1]}\n" if ho else "HFROM = 0\nHTO = 0\nHSCA = $FF\nHSCB = $FF\n"
    h2 = [(m, next(o for o in mods if o["name"] == m["handoff2"]["to"])) for m in mods if m.get("handoff2")]
    h2syms = f"H2FROM = ${h2[0][0]['bank']:02X}\nH2TO = ${h2[0][1]['bank']:02X}\nH2SCA = {h2[0][0]['handoff2']['scenes'][0]}\nH2SCB = {h2[0][0]['handoff2']['scenes'][1]}\n" if h2 else "H2FROM = 0\nH2TO = 0\nH2SCA = $FF\nH2SCB = $FF\n"

    ap_path = CFG.get("autoplay")      # the hidden Autoplay: a plain-text input list (src/autoplay_script.txt), played from Card RAM
    ap_blob = load_autoplay_payload(ROOT / ap_path) if ap_path else None
    ap_sec, ap_nsec = 11900, ((len(ap_blob) + USER - 1) // USER if ap_blob else 0)
    img, sym = assemble(ROOT / "src/disc_boot.asm", build, defs=({"AUTOPLAY": "1", "AP_VBLANK": "$9F6C"} if ap_blob else None))
    ap_info = None
    if ap_blob:
        assert 16 <= len(ap_blob) <= 16384, "the Autoplay script must make 16..16384 bytes"
        ap_img, ap_sym = assemble(ROOT / "src/autoplay.asm", build, defs={"AP_EN": f"${sym['ap_en']:04X}"})
        assert ap_sym["ap_vblank_tramp"] == 0x9F6C and ap_sym["ap_active"] == 0x7FF9
        assert ap_sym["end_ap_b0"] <= 0xA000 and ap_sym["end_ap_b1"] <= 0x8000 and ap_sym["end_ap_b2"] <= 0x638A and ap_sym["end_ap_b3"] <= 0x5000
        assert ap_sym["end_ap_b4"] <= 0x5F00 and ap_sym["end_ap_b5"] <= 0x7F00
        ap_info = (ap_sec, ap_nsec, ap_blob + bytes(ap_nsec * USER - len(ap_blob)),
                   ap_img[0x1F6C:0x1F6C + (ap_sym["end_ap_b0"] - 0x9F6C)], ap_img[0x3F50:0x4000],
                   ap_img[0x42FC:0x42FC + (ap_sym["end_ap_b2"] - 0x62FC)], ap_img[0x6E00:0x6E00 + (ap_sym["end_ap_b3"] - 0x4E00)],
                   ap_img[0x9E00:0x9E00 + (ap_sym["end_ap_b4"] - 0x5E00)], ap_img[0xBE00:0xBE00 + (ap_sym["end_ap_b5"] - 0x7E00)], ap_sym)
    assert sym["SBANK"] == SBANK
    (build / "stubsyms.inc").write_text(
        f"STUB_T0OK = ${sym['t0ok']:04X}\nSTUB_MHOOK = ${sym['mhook']:04X}\nSTUB_CURMOD = ${sym['curmod']:04X}\n"
        f"STUB_PREV = ${sym['prev']:04X}\nSTUB_BANDIRQ = ${sym.get('bandirq', 0):04X}\nSTUB_DGEN = ${sym['dgen']:04X}\n"
        f"STUB_OBJREC = ${sym.get('objrec', 0):04X}\nSTUB_GS = ${sym.get('gs', 0):04X}\n"
        f"STUB_SATW = ${stub_local(build, 'satwait', '.w'):04X}\nSTUB_ALLOCX = ${stub_local(build, 'allocstub', '.x'):04X}\n"
        + hsyms + h2syms + f"STUB_MCALL = ${sym['mcall']:04X}\n"
        + f"STUB_LASTMOD = ${sym['lastmod']:04X}\nSTUB_SATSKIP = ${sym['satskip']:04X}\n"
        + f"STUB_ROWM = ${stub_local(build, 'rowstub', '.rm'):04X}\nSTUB_CURBLK = ${sym['curblk']:04X}\n"
        + f"STUB_XCALL = ${sym['xcall']:04X}\nSTUB_XR = {sym['XR']}\nSTUB_XE = {sym['XE']}\n")
    for m in cmods:
        card_module(m, build, img)
    if not cmods:
        (build / "cardmod.inc").write_text("CMBANK = 0\n")

    blobs = [module_blob(m, build) for m in mods]
    sbpart = img[SBPART[0]:SBPART[1]].rstrip(b"\xff")
    sbpart2_raw = img[SBPART2[0]:SBPART2[1]].rstrip(b"\xff") if len(img) >= SBPART2[1] else b""
    sbpart2 = sbpart2_raw + bytes(0x400 - len(sbpart2_raw)) if sbpart2_raw else b""
    blob, blob2 = img[RUN1[0]:RUN1[1]].rstrip(b"\xff"), img[RUN2[0]:RUN2[1]]
    halt = halt_blob(mods, build, sym, sbpart, rows, sbpart2=sbpart2, ap=ap_info[:2] if ap_info else None)

    cue = disc.parse_cue(ROOT / ".local/disc.cue")
    dt = disc.data_track(cue)
    trk = bytearray(disc.read_track(dt))
    if hashlib.sha256(trk).hexdigest() != CFG["baseline_sha256"]:
        sys.exit(f"{dt['file'].name}: not the dump this patch is made for (data track sha256 mismatch)")
    blobs = [site_proofs(m, rblob, trk, img, build) for m, rblob in zip(mods, blobs)]

    used = {}
    for m, rblob in zip(mods, blobs):
        for lbl, secs, _data in mod_spans(m, rblob):
            sset = set(secs)
            assert sset <= FREE or sset <= FREE_TAIL, f"{m['name']}: {lbl} sectors {secs.start}-{secs.stop - 1} outside FREE and FREE_TAIL"
            for s in secs:
                assert s not in used, f"{m['name']} {lbl}: sector {s} overlaps {used[s]}"
                used[s] = f"{m['name']} {lbl}"
    cm_secs = {s for c in cmods for s in range(c["_cmsec"], c["_cmsec"] + len(c["_image"]) // USER)}
    assert not (set(used) & cm_secs), f"module sectors {sorted(set(used) & cm_secs)} overlap card module"
    if ap_info:
        ap_secs = set(range(ap_info[0], ap_info[0] + ap_info[1]))
        fr_pg = CFG["free_runs"]["pregen_store"]
        assert fr_pg["sector"] <= ap_info[0] and ap_info[0] + ap_info[1] <= fr_pg["sector"] + fr_pg["count"], "Autoplay sectors outside the free run"
        assert not (set(used) & ap_secs) and not (cm_secs & ap_secs), "Autoplay sectors overlap a module or the card module"
    for m in mods:
        if not m.get("_pgf"):
            continue
        ps, pd = m["_pgsec"], m["_pgdir"]
        assert ps not in used, f"PGSEC {ps} overlaps {used[ps]}"
        if (ROOT / "tools/pregen/pack17.py").is_file():
            sys.path.insert(0, str(ROOT / "tools/pregen"))
            import pack17
            pblob, _pinfo = pack17.pack(str(dt["file"]), str(ROOT / "build/pregen"), m["_cbkey"], code=m.get("_seam"))
            pg_secs = set(range(ps, pd + len(pblob) // USER))
            assert not (set(used) & pg_secs), f"module sectors {sorted(set(used) & pg_secs)} overlap pregen store"
            assert not (ap_info and ap_secs & pg_secs), "Autoplay sectors overlap the pre-generated store"
    changed = set()
    sec, off, want = SITES["ipl_exec"]
    assert hashlib.sha256(user_bytes(trk, sec, off, 16)).hexdigest().startswith(want)
    put(trk, sec, off, sym["bootchk"].to_bytes(2, "little"), changed)
    for copy in (0, MIRROR):
        assert set(user_bytes(trk, 2 + copy, 0x6BA, len(blob))) == {0xFF}
        put(trk, 2 + copy, 0x6BA, blob, changed)
        assert set(user_bytes(trk, 452 + copy, 0x747, len(blob2))) == {0xFF}
        put(trk, 452 + copy, 0x747, blob2, changed)
        for site, target in HOOKS:
            if site not in SITES or target not in sym:
                continue
            sec, off, want = SITES[site]
            assert hashlib.sha256(user_bytes(trk, sec + copy, off, 16)).hexdigest().startswith(want)
            put(trk, sec + copy, off, bytes([0x20, sym[target] & 0xFF, sym[target] >> 8]), changed)
        assert not any(user_bytes(trk, HALTSEC + copy, 0, SLOT * USER))
        put(trk, HALTSEC + copy, 0, halt, changed)
        if ap_info:
            ap_sec, ap_nsec, ap_pad, ap_b0, ap_b1, ap_b2, ap_b3, ap_b4, ap_b5, ap_sym = ap_info
            assert hashlib.sha256(user_bytes(trk, 450 + copy, 0x294, 16)).hexdigest().startswith("682edd16ce00a460"), "Autoplay joypad site differs"
            put(trk, 450 + copy, 0x294, bytes([0x20, sym["ap_joy"] & 0xFF, sym["ap_joy"] >> 8]), changed)
            assert set(user_bytes(trk, 456 + copy, 0x76C, len(ap_b0))) == {0xFF}, "Autoplay slot in sector 456 is not free"
            put(trk, 456 + copy, 0x76C, ap_b0, changed)
            assert set(user_bytes(trk, 460 + copy, 0x750, len(ap_b1))) == {0xFF}, "Autoplay slot in sector 460 is not free"
            put(trk, 460 + copy, 0x750, ap_b1, changed)
            assert hashlib.sha256(user_bytes(trk, 457 + copy, 0x2FC, 142)).hexdigest() == "35b6a8e0b3dc222557cc5c53727ba2b64e9b2e67853571ef08d3d2b8f99cb73c", "Autoplay replaced-routine site in sector 457 differs"
            put(trk, 457 + copy, 0x2FC, ap_b2, changed)
            assert set(user_bytes(trk, 3 + copy, 0x600, len(ap_b3))) == {0x00}, "Autoplay slot in sector 3 is not zero"
            put(trk, 3 + copy, 0x600, ap_b3, changed)
            assert set(user_bytes(trk, 196 + copy, 0x600, len(ap_b4))) == {0xFF}, "Autoplay slot in sector 196 is not free"
            put(trk, 196 + copy, 0x600, ap_b4, changed)
            assert set(user_bytes(trk, 2380 + copy, 0x600, len(ap_b5))) == {0xFF}, "Autoplay slot in sector 2380 is not free"
            put(trk, 2380 + copy, 0x600, ap_b5, changed)
            for bsec, boff, kind, pfx, want_sha in AP_BRAM_SITES:
                assert hashlib.sha256(user_bytes(trk, bsec + copy, boff, 16)).hexdigest() == want_sha, f"Autoplay save-routine site {bsec + copy}:{boff:#x} differs"
                put(trk, bsec + copy, boff + 1, ap_sym[f"{pfx}_{kind}"].to_bytes(2, "little"), changed)
        for m, rblob in zip(mods, blobs):
            for lbl, secs, data in mod_spans(m, rblob):
                is_tail = set(secs) <= FREE_TAIL
                if copy != 0 and is_tail:
                    continue
                if not is_tail:
                    assert not any(user_bytes(trk, secs.start + copy, 0, len(secs) * USER)), f"{m['name']} {lbl}: sectors {secs.start + copy}-{secs.stop - 1 + copy} are not all zero"
                put(trk, secs.start + copy, 0, data, changed)
    for m in cmods:
        put(trk, m["_cmsec"], 0, m["_image"], changed)
    if ap_info:
        put(trk, ap_info[0], 0, ap_info[2], changed)
    store = None
    for m in mods:
        if m.get("_pgf"):
            ps, pd = m["_pgsec"], m["_pgdir"]
            put(trk, ps, 0, m["_pgf"] + bytes(USER - len(m["_pgf"])), changed)
            store = (m, pd)

    for s in sorted(changed):
        trk[s * RAW:(s + 1) * RAW] = disc.encode_sector(bytes(trk[s * RAW:(s + 1) * RAW]))
    src_data = dt["file"].read_bytes()
    patched = src_data[:dt["start"] * RAW] + bytes(trk) + src_data[dt["end"] * RAW:]
    assert len(patched) == len(src_data)
    got = hashlib.sha256(patched).hexdigest()
    print(f"{len(changed)} sectors changed {sorted(changed)}")
    print(f"patched Track 02 sha256 {got}")
    if got != CFG["release_track_sha256"]:
        sys.exit(f"not the expected build (sha256 {CFG['release_track_sha256']}), nothing written: check the pceas version in README.md")
    write_disc(out, cue, dt, patched)
    print(f"{out}: the patched disc")
    if store and CFG.get("store_track_sha256"):
        build_store_disc(out, cue, dt, patched, *store, used=used)


if __name__ == "__main__":
    main()
