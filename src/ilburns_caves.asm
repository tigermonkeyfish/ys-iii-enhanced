
; --- Partner bank assemble-time switches (0 standalone / disjoint; $7F / $7A / $7B joined) ---
	.ifndef PARTNER_65
PARTNER_65 = 0
	.endif
	.ifndef PARTNER_XY
PARTNER_XY = 0
	.endif
	.ifndef PARTNER_63
PARTNER_63 = 0
	.endif
	.ifndef PARTNER_52
PARTNER_52 = 0
	.endif

; --- Hardware / VDC / VCE / BIOS ---
VDC_SR     = $0000
VDC_DATA_L = $0002
VDC_DATA_H = $0003
VCE_CTA_L  = $0402
VCE_CTA_H  = $0403
VCE_DATA_L = $0404
VCE_DATA_H = $0405
CD_READ    = $E009

VDCREG     = $F7
ZP_MODE    = $55
ZP_PROP    = $59

t0         = $C8
t1         = $C9
t2         = $CA
t3         = $CB
t4         = $CC
t5         = $CD
t6         = $CE
t7         = $CF
t8         = $D0
bat_lo     = $D1
bat_hi     = $D2
c_nL       = $D3
c_nR       = $D4
c_mt       = $D5
t_nextL    = $D6
row_idx    = $D7
rm_p0      = $D8
rm_p1      = $D9
rm_p2      = $DA
rm_p3      = $DB
rm_o0      = $DC
rm_o1      = $DD
rm_o2      = $DE
rm_o3      = $DF
prev_rL    = $E0
prev_rR    = $E1
prev_cls   = $E2
prev_ca    = $E3
prev_nwl   = $E4
prev_nwh   = $E5

; Mode 0 aliases inside zp_enter/zp_leave
z_s0       = rm_p0
z_s1       = rm_p1
z_stamp    = rm_p2
z_m0       = rm_p3
z_rbase    = rm_o0
z_ahioff   = rm_o1
z_pw_done  = rm_o2

; Mode 1 aliases inside zp_enter/zp_leave
z_npid     = rm_p0
z_nca      = rm_p1
z_pid      = rm_p2
z_r128     = rm_p3
z_moff     = rm_o0
z_mvar     = rm_o1

SCENE      = $207C
AREA       = $2F9C
LOCKB      = $2025
FRAMES     = $2241
TIMER      = $0C00
CAMX       = $2D0C
BXRV       = $2D08
ZERO09     = $2D09
PASS       = $339F
WINDOW     = $36D6
TXTPAGE    = $2BFD
MENUST     = $3799
PALRAM     = $3C00
ALLOCEND   = $40B3
SPLITN     = $4B4B
FINEADC    = $4CC3
FINEOP     = $4CC4
ROWGAME    = $5FFF

OP_MAWRLO  = $6C85
OP_MAWRHI  = $6C87
ROWCNT     = $6CCF
HOOKSITE   = $6CD4
OP_NEARPTR = $6CE6
OP_NEARLO  = $6CF2
OP_NEARH0  = $6CF7
OP_NEARHI  = $6CF9
OP_MIDOFF  = $6D06
OP_MIDMASK = $6D08
OP_MIDPTR  = $6D0B
OP_MIDLO   = $6D11
OP_MIDHI   = $6D18
OP_FARLO   = $6D2E
OP_FARHI   = $6D35
GAMEBANK   = $81

SMAIN      = $F7
SLOAD      = SMAIN - 4

POOLBASE   = $772
POOLCAP    = 142
POOLPG     = $77
ZCHUNK     = 16

BK_UTIL     = $69       ; +$0200-$0FFF SHL/SHR, +$6000/$6100/$7900/$7D00/$7E00 SL_*, +$7000.. Mode1 flags/cmask/mid_inv
BK_NEAR     = $6A       ; Mode 0: mid_orig (8 KB); Mode 1: near_orig ($8000-$8FFF) + near_mask ($9000-$93FF)
BK_NPAL     = $6B       ; Mode 0: hash/tags/slot/stamp/mask/LUTs/cell_pid; Mode 1: near_p2 + near_p3
BK_MORIG    = $6C       ; Mode 0 low-256 cache ($6C..$72); Mode 1: mid_orig (8 KB)
BK_M0CACHE  = $6C
BK_M0HI     = $73       ; Mode 0 high-128 ($73..$76); Mode 1: OP_MIDPTR ($8000) + moff_tab/mid_inv
BK_MP2      = $6D       ; Mode 1: mid_p2 (8 KB)
BK_MP3      = $6E       ; Mode 1: mid_p3 (8 KB)
BK_NPAIR    = $6F       ; Mode 1 SCD: $6F..$72 (dn=1..7); Mode 1 AC: $6F = BAT_NEAR_0 ($6000 Lo, $7000 Hi)
BK_M1_BAT   = $70       ; Mode 1 AC: $8000-$87FF buf0, $8800-$8FFF buf1, $9000-$97FF dn0 M1_BAT_OUT
BK_SCRATCH1 = $74       ; Mode 0 setup: OP_NEARPTR ($9000); Mode 1: MID_BAT[0..3] ($8000-$9FFF, 128 B/row, 33 cols)
BK_M0_CB    = $76       ; Mode 0 Cache B ($D000-$DEFF / +$1000..$1EFF, unused upper half of BK_M0HI+3!)
BK_EDATA0   = $75
BK_ETAGS    = $76       ; Mode 1: edge cache + prop_or_ff ($9D00) + col_or/and ($9E00) + PBAT
BK_EDATA1   = $77
BK_EDATA2   = $78       ; Mode 0: static 8KB near BAT; Mode 1: CELL_PID ($8000-$8FFF) + PID_NCA ($9000) + PID_NPID ($9700) + PID_NL/R ($9E00/$9F00)
BK_COLD     = $79
COLD_SEC    = 12024
BK_COLD2    = $7C
COLD2_SEC   = 12028

	.include "stubsyms.inc"

	.bank 0
	.org $A000
	jmp rowent
	jmp satbody             ; 1: after sprite table build ($80:4C85)
	jmp modent              ; 2: area module load
	jmp idlework            ; 3: unused
	jmp idlelate            ; 4: unused
	jmp lateup              ; 5: unused
	jmp leave               ; 6: area leave
	jmp vacate              ; 7: handover/exit
	jmp mhook

	.org $A01B
	.db $5A, $A5            ; module magic

eng:       .db 0
cur_mode:  .db 0
eng_sc:    .db 0
held:      .db 0        ; 1 when standing down (WINDOW != 0 or VRAM overlap)
mwr_cur:   .db $5A      ; last written MWR low byte ($50 engaged, $5A stand-down)
slots_cur: .db 0        ; slots used this pass
nfz:       .dw 0        ; passes with $80:4CC4 fine-X suppressed
n_eng:     .dw 0        ; engaged passes drawn

; Lifecycle & frame state
armed:     .db 0
hooked:    .db 0
cut:       .db 0
upl:       .db 0
zpend:     .db 0
pend_bxr:  .db 0
c7c_card_ok:.db 0
has_orig_h:.db 0
pal_vce_dirty: .db 0
pal2_n:    .db 0
pal3_n:    .db 0
zpos_lo:   .db 0
zpos_hi:   .db 0
lastrf:    .db 0
cur_stamp: .db 1
dn:        .db 0
ph59:      .db 0
m0_59:     .db 0
cur_mawr_lo: .db 0
cur_mawr_hi: .db 0
n0_cur:    .db 0
mvar_cur:  .db 0
moff_cur:  .db 0
cur_propl: .db 0
cur_proph: .db 0
nbase_lo:  .db 0
nbase_hi:  .db 0
mbase_lo:  .db 0
mbase_hi:  .db 0
nptr_hi0:  .db 0
mptr_hi0:  .db 0

vram_key0: .db 0
vram_key1: .db 0
vram_key2: .db 0
vram_key3: .db 0

cold_dgen: .db 0
cold_ok:   .db 0

m0_cnt_lo: .db 0
m0_cnt_hi: .db 0
pw_pid_l:  .db 0
pw_pid_h:  .db 0
pw_done:   .db 0
np_cnt:    .db 0
edge_cnt_l:.db 0
edge_cnt_h:.db 0
edge_ring_l:.db 0
edge_ring_h:.db 0

orig_4cc4: .db $10
orig_h0:   .db 0
orig_h1:   .db 0
orig_h2:   .db 0

m0_wlo:    .db 0
m0_whi:    .db 0
pw_mvar_m: .db 0
pw_ph_i:   .db 0
pw_dn_i:   .db 0
pw_row:    .db 0
pw_col:    .db 0
pw_bud:    .db 0
pw_mode:   .db 0
pw_even_m: .db 0
pw_n0_ctr: .db $FF
pw_ring_i: .db 0
pw_mvar_i: .db 0
pw_pass:   .db 0
row_timer: .db 0
row_vlim:  .db 89
row_vlim_hi: .db 96
prev_early_rt: .db 0
s2_vb_tc:      .db 0
timer_per:     .db 116
s2_vb_frac:    .db 0
s2_last_fr:    .db 0

pal2_lo:   .ds 16
pal2_hi:   .ds 16
pal3_lo:   .ds 16
pal3_hi:   .ds 16
remap_n2:  .ds 16
remap_m2:  .ds 16
remap_n3:  .ds 16
remap_m3:  .ds 16
pal2_has:  .ds 4
pal3_has:  .ds 4

; Active frame slot list (<= POOLCAP = 142) in BK_UTIL (MPR3)
SL_BANK_M3  = $6000
SL_ALO_M3   = $7A00
SL_AHI_M3   = $7900
SL_MISS_M3  = $7D00
SL_K0_M3    = $7E00

PBAT_LO_M4   = $9F40
PBAT_HI_M4   = $9F70
PBAT_SLOT_M4 = $9FA0
pbat_n:    .db 0
cur_eid_l: .db 0
cur_eid_h: .db 0
cur_dhi:   .db 0
cur_mcol:  .db 0
pend_mode: .db 0
pw_n0:     .db $FF

m0_bk_lo:  .db 0
m0_bk_hi:  .db 0
m0_ahi_off:.db $80
m0_rbase:  .db 0
m0_edata_ok:.db 0

; Mode 0 & Mode 1 scalar reset groups (cleared/set in cold_reset_cache_state)
rst_z0:
ac_b_rows:     .db 0
ac_d0_rows:    .db 0
prev_used_pool:.db 0
m1_bat_ok:     .db 0
ac_nl_gen:     .db 1
early_valid:   .db 0
s2_vb_ok:      .db 0
ac_st_ok:      .db 0
ws8_dirty:     .db 0
ac_vram_pn_ok: .db 0
ac_vram_ed_ok: .db 0
vram_valid:    .db 0
rst_z1:
m0_nz_ok:      .db 0
m0_b_ok:       .db 0
m0_sl_src:     .db 0
ph0_ok:        .db 0
pre_valid:     .db 0
mv_cnt:        .db 0
m1_cache_ok:   .db 0
m0_skip_tw:    .db 0
m0_part:       .db 0
m0_bat_pre_ok: .db 0
rst_ff:
ph0_row:       .db $FF
m0_prev_mv:    .db $FF
m0_tw_b_n0:    .db $FF
m0_b_row:      .db $FF
m0_yidx_m0:    .db $FF
m1_n0_cache:   .db $FF
m1_cached_moff:.db $FF

; Mode 0 caching & pre-upload state
m0_nz_n0:  .db 0
m0_nz_m0:  .db 0
m0_nz_mvar:.db 0
m0_nz_s0:  .db 0
m0_nz_s1:  .db POOLCAP
m0_nz_sl:  .db 0
m0_b_n0:   .db 0
m0_b_m0:   .db 0
m0_b_mvar: .db 0
m0_b_s0:   .db 0
m0_b_s1:   .db POOLCAP
m0_b_sl:   .db 0
m0_nz_dst: .db 0
m0_blast_bk:.db BK_UTIL
m0_tw_dst: .db 0
m0_b_stamp:.db 0
m0_stop_row:.db 8
m0_p_dst:  .db 0
m0_p_s0:   .db 0
m0_p_s1:   .db POOLCAP
m0_p_n0:   .db 0
m0_p_m0:   .db 0
m0_p_mvar: .db 0
m0_tgt_dst:.db $60
m1_did_tii:.db 1
m0_yidx_mv:.db $FF

ph0_stop:  .db 8
ph0_m0:    .db 0
ph0_n0:    .db 0
ph0_mvar:  .db 0

pre_n0:    .db 0
pre_m0:    .db 0
pre_mvar:  .db 0
pre_ph:    .db 0
pre_s0_dn: .db 0
pre_s1_dn: .db POOLCAP
last_cam_lo:.db 0
last_cam_hi:.db 0
last_dx_neg:.db 0
pred_n0_v: .db 0
pred_m0_v: .db 0
pred_ph_v: .db 0
s2_latched:.db 2

; Mode 1 caching state
m1_bat_n0:     .db 0
m1_bat_mvar:   .db 0
m1_bat_moff:   .db 0
m1_bat_dn:     .db 0
m1_bat_slots:  .db 0

np_bk_cur: .db 0
np_hi_cur: .db $80
np_dn_bit: .db 1
zp_bak:    .ds 30

BK_AC          = $72    ; Mode 1 (cur_ac==1): 8KB runtime lists + odd-dn staging bank
AC_FRINGE_ID_M3= $6000
AC_NP_STAMP_M3 = $6100  ; BK_AC: 256B cur_stamp when pid allocated this pass
AC_NP_SLOT_M3  = $6200
AC_NP_PID_M3   = $6300  ; BK_AC: 256B pid for each allocated near slot 0..ac_np_cnt-1
AC_ED_B0_M3    = $6400
AC_ED_B1_M3    = $6500
AC_ED_B2_M3    = $6600
AC_ED_PAL_M3   = $6700
AC_ED_TR_LO_M3 = $6800
AC_ED_TR_HI_M3 = $6900
AC_EH_STAMP_M3 = $6A00  ; BK_AC: 256B per-frame stamp for triple_id -> e_idx hash
AC_EH_SLOT_M3  = $6B00
AC_ROW_HAS_M3  = $6C00
AC_MOFF_MV_M3  = $6C10  ; BK_AC: 33B (moff_tab[col] | mvar_cur) per-frame LUT
AC_D0_OK       = $6C34  ; BK_AC: 1 when BK_EDATA1:$9800..$9FFF holds valid dn==0 BAT
AC_D0_N0       = $6C35  ; BK_AC: cached dn==0 n0_cur
AC_D0_MV       = $6C36  ; BK_AC: cached dn==0 mvar_cur
AC_D0_MO       = $6C37  ; BK_AC: cached dn==0 moff_cur
AC_VBAT_M3     = $6C38  ; BK_AC: 16B two 8-byte VRAM BAT buffer tags ($0802/$0C82: type,bat_lo,bat_hi,n0,mv,mf,dn,0)
AC_VRAM_ED_M3  = $6C48  ; BK_AC: 4B pre-uploaded edge tag (n0, dn, mv, mo)
AC_PN_BASE_BAT = $6C4C  ; BK_AC: active pure-near VRAM slot offset (0 even / >=58 odd)
AC_PN_BASE_ST  = $6C4D  ; BK_AC: staged pure-near VRAM slot offset
AC_PN_BASE_WK  = $6C4E  ; BK_AC: working pure-near VRAM slot offset
AC_OWN_PART    = $6C58  ; BK_AC: 1 when ac_ownrows_yield has partial fringe progress
AC_OWN_N0      = $6C59  ; BK_AC: partial ownrows n0_cur
AC_OWN_MV      = $6C5A  ; BK_AC: partial ownrows mvar_cur
AC_OWN_MO      = $6C5B  ; BK_AC: partial ownrows moff_cur
AC_PID_PEND    = $6C5C  ; BK_AC: 1 when pre-split slide deferred $8A00 -> AC_NP_PID_M3 copy until after upload
AC_OWN_IDX     = $6C5D  ; BK_AC: next fringe index 0..ac_nl_fr_cnt for resume
AC_OWN_YLD     = $6C5E  ; BK_AC: 1 = yieldable call, 0 = full synchronous call
AC_UP_SNAP     = $6C5F  ; BK_AC: 1 when pre-split2 snapshotted current upload into AC_SCRATCH_M3
AC_ANIM_RM_LO  = $6C60  ; BK_AC: 1B animated mid row mask (rows 0..7)
AC_ANIM_RM_HI  = $6C61
AC_VBAT_RPREV  = $6C62  ; BK_AC: per-VRAM-BAT-slot (+0/+1 and +8/+9) previous 16-bit R_WIN mask
AC_SEEN_M3     = $6D00  ; BK_AC: 256B seen scratch during setup
AC_SCRATCH_M3  = $6E00  ; BK_AC: 256B WS8 tag/transfer scratch ($6E00-$6EFF)
AC_VRAM_PN_PID = $6F00
AC_VRAM_PN_DN  = $6F80
AC_ODD_BUF_M3  = $7000  ; BK_AC: 4KB odd-dn edge tile buffer (up to 128 x 32B tiles)
AC_ODD_BUF_M4  = $9000  ; same buffer when BK_AC mapped in MPR4
AC_BG_RMAX_M3  = $6C4F  ; BK_AC: min(255, m1_max_col + 32)
AC_BG_STATE_M3 = $6C50  ; BK_AC: [0..2]=(col_r,row_r($FF=done),idx_r), [3..5]=(col_l,row_l($FF=done),idx_l), [6..7]=tmp
tmp_tile_m3    = $7EA0
AC_EDGE_OUT    = $7EC8
M0_WRAP64_ED1  = $8400
tmp_tile       = $DEA0
inv_mask       = $DEC0
ac_edge_m6     = $DEC8
col_idx:   .db 0
c_pal:     .db 0
c_built:   .db 0
need_nm_l: .db 0
need_nm_h: .db 0
need_cm_l: .db 0
need_cm_h: .db 0
pal_fit_p: .db 0
cur_b4:    .db 0
cur_slot_y:.db 0
slots0:    .db 0
slots1_ptr:.db POOLCAP
M0_WRAP64  = $79BE

ac_chk:       .db 0
ac_ok:        .db 0
pend_ac:      .db 0
cur_ac:       .db 0
ac_comp_buf:  .db 0
ac_ws8_v6:
pair_cnt:     .db 0
m1_max_col:   .db 128
pal1_blk1:    .db 0
ac_dict_cnt_l:.db 0
ac_dict_cnt_h:.db 0
ac_fringe_cnt:.db 0
ac_slot_cur:  .db 0       ; 0 = Slot A ($08-$0C + $1E8-$1FF), 1 = Slot B ($18-$1E7)
ac_slot_lru:  .db 0
ac_lut_bkhi:  .db $08
ac_near_bkhi: .db $09
ac_edge_max_l:.db <1411
ac_edge_max_h:.db >1411
ac_lazy_pal_ok:.db 0
ac_full_hits: .dw 0
ws8_cache_hit:.dw 0
ac_m0_rt_sp:  .dw 0
ac_bat_n0:    .db 0
ac_bat_mvar:  .db 0
ac_bat_moff:  .db 0
ac_bat_dn:    .db 0
BK_M1_BAT2    = $71
ac_bat_bk:    .db BK_M1_BAT
ac_st_bk:     .db BK_M1_BAT2
ac_st_n0:     .db $FF
ac_st_blk:
ac_st_row:    .db 0
ac_st_mv:     .db $FF
ac_st_mo:     .db $FF
ac_st_pn_np:  .db 0
ac_st_fr_cnt: .db 0
ac_nl_stamp:  .db 1
ac_work_bk:   .db BK_M1_BAT
ac_work_lim:  .db $FF
ac_work_blk:
ac_work_row:  .db 0
ac_work_mv:   .db 0
ac_work_mf:   .db 0
ac_work_pn_np:.db 0
ac_work_fr_cnt:.db 0
ac_vram_pn_n0:.db $FF
ac_vram_pn_dn:.db 0
ac_work_n0:   .db 0
ac_work_dn:   .db 0
ac_stop_row:  .db 16
ac_cur_bpg:   .db $C0
ac_mv_hi:     .db $78
ac_nl_n0:     .db $FF
ac_nl_pn_np:  .db 0
ac_nl_fr_cnt: .db 0
ac_fr_mv:     .db $FF
ac_fr_mo:     .db $FF
ac_bat_m0_n0: .db $FF
ac_bat_m0_mv: .db $FF
ac_bat_m0_mo: .db $FF
ac_mid_n0:    .db $FF
ac_mid_mv:    .db $FF
ac_mid_mo:    .db $FF
ac_b_bpg:     .db $C8
ac_mt_cnt:    .db 0
ac_col_end:   .db 0
m1_blast_bk:  .db BK_M0HI
m1_blast_pg:  .db $D0
m1_blast_lo:  .db 0
ac_dn0_ovl:   .db 0
ac_eh_stamp:  .db 1
ac_fr_ed_cnt: .db 0
ac_clr_grp:
ac_act_ok:    .db 0
ac_nl_ok:     .db 0
ac_fr_mv_ok:  .db 0
ac_bat_ok:    .db 0
ac_mid_ok:    .db 0
ac_np_cnt:    .db 0
ac_ed_cnt:    .db 0
ac_odd_cnt:   .db 0
ac_act_n0:    .db 0
ac_act_mvar:  .db 0
ac_act_moff:  .db 0
ac_cur_idx:   .db 0
ac_live_pn_b: .db 0
ac_live_pn_e: .db 0
m0_vbat0:     .ds 7
m0_vbat1:     .ds 7

bit_tab: .db $01, $02, $04, $08, $10, $20, $40, $80

zp_enter:
	tii $20C8, zp_bak, 30
	rts
zp_leave:
	tii zp_bak, $20C8, 30
	rts

reset_cache_state:
	lda #$44
	jmp call_cold2

ac_clamp_t1:
	ldy #32
	cmp #224
	bcc .ok
	eor #$FF
	tay
.ok:	sty <t1
	rts

ac_get_baty_ptr:
	tya
	lsr a
	lda #<m0_baty_e
	ldx #>m0_baty_e
	bcc .ev
	lda #<m0_baty_o
	ldx #>m0_baty_o
.ev:	rts

ac_next_mvar:
	lda #1
ac_mvar_ahead:
	sta <t0
	lda mv_cnt
	and #3
	clc
	adc <t0
	and #$FC
	beq .same
	asl a
	asl a
	asl a
	clc
	adc mvar_cur
	and #$60
	rts
.same:	lda mvar_cur
	rts

; Check if mvar_cur changes before the current Mode 0 group ends (A = ph59 in 1..7).
; Returns Z=0, A=next_mvar if it changes in-group; Z=1 otherwise.
m0_in_grp_mv:
	ldx last_dx_neg
	bne .ml
	dec a
	and #3
	bra .ck
.ml:	eor #$FF
	clc
	adc #5
	bpl .ck
	adc #3
.ck:	jsr ac_mvar_ahead
	cmp mvar_cur
	rts
ac_adv_mv:
	lda mvar_cur
	clc
	adc #$20
	sta mvar_cur
	rts

	.ifndef MODE1_N
MODE1_N = 6
	.endif
find_scene:
	lda SCENE
	ldx #MODE1_N
.lp:	cmp sc_ids,x
	beq .hit
	dex
	bpl .lp
.nope:	lda #$FF
	rts
.hit:	stz pend_ac
	phx
	lda cold_dgen
	jsr ensure_cold79
	plx
	cpx #1
	beq .r1
	phx
	lda #$26
	jsr call_cold2          ; cold_ac_detect
	plx
	lda ac_ok
	tay
	txa
	beq .s59
	tya
	beq .nope
.s59:	sty pend_ac
	txa
	beq .rx
.r1:	lda #1
.rx:	rts
sc_ids:   .db 59, 67, 69, 70, 62, 61, 66

; ---------------------------------------------------------------- cold banks $79 & $7C loader & trampolines
chk_cold_sig:
	lda $6000
	cmp #$4C
	bne .bad
	ldx #7
.lp:	lda $600F,x
	cmp cold_sig_ref,x
	bne .bad
	dex
	bpl .lp
	lda #0                  ; MUST set Z=1 for callers (beq .c79_ok / beq .c7c_ok); cla leaves Z unchanged!
	rts
.bad:	lda #1
	rts
cold_sig_ref: .db "ILB79C01"

ensure_cold79:
	pha
	tma #3
	pha
	stz cold_ok
	lda #'9'
	sta cold_sig_ref+4
	lda #BK_COLD
	tam #3
	jsr chk_cold_sig
	beq .c79_ok
	lda #<COLD_SEC
	jsr .ld_one
	bne .done
.c79_ok:lda #'C'
	sta cold_sig_ref+4
	lda #BK_COLD2
	tam #3
	jsr chk_cold_sig
	beq .c7c_ok
	lda c7c_card_ok
	beq .ld7c
	jsr c7c_rst
	beq .c7c_ok
.ld7c:	lda #<COLD2_SEC
	jsr .ld_one
	bne .done
.c7c_ok:inc cold_ok
	tsx
	lda $0102,x
	sta cold_dgen
.done:	pla
	tam #3
	pla
	rts
.ld_one:
	sta cd_cold_args+4
	tii $20F8, zp_bak, 8
	ldx #4
.retry:	phx
	lda #4
	sta <$F8
	tii cd_cold_args, $20FA, 6
	jsr CD_READ
	plx
	tay
	beq .ld_ok
	dex
	bne .retry
	lda #1
	bra .ld_rs
.ld_ok:	jsr chk_cold_sig
.ld_rs:	tay
	tii zp_bak, $20F8, 8
	tya
	rts
c7c_seek:
	lda #$17
	ldy #$E0
	clx
	jmp ac_p0_set_24
c7c_rst:
	jsr c7c_seek
	ldx #$60
.pg:	stx .cp+4
	cly
.lp:	sty .cp+3
.cp:	tai $1A00, $6000, 32
	tya
	clc
	adc #32
	tay
	bne .lp
	inx
	bpl .pg
c7c_rd_ok:
	jmp chk_cold_sig
cd_cold_args:
	.db 0, $60, 0, >COLD_SEC, <COLD_SEC, 1

call_cold2:
	ldy #BK_COLD2
	bra call_cold_ex
call_cold:
	ldy #BK_COLD
call_cold_ex:
	sta .cj+1
	tma #6
	pha
	tya
	tam #6
.cj:	jsr $C000
	pla
	tam #6
	rts

; ---------------------------------------------------------------- lifecycle
modent:
	pha
	stz eng
	ldx #10
.mz:	stz armed,x
	dex
	bpl .mz
	stz held
	lda #$5A
	sta mwr_cur
	lda FINEADC
	cmp #$6D
	bne .sk4c
	lda FINEOP
	sta orig_4cc4
.sk4c:	pla
	jsr ensure_cold79
	lda cold_ok
	beq .no_cb
	lda #$26
	jsr call_cold2          ; cold_ac_detect (0 writes on SuperCD!)
	lda ac_ok
	beq .no_cb
	jsr c7c_seek
	lda #BK_COLD2
	sta <t0
	lda #1
	sta <t1
	lda #$50
	jsr call_cold2
	inc c7c_card_ok
.no_cb:	jmp reset_cache_state

idlework:
idlelate:
	lda eng
	beq lateup
	lda cur_ac
	bne .go_iw
	lda s2_vb_ok
	bne lateup
.go_iw:	lda #$23
	jmp call_cold
lateup:
vacate:
	rts

leave:
	tma #3
	pha
	lda #GAMEBANK
	tam #3
	jsr full_disengage
	pla
	tam #3
	jmp zall_wait

; ---------------------------------------------------------------- MWR & fine-X & hook
set_mwr50:
	lda #$50
	.db $2C
set_mwr5a:
	lda #$5A
set_mwr:
	sta mwr_cur
	php
	sei
	st0 #9
	sta VDC_DATA_L
	st2 #0
	lda <VDCREG
	sta VDC_SR
	plp
	rts

sprop:
	lda eng
	beq .x
	lda held
	bne .x
	lda FINEADC
	cmp #$6D
	bne .x
	lda #<ZERO09
	sta FINEOP
	inc nfz
	bne .x
	inc nfz+1
.x:	rts

sprest:
	lda FINEADC
	cmp #$6D
	bne .x
	lda orig_4cc4
	sta FINEOP
.x:	rts

hookin:
	lda #$4A
	jmp call_cold2

hookout:
	lda #$4D
	jmp call_cold2

mhook:
	pha
	lda eng
	beq .gm
	lda held
	bne .gm
	lda cur_mode
	bne .gm                 ; Mode 1 keeps hardware BXR = 0; only Mode 0 scrolls via BXR = dn
	lda dn
	bra .w_bx
.gm:	cla
.w_bx:	sta pend_bxr
	inc PASS
	jsr sprop
	pla
	rts

zstart:
	lda #<($772 * 16)
	sta zpos_lo
	lda #>($772 * 16)
	sta zpos_hi
	lda #POOLCAP
	sta zpend
	rts

zchunk:
	lda zpend
	beq .x
	cmp #ZCHUNK
	bcc .n
	lda #ZCHUNK
.n:	sta cur_b4
	sec
	lda zpend
	sbc cur_b4
	sta zpend
	lda zpos_lo
	ldy zpos_hi
	jsr vdc_mawr
.tl:	ldx #16
.wl:	st1 #0
	st2 #0
	dex
	bne .wl
	clc
	lda zpos_lo
	adc #16
	sta zpos_lo
	bcc .nc
	inc zpos_hi
.nc:	dec cur_b4
	bne .tl
.x:	rts

zall_wait:
	jsr zstart
.lp:	jsr zchunk
	lda zpend
	bne .lp
	rts

zall_wait_mawr:
	lda <VDCREG
	pha
	jsr zall_wait
	php
	sei
	st0 #0
	lda OP_MAWRLO
	sta VDC_DATA_L
	lda OP_MAWRHI
	sta VDC_DATA_H
	pla
	sta <VDCREG
	sta VDC_SR
	plp
	rts

palz:
	lda pal2_n
	ora pal3_n
	beq .pz_x
	ldx #2
.pz_z:	stz pal_vce_dirty,x
	dex
	bpl .pz_z
	php
	sei
	lda #$20
	sta VCE_CTA_L
	stz VCE_CTA_H
	ldx #$3E
.pz_l:	stz PALRAM + 64,x
	stz PALRAM + 65,x
	stz VCE_DATA_L
	stz VCE_DATA_H
	dex
	dex
	bpl .pz_l
	plp
.pz_x:	rts

pal_sync:
	lda #$6B
	jmp call_cold2

maybe_pal_sync:
	lda pal_vce_dirty
	beq .mps_x
	tst #$08, LOCKB
	bne .mps_x
	jmp pal_sync
.mps_x:	rts

wait_split2_safe:
	php
	pla
	bit #$04
	bne .ok
	lda SPLITN
	cmp #2
	bcs .ok
	lda FRAMES
	sta <t0
.lp:	lda SPLITN
	cmp #2
	bcs .ok
	lda FRAMES
	sec
	sbc <t0
	cmp #2
	bcc .lp
.ok:	rts

disengage_hw:
	lda mwr_cur
	cmp #$5A
	bne .sync
	lda hooked
	beq .sk_w
.sync:	jsr wait_split2_safe
.sk_w:	jsr sprest
	jsr set_mwr5a
	lda hooked
	beq .no_hk
	lda cold_dgen
	jsr ensure_cold79
	jsr hookout
.no_hk:	stz BXRV
	stz pend_bxr
	stz vram_valid
	rts

full_disengage:
	lda cold_dgen
	jsr ensure_cold79
	jsr disengage_hw
	lda eng
	beq .fd_nd
	lda cur_ac
	beq .fd_nd
	lda ws8_dirty
	beq .fd_nd
	stz ws8_dirty
	lda #$17
	jsr call_cold2
.fd_nd:
	jsr palz
	lda eng
	beq .skz
	jsr zstart
.skz:	stz eng
	stz cur_ac
	stz held
	stz cut
	stz upl
	stz armed
	jmp reset_cache_state

chk_alloc:
	lda WINDOW
	ora TXTPAGE
	ora MENUST
	bne .ovf
	clx
.lp:	lda ALLOCEND,x
	beq .ok
	cmp #POOLPG
	bcs .ovf
	inx
	cpx #48
	bne .lp
.ok:	clc
	rts
.ovf:	sec
	rts

; ---------------------------------------------------------------- row entry ($81:6C8E)
rowent:
	lda ROWCNT
	beq .row0
	lda cut
	bne .cut_y
	jmp .pass_rg
.cut_y:	stz ROWGAME
	clc
	rts

.row0:
	stz cut
	stz upl
	lda <ZP_MODE
	cmp #$0C
	bne .go_no
	jsr find_scene
	cmp #$FF
	bne .r0_ist
.go_no:	jmp .not_ours
.r0_ist:stz STUB_T0OK
	stz s2_latched
	sta pend_mode
	lda FRAMES
	sta lastrf
	jsr read_timer_7f
	sta row_timer
	jsr adv_s2_vb
.novb:	tst #$08, LOCKB
	beq .r0_br
	stz early_valid
	bra .r0_fb
.r0_br:	lda early_valid
	bne .r0_has
	lda SPLITN
	bne .r0_fb
.r0_anch:
	lda row_timer
	sta prev_early_rt
	lda #1
	sta early_valid
	cla
	bra .r0_okl
.r0_has:lda prev_early_rt
	sec
	sbc row_timer
	bcs .r0_nw
	adc timer_per
.r0_nw:	ldx SPLITN
	bne .r0_s1
	cmp #16
	bcs .r0_anch
	cmp #2
	bcc .r0_anch
	bra .r0_okl
.r0_s1:	cmp #100
	bcc .r0_okl
	cla
.r0_okl:cmp #66
	bcc .r0_sub
	lda #66
.r0_sub:sta row_vlim
	lda #86
	sec
	sbc row_vlim
.r0_vok:pha
	clc
	adc #4
	tax
	pla
	bra .r0_lim
.r0_fb:	lda #56
	ldx #60
.r0_lim:sta row_vlim
	stx row_vlim_hi
	bra .is_target_go

.not_ours:
	lda eng
	ora armed
	beq .chk_partners
	jsr full_disengage
.chk_partners:
	.if PARTNER_65 | PARTNER_XY | PARTNER_63 | PARTNER_52
	lda SCENE
	ldy STUB_CURBLK
	ldx #4
.plp:	cmp .pt_sc,x
	bne .pnx
	tya
	cmp .pt_ar,x
	bne .pass_game
	lda .pt_bk,x
	beq .pass_game
	sta STUB_CURMOD
	lda zpend
	beq .p_noz
	jsr zall_wait_mawr
.p_noz:	stz ROWGAME
	pla
	pla
	jmp STUB_ROWM
.pnx:	dex
	bpl .plp
	.endif
.pass_game:
	stz STUB_T0OK
.pass_rg:
	lda #1
	sta ROWGAME
	sec
	rts

.is_target_go:
	tsx
	lda eng
	beq .not_eng
	lda SCENE
	cmp eng_sc
	beq .same_sc
	jsr full_disengage
	bra .not_eng

.same_sc:
	cpx #SLOAD
	bne .check_hold
	tst #$08, LOCKB
	beq .check_hold
	jsr full_disengage
.arm_pass:
	lda #1
	sta armed
	bra .pass_game

.not_eng:
	tst #$08, LOCKB
	beq .bright_check
	cpx #SLOAD
	bne .maybe_setup
	bra .arm_pass
.bright_check:
	cpx #SMAIN
	bne .pass_game
	lda #1
	sta armed
	bra .setup_ok
.maybe_setup:
	lda armed
	beq .pass_game
	cpx #SMAIN
	bne .pass_game
.setup_ok:
	lda OP_FARLO
	ora OP_FARHI
	bne .pass_game
	lda OP_MIDMASK
	cmp #$1F
	bne .pass_game
	jsr chk_alloc
	bcs .pass_game
	lda PALRAM + 4
	ora PALRAM + 5
	ora PALRAM + 36
	ora PALRAM + 37
	beq .pass_game

	stz armed
	lda SCENE
	sta eng_sc
	jsr zp_enter
	jsr do_setup
	lda #1
	sta eng
	stz held
	bra .engaged_go_nz

.check_hold:
	jsr chk_alloc
	bcs .do_hold
	lda held
	beq .engaged_go
	jsr reset_cache_state
	stz held
	stz vram_valid
	bra .engaged_go

.do_hold:
	lda #1
	sta held
	jsr disengage_hw
	jmp .pass_rg

.engaged_go:
	jsr zp_enter
.engaged_go_nz:
	jsr maybe_pal_sync
.nsync:
	lda <ZP_PROP
	cmp cur_propl
	bne .rprop
	lda <ZP_PROP+1
	cmp cur_proph
	beq .prop_ok
.rprop:	jsr copy_prop
.prop_ok:
	jsr set_mwr50
	jsr hookin
	inc n_eng
	bne .ne
	inc n_eng+1
.ne:	lda #1
	sta cut
	stz ROWGAME
	lda cur_mode
	bne .run1
	jsr ownrows59
	bra .fin_rows
.run1:	jsr ownrows61
.fin_rows:
	clc
	lda OP_NEARPTR+1
	adc #$10
	sta OP_NEARPTR+1
	clc
	lda OP_MIDPTR+1
	adc #$10
	sta OP_MIDPTR+1
	clc
	lda OP_MAWRHI
	adc #$04
	sta OP_MAWRHI
	jsr zp_leave
	clc
	rts
	.if PARTNER_65 | PARTNER_XY | PARTNER_63 | PARTNER_52
.pt_sc:	.db 65, 63, 60, 68, 52
.pt_ar:	.db 38, 36, 36, 46, 34
.pt_bk:	.db PARTNER_65, PARTNER_63, PARTNER_XY, PARTNER_XY, PARTNER_52
	.endif

bump_stamp:
	inc cur_stamp
	bne .bs_ok
	inc cur_stamp
	bra clear_stamps
.bs_ok:	rts

clear_stamps:
	lda #$56
	jmp call_cold2

copy_prop:
	lda #$6E
	jmp call_cold2

do_setup:
	lda FRAMES
	pha
	lda #$47
	jsr call_cold2
	jsr copy_prop

	tma #4
	pha
	lda #BK_M0HI
	tam #4
	lda #$D0
	ldx #$80
	jsr .tii4k
	lda #BK_SCRATCH1
	tam #4
	lda #$C0
	ldx #$90
	jsr .tii4k
	pla
	tam #4

	lda cur_mode
	beq .s0
	lda #$03
.s0:	jsr call_cold
	pla
	sta FRAMES
	sta lastrf
	stz s2_vb_ok
	rts
.tii4k:	sta .tc+2
	stx .tc+4
	stz .tc+1
	stz .tc+3
	ldx #128
.tlp:
.tc:	tii $D000, $8000, 32
	lda .tc+1
	clc
	adc #32
	sta .tc+1
	sta .tc+3
	bcc .tnx
	inc .tc+2
	inc .tc+4
.tnx:	dex
	bne .tlp
	rts

; ---------------------------------------------------------------- shared VRAM/VDC/shift helpers (used by $7E & $79)
rv_load_mbase:
	txa
	clc
	adc mbase_lo
	sta <t0
	lda mbase_hi
	adc #0
	sta <t1
rv_tile_80:
	jsr mul32_x
	sta rv_d0+1
	sta rv_d1+1
	lda <t8
	clc
	adc #$80
	sta rv_d0+2
	sta rv_d1+2

; Read 32 bytes from VRAM tile word index (t0=lo, t1=hi) into (rv_d0/rv_d1)
read_vram_tile:
	jsr tile_vram_addr
	jsr vdc_marr
	clx
rv_lp:	lda VDC_DATA_L
rv_d0:	sta $0000,x
	inx
	lda VDC_DATA_H
rv_d1:	sta $0000,x
	inx
	cpx #32
	bne rv_lp
	rts

tile_vram_addr:
	lda <t0
	asl a
	rol <t1
	asl a
	rol <t1
	asl a
	rol <t1
	asl a
	rol <t1
	ldy <t1
	rts

vdc_mawr:
	php
	sei
	st0 #0
	bra vdc_rw_com
vdc_marr:
	php
	sei
	st0 #1
vdc_rw_com:
	sta VDC_DATA_L
	sty VDC_DATA_H
	st0 #2
	lda #2
	sta <VDCREG
	plp
	rts

mul32_x:
	txa
	asl a
	asl a
	asl a
	asl a
	asl a
	pha
	txa
	lsr a
	lsr a
	lsr a
	sta <t8
	pla
	rts

mul8_x70:
	pha
	asl a
	asl a
	asl a
	tay
	pla
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #$70
	tax
	tya
	rts

set_near_src:
	jsr mul32_x
	pha
	lda <t8
	clc
	adc #$60
	tay
	pla
	rts

sp_set_l:
	jsr set_near_src
	sta sp_sl+1
	sty sp_sl+2
	rts

sp_set_r:
	jsr set_near_src
	sta sp_sr+1
	sty sp_sr+2
	rts

set_sp_lr:
	ldx <c_nL
	bmi .nl0
	jsr sp_set_l
	bra .chk_r
.nl0:	stz sp_sl+2
.chk_r:	ldx <c_nR
	bmi .nr0
	jmp sp_set_r
.nr0:	stz sp_sr+2
	rts

; Shift 32-byte planar tile from sp_sl/sp_sr into bank t6 at (sp_sd+2, t7). A = phase (1..7).
; Safe to call from both $7E (MPR5) and $79 (MPR6): saves/restores MPR6 around BK_UTIL mapping.
sp_run:
	tax
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	lda <t7
	sta sp_sd+1
	lda #BK_NEAR
	tam #3
	lda <t6
	tam #4
	lda #BK_UTIL
	tam #6
	jsr sp_run_core
	jmp pop643_rts
sp_run_core:
	txa
	asl a
	clc
	adc #$C0
	sta sp_tl+2
	inc a
	sta sp_tr+2
	ldy #31
sp_lp:	cla
	ldx sp_sl+2
	beq sp_nl
sp_sl:	lda $6000,y
	tax
sp_tl:	lda $C000,x
sp_nl:	sta <t0
	ldx sp_sr+2
	beq sp_nr
sp_sr:	lda $6000,y
	tax
sp_tr:	lda $C100,x
sp_nr:	ora <t0
sp_sd:	sta $8000,y
	dey
	bpl sp_lp
	rts

ac_preshift_pair_a:
	sta <t5
	tma #3
	pha
	tma #6
	pha
	lda #BK_NEAR
	tam #3
	lda #BK_UTIL
	tam #6
	ldx <c_nL
	jsr .ps_side
	sta .b_l
	stx .b_l+1
	sty .b_l+2
	ldx <c_nR
	jsr .ps_side
	sta .b_r
	stx .b_r+1
	sty .b_r+2
	lda #$C2
	ldx #4
	ldy <t5
	bne .ps_go
	jsr ac_skip32_p0
	lda #$C4
	ldx #3
.ps_go:	sta .b_sl+2
	inc a
	sta .b_sr+2
	stx <t4
.b_dn:	cly
.b_lp:
.b_l:	ldx $6000,y
.b_sl:	lda $C400,x
.b_r:	ldx $6000,y
.b_sr:	ora $C500,x
	sta $1A00
	iny
	cpy #32
	bne .b_lp
	lda .b_sl+2
	clc
	adc #4
	sta .b_sl+2
	inc a
	sta .b_sr+2
	dec <t4
	beq .ps_end
	jsr ac_skip32_p0
	bra .b_dn
.ps_end:lda <t5
	bne .p_ret
	jsr ac_skip32_p0
.p_ret:	pla
	tam #6
	pla
	tam #3
	rts
.ps_side:
	txa
	bmi .ps_z
	jsr set_near_src
	tax
	lda #$BE
	rts
.ps_z:	ldx #$EA
	ldy #$EA
	lda #$82
	rts
ac_skip32_p0:
	lda $1A02
	clc
	adc #32
	sta $1A02
	bcc .sk_x
	inc $1A03
	bne .sk_x
	inc $1A04
.sk_x:	rts

; Composite Mode 1 edge tile into BK_EDATA0/1 (called from $79 at MPR6; swaps MPR6=BK_UTIL safely).
; Inputs: c_nL, c_nR, c_mt, dn, cur_eid_l, cur_eid_h, pal_fit_p.
edge_comp_7e:
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha

	lda #BK_NEAR
	tam #3
	lda #BK_UTIL
	tam #6
	lda dn
	asl a
	clc
	adc #$C0
	sta .em_tl+2
	sta .e_tl+2
	inc a
	sta .em_tr+2
	sta .e_tr+2

	lda <c_nL
	jsr .em_set
	sta .em_sl+1
	stx .em_sl+2
	lda <c_nR
	jsr .em_set
	sta .em_sr+1
	stx .em_sr+2
	bra .m_lp_s
.em_set:bmi .m_noz
	jmp mul8_x70
.m_noz:	ldx #0
	rts
.m_lp_s:
	ldy #7
.mlp:	cla
	ldx .em_sl+2
	beq .mr_c
.em_sl:	lda $7000,y
	tax
.em_tl:	lda $C000,x
.mr_c:	sta <t0
	ldx .em_sr+2
	beq .mr0
.em_sr:	lda $7000,y
	tax
.em_tr:	lda $C100,x
.mr0:	ora <t0
	eor #$FF
	sta inv_mask,y
	dey
	bpl .mlp

	lda #BK_NPAL
	tam #3
	lda pal_fit_p
	clc
	adc #BK_MP2
	tam #4
	ldx <c_mt
	jsr mul32_x
	sta .em_mr+1
	lda <t8
	clc
	adc #$80
	sta .em_mr+2
.em_mr:	tii $8000, tmp_tile, 32

.ed_cdram:
	lda #BK_EDATA0
	ldx cur_eid_h
	beq .eb_ok
	lda #BK_EDATA1
.eb_ok:	tam #4
	ldx cur_eid_l
	jsr mul32_x
	sta .e_sd+1
	lda <t8
	clc
	adc #$80
	sta .e_sd+2

.cp_base:
	ldx <c_nL
	jsr .e_ptr
	sta .e_sl+1
	sty .e_sl+2
	ldx <c_nR
	jsr .e_ptr
	sta .e_sr+1
	sty .e_sr+2

.comp:	ldy #31
.clp:	tya
	lsr a
	and #7
	tax
	lda tmp_tile,y
	and inv_mask,x
	sta <t1
	ldx .e_sl+2
	beq .el0
.e_sl:	lda $6000,y
	tax
.e_tl:	lda $C000,x
	ora <t1
	sta <t1
.el0:	ldx .e_sr+2
	beq .est
.e_sr:	lda $6000,y
	tax
.e_tr:	lda $C100,x
	ora <t1
.est:
.e_sd:	sta $8000,y
	dey
	bpl .clp

	jmp pop643_rts
.e_ptr:	bpl .e_go
	cly
	rts
.e_go:	jmp set_near_src

snap_pass_ops:
	stz pbat_n
	lda OP_MAWRLO
	sta <bat_lo
	lda OP_MAWRHI
	sta <bat_hi
	lda OP_NEARPTR+1
	sta nptr_hi0
	lda OP_MIDPTR
	and #$60
	sta mvar_cur
	cmp m0_prev_mv
	beq .mv_same
	sta m0_prev_mv
	stz mv_cnt
	bra .mv_ok
.mv_same:
	inc mv_cnt
.mv_ok:
	lda OP_MIDPTR+1
	sta mptr_hi0
	lda OP_MIDOFF
	sta moff_cur
	clc
	lda CAMX
	adc #16
	sta <t0
	lda CAMX+1
	adc #0
	sta <t1
	lda <t0
	and #7
	sta dn
	lsr <t1
	ror <t0
	lsr <t1
	ror <t0
	lsr <t1
	ror <t0
	lda <t0
	sta n0_cur
	rts

calc59_mid:
	clc
	lda CAMX
	adc #16
	sta <t0
	lda CAMX+1
	adc #0
	sta <t1
	cmp #$80
	ror <t1
	ror <t0
	lda dn
	clc
	adc #8
	sta <t2
	sec
	lda <t0
	sbc <t2
	sta <t0
	lda <t1
	sbc #0
	sta <t1
	lda <t0
	and #7
	sta ph59
	jsr calc59_banks
	ldx #3
.sr:	lda <t1
	asl a
	ror <t1
	ror <t0
	dex
	bne .sr
	lda <t0
	and #$1F
	sta m0_59
	rts

; Input: A = ph59 (0..7). Sets m0_bk_lo, m0_bk_hi, m0_ahi_off ($80 or $90).
calc59_banks:
	beq .x
	dec a
	pha
	clc
	adc #BK_M0CACHE
	sta m0_bk_lo
	pla
	lsr a
	php
	clc
	adc #BK_M0HI
	sta m0_bk_hi
	lda #$80
	plp
	bcc .ao
	lda #$90
.ao:	sta m0_ahi_off
.x:	rts

m0_baty_e:
	.db 0,2,4,6,8,10,12,14,16,18,20,22,24,26,28,30,32,34,36,38,40,42,44,46,48,50,52,54,56,58,60,62,64
m0_baty_o:
	.db $80,$82,$84,$86,$88,$8A,$8C,$8E,$90,$92,$94,$96,$98,$9A,$9C,$9E,$A0,$A2,$A4,$A6,$A8,$AA,$AC,$AE,$B0,$B2,$B4,$B6,$B8,$BA,$BC,$BE,$C0

m0_load_row_mask:
	clc
	adc #$90
	sta .rm_t+2
	sta .rm_l1+2
	lda n0_cur
	cmp #224
	bcs .rm_wr
	sta .rm_t+1
	clc
	adc #32
	sta .rm_l1+1
.rm_t:	tii $9000, $7600, 32
.rm_l1:	lda $9020
	sta $7620
	rts
.rm_wr:	lda .rm_t+2
	sta .rm_wl+2
	ldx n0_cur
	cly
.rm_wl:	lda $9000,x
	sta $7600,y
	inx
	iny
	cpy #33
	bne .rm_wl
	rts

m0_cp_wrap:
	sta .mc_r+2
	ldx <t7
	cly
.mc_r:	lda $8000,x
	sta M0_WRAP64,y
	inx
	bne .mc_nx
	lda .mc_r+2
	eor #1
	sta .mc_r+2
.mc_nx:	iny
	cpy #66
	bne .mc_r
	lda #>M0_WRAP64
	ldx #<M0_WRAP64
	rts

build_m0_ph0:
	lda m0_bat_pre_ok
	beq .scd_ph0
	lda #$20
	jsr call_cold2
	bcc .scd_ph0
	rts
.scd_ph0:
	lda #$59
	jmp call_cold2

build_m0_nz:
	lda m0_bat_pre_ok
	beq .nz_slow
	lda #$1D
	jsr call_cold2
	bcc .nz_slow
	rts
.nz_slow:
	lda m0_part
	cmp #2
	beq .res_in
	lda m0_nz_dst
	bne .inv_b
	stz m0_nz_ok
	bra .inv_d
.inv_b:	stz m0_b_ok
.inv_d:	jsr bump_stamp
	lda #$FF
	sta m0_b_row
	stz <z_s0
	lda #POOLCAP
	sta <z_s1
	lda m0_part
	bne .go_m0
	lda #8
	sta m0_stop_row
	bra .go_m0
.res_in:lda m0_p_s0
	sta <z_s0
	lda m0_p_s1
	sta <z_s1
.go_m0:	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	lda #BK_UTIL
	tam #3
	lda #BK_EDATA2
	tam #4
	lda m0_nz_dst
	beq .dst_a
	lda #BK_M0_CB
	tam #6
.dst_a:	lda m0_nz_dst
	clc
	adc #$70
	sta .bwos0+2
	sta .bwos1+2
	lda #$7E
	clc
	adc m0_nz_dst
	sta .sk0_0+2
	lda #$79
	clc
	adc m0_nz_dst
	sta .sahi0+2
	lda #$7A
	clc
	adc m0_nz_dst
	sta .salo0+2
	lda #$7D
	clc
	adc m0_nz_dst
	sta .sms0+2

	lda m0_part
	cmp #2
	beq .sk_tw_res
	lda m0_skip_tw
	bne .sk_tw
	lda m0_tw_b_n0
	cmp n0_cur
	bne .do_tw_run
	lda m0_tw_dst
	cmp m0_nz_dst
	beq .sk_tw
.do_tw_run:
	lda m0_nz_dst
	clc
	adc #$70
	jsr m0_tw_run
	lda n0_cur
	sta m0_tw_b_n0
	lda m0_nz_dst
	sta m0_tw_dst
.sk_tw:
	lda #BK_NPAL
	tam #4
	lda cur_stamp
	sta <z_stamp
	lda m0_part
	beq .ns_st
	lda <z_stamp
	sta m0_b_stamp
.ns_st:	lda m0_59
	sta <z_m0
	lda pw_done
	sta <z_pw_done
	stz <row_idx
	bra .mk_yidx
.sk_tw_res:
	lda m0_b_stamp
	sta <z_stamp
	lda m0_59
	sta <z_m0
	lda pw_done
	sta <z_pw_done
	lda m0_b_row
	sta <row_idx
.mk_yidx:
	lda <z_m0
	cmp m0_yidx_m0
	bne .my_go
	lda mvar_cur
	cmp m0_yidx_mv
	beq .row_lp
.my_go:	lda <z_m0
	sta m0_yidx_m0
	lda mvar_cur
	sta m0_yidx_mv
	clx
.my_lp:	txa
	clc
	adc <z_m0
	and #$1F
	ora mvar_cur
	sta $7640,x
	ora #$80
	sta $7680,x
	inx
	cpx #33
	bne .my_lp
.row_lp:
	lda m0_stop_row
	bpl .rl_go
	lda FRAMES
	cmp lastrf
	bne .j_pyld
	jsr row_elapsed
	clc
	adc #2
	cmp row_vlim_hi
	bcc .rl_go
.j_pyld:jmp .part_yld
.rl_go:	lda #BK_EDATA1
	tam #4
	lda <row_idx
	jsr m0_load_row_mask
	lda #BK_NPAL
	tam #4
	ldy <row_idx
	tya
	lsr a
	clc
	adc #$70
	adc m0_nz_dst
	sta .bwos0+2
	sta .bwos1+2
.sk_rbase:
	jsr ac_get_baty_ptr
	sta .wby+1
	stx .wby+2
	tya
	lsr a
	tay
	lda #$40
	bcc .sv_rb
	lda #$80
.sv_rb:	sta .ryidx+1
	tya
	clc
	adc #$96
	sta .p59_lo0+2
	sta .p_1+2
	adc #4
	sta .p59_hi+2
	clx
.sp_cell:
	lda $7600,x
	bpl .sp_nxt
.ryidx:	ldy $7640,x
.p59_hi:lda $9A00,y
	bmi .sp_nxt
	bne .p_1
.p59_lo0:
	lda $9600,y
	tay
	lda $8600,y
	cmp <z_stamp
	bne .miss0
	lda $8700,y
.wr_slot:
.wby:	ldy m0_baty_e,x
.bwos0:	sta $7000,y
	lda #((>POOLBASE) | $10)
.bwos1:	sta $7001,y
.sp_nxt:
	inx
	cpx #33
	bne .sp_cell
.row_nx:
	inc <row_idx
	lda <row_idx
	cmp #8
	beq .j_done
	jmp .row_lp
.j_done:jmp .done
.miss0:	lda <z_s0
	cmp <z_s1
	bcs .sp_nxt
	stx <prev_ca
	ldx <z_s0
	inc <z_s0
	lda <z_stamp
	sta $8600,y
	cla
	clc
	bra .km_emit
.p_1:	lda $9600,y
	tay
	lda $8E00,y
	cmp <z_stamp
	beq .hit1
	lda <z_s0
	cmp <z_s1
	bcs .sp_nxt
	dec <z_s1
	stx <prev_ca
	ldx <z_s1
	lda <z_stamp
	sta $8E00,y
	lda #$80
	sec
	bra .km_emit
.hit1:	lda $8F00,y
	bra .wr_slot
.km_emit:
.sms0:	sta SL_MISS_M3,x
	lda $9E00,y
.sahi0:	sta SL_AHI_M3,x
	lda $8900,y
.salo0:	sta SL_ALO_M3,x
	tya
.sk0_0:	sta SL_K0_M3,x
	txa
	bcc .km_0
	adc #(<POOLBASE - 1)
	sta $8F00,y
	ldx <prev_ca
	jmp .wr_slot
.km_0:	adc #<POOLBASE
	sta $8700,y
	ldx <prev_ca
	jmp .wr_slot

.part_yld:
	lda <row_idx
	sta m0_b_row
	lda <z_s0
	sta m0_p_s0
	lda <z_s1
	sta m0_p_s1
	lda n0_cur
	sta m0_p_n0
	lda m0_59
	sta m0_p_m0
	lda mvar_cur
	sta m0_p_mvar
	lda m0_nz_dst
	sta m0_p_dst
	lda <row_idx
	beq .py_k
	lda #$FF
	sta m0_tw_b_n0
.py_k:	bra .dn_out
.done:	lda #$FF
	sta m0_b_row
	sta m0_tw_b_n0
	clx
	lda #1
	ldy m0_nz_dst
	beq .sv_a
	ldx #6
	sta m0_b_ok
	bra .sv_st
.sv_a:	sta m0_nz_ok
.sv_st:	lda <z_s0
	sta m0_nz_s0,x
	lda <z_s1
	sta m0_nz_s1,x
	lda #POOLCAP
	sec
	sbc <z_s1
	clc
	adc <z_s0
	sta m0_nz_sl,x
	lda n0_cur
	sta m0_nz_n0,x
	lda m0_59
	sta m0_nz_m0,x
	lda mvar_cur
	sta m0_nz_mvar,x
.dn_out:stz m0_part
	jmp pop643_rts

m0_tw_run:
	sta .tii1+4
	sta .tii2+4
	sta .tii3+4
	clc
	adc #4
	sta .tw_cmp+1
	stz .tii1+3
	lda #22
	sta .tii2+3
	lda #44
	sta .tii3+3
	lda n0_cur
	asl a
	sta <t7
	cla
	rol a
	ora #$80
	sta <t4
.tw_lp:	lda <t4
	ldx <t7
	cpx #$BF
	bcc .tw_dir
	jsr m0_cp_wrap
.tw_dir:stx .tii1+1
	sta .tii1+2
	sta .tii2+2
	sta .tii3+2
	txa
	clc
	adc #22
	sta .tii2+1
	adc #22
	sta .tii3+1
.tii1:	tii $8000, $7000, 22
.tii2:	tii $8016, $7016, 22
.tii3:	tii $802C, $702C, 22
	inc <t4
	inc <t4
	lda .tii1+3
	clc
	adc #128
	sta .tii1+3
	php
	pha
	ora #22
	sta .tii2+3
	pla
	ora #44
	sta .tii3+3
	plp
	bcc .tw_j
	inc .tii1+4
	inc .tii2+4
	inc .tii3+4
	lda .tii1+4
.tw_cmp:cmp #$74
	beq .tw_dn
.tw_j:	jmp .tw_lp
.tw_dn:	rts

m0_chk_ab:
	lda m0_nz_ok
	beq .ck_b
	lda <t0
	cmp m0_nz_n0
	bne .ck_b
	lda <t1
	cmp m0_nz_m0
	bne .ck_b
	lda <t2
	cmp m0_nz_mvar
	bne .ck_b
	cla
	rts
.ck_b:	lda m0_b_ok
	beq .miss
	lda <t0
	cmp m0_b_n0
	bne .miss
	lda <t1
	cmp m0_b_m0
	bne .miss
	lda <t2
	cmp m0_b_mvar
	bne .miss
	lda #1
	rts
.miss:	lda #$FF
	rts

m0_sel_a:
	lda m0_nz_s0
	sta slots0
	lda m0_nz_s1
	sta slots1_ptr
	lda m0_nz_sl
	sta slots_cur
	stz m0_sl_src
	lda #BK_UTIL
	bra m0_sel_set
m0_sel_b:
	lda m0_b_s0
	sta slots0
	lda m0_b_s1
	sta slots1_ptr
	lda m0_b_sl
	sta slots_cur
	lda #1
	sta m0_sl_src
	lda #BK_M0_CB
m0_sel_set:
	sta m0_blast_bk
	rts

ownrows59:
	jsr snap_pass_ops
	jsr calc59_mid
	jsr ac_update_dir
	tma #3
	pha
	tma #4
	pha

	lda ph59
	bne .do_nz

	lda ph0_ok
	beq .bld0
	lda n0_cur
	cmp ph0_n0
	bne .bld0
	lda m0_59
	cmp ph0_m0
	bne .bld0
	lda mvar_cur
	cmp ph0_mvar
	beq .ph0_rdy
.bld0:	lda #8
	sta ph0_stop
	jsr build_m0_ph0
.ph0_rdy:
	lda #BK_EDATA1
	tam #4
	lda #$80
	jmp .blast_chk

.do_nz:
	lda n0_cur
	sta <t0
	lda m0_59
	sta <t1
	lda mvar_cur
	sta <t2
	jsr m0_chk_ab
	bmi .bld_nz
	beq .nz_hit
	bra .b_hit
.bld_nz:
	stz m0_skip_tw
	jsr m0_try_resume_part
	bcc .bld_fresh
	lda #8
	sta m0_stop_row
	lda m0_p_dst
	bra .bf_go
.bld_fresh:
	lda m0_tw_b_n0
	cmp n0_cur
	bne .bf_a
	lda m0_tw_dst
	bra .bf_go
.bf_a:	cla
.bf_go:	sta m0_nz_dst
	jsr build_m0_nz
	lda m0_nz_dst
	stz m0_nz_dst
	beq .nz_hit
	bra .b_hit
.nz_hit:
	jsr m0_sel_a
	bra .nz_go
.b_hit:	jsr m0_sel_b
.nz_go:	tam #3
	lda #$70

.blast_chk:
	pha
	lda ph59
	beq .vb_p0
	cla
	bra .vb_pf
.vb_p0:	lda #1
.vb_pf:	sta <t5
	stz <t8
	clx
	lda <bat_hi
	cmp #$04
	bcc .vb_b0
	ldx #7
.vb_b0:	stx <t6
	lda m0_vbat0,x
	beq .vb_do
	lda <bat_lo
	cmp m0_vbat0+1,x
	bne .vb_do
	lda <bat_hi
	cmp m0_vbat0+2,x
	bne .vb_do
	lda n0_cur
	cmp m0_vbat0+3,x
	bne .vb_do
	inc <t8
	lda m0_59
	cmp m0_vbat0+4,x
	bne .vb_do
	lda mvar_cur
	cmp m0_vbat0+5,x
	bne .vb_do
	lda <t5
	cmp m0_vbat0+6,x
	bne .vb_do
	lda #1
	sta <t7
	pla
	jmp .bat_done
.vb_do:	stz m0_vbat0,x
	lda <bat_lo
	sta m0_vbat0+1,x
	lda <bat_hi
	sta m0_vbat0+2,x
	pla

.blast_top:
	sta .b16a+2
	sta .b16b+2
	sta .b16c+2
	stz .b16a+1
	lda #22
	sta .b16b+1
	lda #44
	sta .b16c+1
	stz <row_idx
.b16_l:	jsr row_vdc_begin
.b16a:	tia $7000, VDC_DATA_L, 22
.b16b:	tia $7016, VDC_DATA_L, 22
.b16c:	tia $702C, VDC_DATA_L, 22
	clc
	lda .b16a+1
	adc #128
	sta .b16a+1
	bcc .b16_lo
	inc .b16a+2
	inc .b16b+2
	inc .b16c+2
.b16_lo:clc
	adc #22
	sta .b16b+1
	clc
	adc #22
	sta .b16c+1
	jsr row_bat_adv
	cmp #8
	bne .b16_l

	lda <t8
	bne .wr_vb

	lda #BK_EDATA2
	tam #4
	lda n0_cur
	asl a
	sta <t7
	cla
	rol a
	ora #$90
	sta <t4
.bw_fl:	jsr row_vdc_begin
	lda <t4
	ldx <t7
	cpx #$BF
	bcc .bw_dir
	lda #BK_UTIL
	tam #3
	lda <t4
	jsr m0_cp_wrap
.bw_dir:sta .btia1+2
	sta .btia2+2
	sta .btia3+2
	stx .btia1+1
	txa
	clc
	adc #22
	sta .btia2+1
	adc #22
	sta .btia3+1
.btia1:	tia $9000, VDC_DATA_L, 22
.btia2:	tia $9016, VDC_DATA_L, 22
.btia3:	tia $902C, VDC_DATA_L, 22
	inc <t4
	inc <t4
	jsr row_bat_adv
	cmp #16
	bne .bw_fl

.wr_vb:	stz <t7
	ldx <t6
	lda #1
	sta m0_vbat0,x
	lda n0_cur
	sta m0_vbat0+3,x
	lda m0_59
	sta m0_vbat0+4,x
	lda mvar_cur
	sta m0_vbat0+5,x
	lda <t5
	sta m0_vbat0+6,x

.bat_done:
	pla
	tam #4
	pla
	tam #3
	lda ph59
	beq .p0_ret
	lda #$23
	jsr call_cold2
	jmp set_upl
.p0_ret:stz slots_cur
	stz upl
	rts

m0_try_resume_part:
	lda m0_b_row
	bmi .no
	lda n0_cur
	cmp m0_p_n0
	bne .no
	lda m0_59
	cmp m0_p_m0
	bne .no
	lda mvar_cur
	cmp m0_p_mvar
	bne .no
	lda #2
	sta m0_part
	sec
	rts
.no:	clc
	rts

; Cold fallback builder for Mode 0 slots (dispatched to $79) if prewarm59 isn't done yet
ensure_m0_slots_built:
	lda pw_done
	bmi .done
	lda #$1D
	jmp call_cold
.done:	rts

fetch_m0_keys:
	tma #3
	pha
	lda #BK_NPAL
	tam #3
	lda <t5
	asl a
	asl a
	asl a
	clc
	adc #$62
	sta .fk0+2
	inc a
	sta .fk1+2
	adc #5
	sta .fk2+2
	ldx <t4
.fk0:	lda $6200,x
	sta <c_nL
.fk1:	lda $6300,x
	sta <c_nR
.fk2:	lda $6800,x
	tax
	pla
	tam #3
	txa
	rts

build_slot59_raw:
	lda <t8
	sta sp_sd+2
	ldx <c_nL
	beq .nl0
	jsr sp_set_l
	bra .chk_r
.nl0:	stz sp_sl+2
.chk_r:	ldx <c_nR
	beq .nr0
	jsr sp_set_r
	bra .go
.nr0:	stz sp_sr+2
.go:	lda ph59
	jsr sp_run
	tma #3
	pha
	lda #BK_NPAL
	tam #3
	ldx <t4
	ldy ph59
	lda bit_tab-1,y
	ldy <t5
	bne .m1
	ora $6800,x
	sta $6800,x
	bra .mdn
.m1:	ora $7000,x
	sta $7000,x
.mdn:	pla
	tam #3
	rts

row_vdc_begin:
	lda <bat_lo
	ldy <bat_hi
	jmp vdc_mawr

row_bat_adv:
	clc
	lda <bat_lo
	adc #64
	sta <bat_lo
	bcc .nc
	inc <bat_hi
.nc:	inc <row_idx
	lda <row_idx
	rts

m1_scan_n0:
	lda n0_cur
	sta m1_n0_cache
	tma #4
	pha
	tma #6
	pha
	lda #BK_EDATA2
	tam #4
	lda #BK_M0HI
	tam #6

	stz <t5
	lda #$D8
	jsr .set_band
	stz <row_idx
.mr_lp:	ldy <row_idx
	cpy #6
	bne .ck12
	stz <t5
	lda #$DA
	jsr .set_band
	bra .mr_h
.ck12:	cpy #12
	bne .mr_h
	stz <t5
	lda #$DC
	jsr .set_band
.mr_h:	ldy <row_idx
	lda $DF10,y
	bne .mr_go
	cla
	sta $DF00,y
	bra .mr_nx
.mr_go:	tya
	lsr a
	cla
	ror a
	sta <t2                 ; bat_y = $00 (even) or $80 (odd)
	tya
	clc
	adc #$80
	sta .rd_pid+2
	lda <t5
	sta <t4
	lda #33
	sta <t3
	ldx n0_cur
	ldy <t5
.c_lp:
.rd_pid:lda $8000,x
	cmp #$FF
	beq .c_nx
.wpid:	sta $D900,y
	lda <t2
.wcol:	sta $D800,y
	iny
.c_nx:	inc <t2
	inc <t2
	inx                     ; wraps naturally mod 256 inside the 256-byte row page
	dec <t3
	bne .c_lp
	sty <t5
	tya
	sec
	sbc <t4
	ldy <row_idx
	sta $DF00,y
.mr_nx:	inc <row_idx
	lda <row_idx
	cmp #16
	bne .mr_lp

	pla
	tam #6
	pla
	tam #4
	rts

.set_band:
	sta .wcol+2
	inc a
	sta .wpid+2
	rts

slot61_near_alloc:
	lda <t2
	asl a
	eor <t3
	tax
	lda $7000,x
.lp:	cmp #$FF
	beq .new
	tay
	lda $7100,y
	cmp <t2
	bne .nxt
	lda $7200,y
	cmp <t3
	beq .hit
.nxt:	lda $7300,y
	bra .lp
.new:	ldy np_cnt
	cpy #128
	bcc .al
	sec
	rts
.al:	inc np_cnt
	lda <t2
	sta $7100,y
	lda <t3
	sta $7200,y
	lda $7000,x
	sta $7300,y
	tya
	sta $7000,x
	cla
	sta $7400,y
	sta $7500,y
.hit:	clc
	rts

slot61_edge_get:
	lda <z_pid
	asl a
	eor <c_mt
	tax
	lda <z_pid
	lsr a
	lsr a
	eor <c_mt
	and #1
	bne .hb1
	lda $8000,x
	ldy $8200,x
	bra .go_pr
.hb1:	lda $8100,x
	ldy $8300,x
.go_pr:	bmi .miss_new
	bne .l1_a
.l0_a:	tay
.l0:	lda $8400,y
	cmp <z_pid
	bne .nx0
	lda $8800,y
	cmp <c_mt
	bne .nx0
	lda $8A00,y
	eor dn
	and #7
	beq .hit0
.nx0:	lda $8E00,y
	bmi .miss_new
	bne .l1_sw
	lda $8C00,y
	bra .l0_a
.l1_sw:	lda $8C00,y
.l1_a:	tay
.l1:	lda $8500,y
	cmp <z_pid
	bne .nx1
	lda $8900,y
	cmp <c_mt
	bne .nx1
	lda $8B00,y
	eor dn
	and #7
	beq .hit1
.nx1:	lda $8F00,y
	bmi .miss_new
	beq .l0_sw
	lda $8D00,y
	bra .l1_a
.l0_sw:	lda $8D00,y
	bra .l0_a
.miss_new:
	lda #$20
	jsr call_cold
	ldy <t4
	lda <t5
	bne .hit1
.hit0:	lda $9400,y
	sta c_pal
	lda $8A00,y
	and #$80
	sta c_built
	lda $9200,y
	cmp cur_stamp
	bne .gal0
	lda $9000,y
	clc
	rts
.hit1:	lda $9500,y
	sta c_pal
	lda $8B00,y
	and #$80
	sta c_built
	lda $9300,y
	cmp cur_stamp
	bne .gal1
	lda $9100,y
	clc
	rts
.gal0:	ldx slots_cur
	cpx #POOLCAP
	bcs .ovf
	inc slots_cur
	lda cur_stamp
	sta $9200,y
	txa
	sta $9000,y
	lda c_built
	bne .gb0
	lda #3
	bra .g0s
.gb0:	cla
.g0s:	sta SL_MISS_M3,x
	and #3
	beq .g0_nm
	inc pw_mode
.g0_nm:	lda #BK_EDATA0
	bra .g_fin
.gal1:	ldx slots_cur
	cpx #POOLCAP
	bcs .ovf
	inc slots_cur
	lda cur_stamp
	sta $9300,y
	txa
	sta $9100,y
	lda c_built
	bne .gb1
	lda #$83
	bra .g1s
.gb1:	lda #$80
.g1s:	sta SL_MISS_M3,x
	and #3
	beq .g1_nm
	inc pw_mode
.g1_nm:	lda #BK_EDATA1
.g_fin:	sta SL_BANK_M3,x
	lda $9600,y             ; E_ALO_M4[eid_lo]
	sta SL_ALO_M3,x
	lda $9700,y             ; E_AHI_M4[eid_lo]
	sta SL_AHI_M3,x
	tya
	sta SL_K0_M3,x
	txa
	clc
	rts
.ovf:	sec
	rts

mc_set_dn:
	ldx dn
	lda bit_tab-1,x
	sta np_dn_bit
	txa
	dec a
	lsr a
	php
	clc
	adc #BK_NPAIR
	sta np_bk_cur
	lda #$80
	plp
	bcc .nh_ok
	lda #$90
.nh_ok:	sta np_hi_cur
	rts

; Fallback resolver when PID_NPID[dn-1][z_pid] == $FE: canonicalizes (PID_NL, PID_NR) for dn,
; allocates npid in BK_UTIL, and caches into PID_NPID[dn-1][z_pid]. MPR3=BK_UTIL, MPR4=BK_EDATA2.
resolve_npid_fallback:
	ldy <z_pid
	lda $9E00,y
	sta <c_nL
	lda $9F00,y
	sta <c_nR
	tma #6
	pha
	lda #BK_UTIL
	tam #6
	lda dn
	asl a
	clc
	adc #$C0
	sta .sl+2
	inc a
	sta .sr+2
	tma #4
	pha
	lda #BK_ETAGS
	tam #4
	ldx <c_nL
	bmi .lok
	lda $9E00,x
	tax
.sl:	lda $C000,x
	bne .lok
	lda #$FF
	sta <c_nL
.lok:	ldx <c_nR
	bmi .rok
	lda $9E00,x
	tax
.sr:	lda $C100,x
	bne .rok
	lda #$FF
	sta <c_nR
.rok:	pla
	tam #4
	pla
	tam #6
	lda <c_nL
	sta <t2
	lda <c_nR
	sta <t3
	jsr slot61_near_alloc
	bcs rnp_ovf
	tya
	ldy <z_pid
rnp_wnp:sta $9700,y
	rts
rnp_ovf:lda #$FF
	rts

; Blast 16 rows x 66 bytes (33 columns, 128 B/row stride, <=32 B per tia for RCR safety).
blast_rows:
	sta <t1
	sta .tia0+2
	sta .tia1+2
	sta .bl64+2
	sta .bl65+2
	lda m1_blast_lo
	sta <t0
	lda #2
	sta <VDCREG
.lp:	sei
	st0 #0
	lda <bat_lo
	sta VDC_DATA_L
	lda <bat_hi
	sta VDC_DATA_H
	st0 #2
	cli
	lda <t0
	sta .tia0+1
	clc
	adc #32
	sta .tia1+1
	adc #32
	sta .bl64+1
	inc a
	sta .bl65+1
.tia0:	tia $0000, VDC_DATA_L, 32
.tia1:	tia $0000, VDC_DATA_L, 32
.bl64:	lda $0040
	sta VDC_DATA_L
.bl65:	lda $0041
	sta VDC_DATA_H
	lda <t0
	eor #$80
	sta <t0
	bmi .nc
	inc <t1
	inc .tia0+2
	inc .tia1+2
	inc .bl64+2
	inc .bl65+2
.nc:	clc
	lda <bat_lo
	adc #64
	sta <bat_lo
	bcc .nc2
	inc <bat_hi
.nc2:	dex
	bne .lp
	rts

m1_chk_nmv:
	lda m1_bat_ok
	beq .no
	lda n0_cur
	cmp m1_bat_n0
	bne .no
	lda moff_cur
	cmp m1_bat_moff
	bne .no
	lda mvar_cur
	cmp m1_bat_mvar
	rts
.no:	lda #1
	rts

ownrows61:
	jsr snap_pass_ops
	stz slots_cur
	stz pw_mode
	stz m1_blast_lo
	stz ac_dn0_ovl
	tma #3
	sta cur_mcol
	tma #4
	pha
	tma #6
	pha

	lda cur_ac
	beq .scd_m1
	lda #$3E
	jsr call_cold
	bra .blast_m1
.scd_m1:
	; Check 1-entry M1_BAT_OUT cache (n0_cur, moff_cur, mvar_cur, dn)
	jsr m1_chk_nmv
	bne .no_cb_hit
	lda dn
	cmp m1_bat_dn
	bne .no_cb_hit
	lda m1_bat_slots
	sta slots_cur
.blast_m1:
	lda m1_blast_bk
	tam #6
	jmp .do_blast

.no_cb_hit:
	lda edge_cnt_h
	beq .ec_ok
	cmp #2
	bcs .ec_rst
	lda edge_cnt_l
	cmp #248
	bcc .ec_ok
.ec_rst:lda #$3B
	jsr call_cold2
.ec_ok:	jsr bump_stamp
	lda n0_cur
	cmp m1_n0_cache
	beq .n0_ok
	jsr m1_scan_n0
.n0_ok:	lda moff_cur
	cmp m1_cached_moff
	beq .mb_ok
	; Rebuild MID_BAT & moff_tab via cold2 bank $7C
	lda #$32
	jsr call_cold2
.mb_ok:
	; Skip 16x66B MID_BAT copy on dn!=0 when (n0, moff, mvar) match current M1_BAT_OUT (-19k cy!)
	lda dn
	beq .do_tii
	jsr m1_chk_nmv
	bne .do_tii
	stz m1_did_tii
	lda #BK_M0HI
	tam #6
	bra .after_tii
.do_tii:
	lda #1
	sta m1_did_tii
	lda #BK_SCRATCH1
	tam #4
	lda #BK_M0HI
	tam #6
	lda mvar_cur
	lsr a
	lsr a
	ora #$80
	sta .t0+2
	stz .t0+1
	stz .t0+3
	lda #$D0
	sta .t0+4
	ldx #16
.cp_mb:
	lda #3
	sta <t0
.mb3:
.t0:	tii $8000, $D000, 22
	lda .t0+1
	clc
	adc #22
	sta .t0+1
	sta .t0+3
	dec <t0
	bne .mb3
	; 3 x 22 B = 66 B; advance remaining +62 B to next 128-B row
	lda .t0+1
	clc
	adc #62
	sta .t0+1
	sta .t0+3
	bcc .nc_mb
	inc .t0+2
	inc .t0+4
.nc_mb:	dex
	bne .cp_mb
.after_tii:

	; Set constant fast-path MPRs: MPR3=BK_UTIL, MPR4=BK_EDATA2, MPR6=BK_M0HI
	lda #BK_UTIL
	tam #3
	lda #BK_EDATA2
	tam #4
	lda dn
	beq .dn0_prep
	jsr mc_set_dn
	lda dn
	dec a
	clc
	adc #$90
	sta .r_nca+2
	clc
	adc #7
	sta .r_npid+2
	sta rnp_wnp+2

.dn0_prep:
	lda #$D8
	jsr .set_band_ptr
	stz <row_idx
	clx
.sh_rlp:
	ldy <row_idx
	cpy #6
	bne .ck12
	clx
	lda #$DA
	jsr .set_band_ptr
	bra .sh_ck
.ck12:	cpy #12
	bne .sh_ck
	clx
	lda #$DC
	jsr .set_band_ptr
.sh_ck:	lda $DF00,y
	bne .sh_has
	jmp .sh_rnx
.set_band_ptr:
	sta .rc_w+2
	sta .rc_m+2
	sta .rc_e+2
	sta .rc_rm+2
	sta .rc_fb+2
	sta .rc0+2
	inc a
	sta .rpid+2
	sta .rpid0+2
	rts

.sh_has:clc
	txa
	adc $DF00,y
	sta <prev_rR
	tya
	lsr a
	sta <t0
	clc
	adc #$D0
	sta .wlo+2
	sta .whi+2
	sta .wlo0+2
	sta .whi0+2
	sta .wlo_e+2
	sta .whi_e+2
	sta .wlo_m+2
	sta .whi_m+2
	sta .wlo_g+2
	sta .whi_g+2
	lda m1_did_tii
	bne .sk_rmp
	lda mvar_cur
	lsr a
	lsr a
	ora #$80
	clc
	adc <t0
	sta .rm_lo+2
	sta .rm_hi+2
.sk_rmp:tya
	ora #$C0
	sta .sh_rm+2

	lda dn
	bne .sh_cell_go

	; --- Fast dn == 0 loop (X untouched, no stack ops) ---
.dn0_lp:
.rc0:	ldy $D800,x             ; bat_y
	sty <prev_rL
.rpid0:	ldy $D900,x             ; pid
	lda $9E00,y             ; PID_NL[pid]
	bmi .dn0_nx
	clc
	adc nbase_lo
	ldy <prev_rL
.wlo0:	sta $D000,y
	lda nbase_hi
	adc #0
.whi0:	sta $D001,y
.dn0_nx:inx
	cpx <prev_rR
	bne .dn0_lp
	jmp .sh_rnx

.sh_cell_go:
.cell_lp:
.rpid:	ldy $D900,x             ; Y = pid
.r_npid:lda $9700,y             ; PID_NPID[dn-1][pid]
	cmp #$FE
	bcc .np_ok
	jmp .np_spec            ; $FF = pure mid, $FE = fallback alloc
.np_ok:	sta <z_npid
.r_nca:	lda $9000,y             ; PID_NCA[dn-1][pid]
	beq .do_pn
	jmp .chk_mid
.do_pn:	ldy <z_npid
	lda $7500,y             ; np_stamp[npid]
	cmp cur_stamp
	beq .np_hit
	stx <t_nextL
	ldx slots_cur
	cpx #POOLCAP
	bcc .dp_ok
	jmp .fb_p_rx
.dp_ok:	inc slots_cur
	lda cur_stamp
	sta $7500,y
	txa
	clc
	adc #<POOLBASE
	sta $7600,y             ; stores slot + <POOLBASE directly!
	lda $7480,y             ; NP_ALO_M3[npid]
	sta SL_ALO_M3,x
	lda $7580,y             ; NP_AHI_M3[npid]
	ora np_hi_cur
	sta SL_AHI_M3,x
	lda np_bk_cur
	sta SL_BANK_M3,x
	lda np_dn_bit
	and $7400,y             ; np_built[npid]
	bne .np_blt
	lda #2
	inc pw_mode
	bra .np_ms
.np_blt:cla
.np_ms:	sta SL_MISS_M3,x
	tya
	sta SL_K0_M3,x
	lda $7600,y
	ldx <t_nextL
	bra .np_wr
.np_hit:lda $7600,y
.np_wr:
.rc_w:	ldy $D800,x
.wlo:	sta $D000,y
	lda #>POOLBASE
.whi:	sta $D001,y
.cell_nx:
	inx
	cpx <prev_rR
	beq .sh_rnx
	jmp .cell_lp
.sh_rnx:jsr row_bat_adv
	cmp #16
	beq .j_svc
	jmp .sh_rlp
.j_svc:	jmp .sv_cache

.np_spec:
	cmp #$FF
	bne .np_fe
	lda m1_did_tii
	bne .cell_nx
	lda #BK_SCRATCH1
	tam #4
.rc_rm:	ldy $D800,x
.rm_lo:	lda $8000,y
.wlo_m:	sta $D000,y
.rm_hi:	lda $8001,y
.whi_m:	sta $D001,y
	lda #BK_EDATA2
	tam #4
	bra .cell_nx
.np_fe:	sty <z_pid
	stx <t_nextL
	jsr resolve_npid_fallback
	ldx <t_nextL
	cmp #$FF
	beq .fb_p
	ldy <z_pid
	jmp .np_ok

.fb_p_rx:
	ldx <t_nextL
.fb_p:	ldy <z_pid
	lda $9E00,y
	bmi .cell_nx
	clc
	adc nbase_lo
.rc_fb:	ldy $D800,x
.wlo_g:	sta $D000,y
	lda nbase_hi
	adc #0
.whi_g:	sta $D001,y
	bra .cell_nx

.j_dopn:jmp .do_pn
.chk_mid:
	sta <z_nca
	sty <z_pid
.rc_m:	ldy $D800,x             ; bat_y
	lda $DE00,y
	ora mvar_cur
	tay
.sh_rm:	lda $C000,y
	beq .j_dopn
	tay
	lda $7F00,y             ; mid_inv[c_mt] (X untouched!)
	and <z_nca
	beq .j_dopn
	sty <c_mt
	stx <t_nextL
.rc_e:	lda $D800,x
	sta <prev_rL

	; Edge cell! Swap MPR4 = BK_ETAGS, call slot61_edge_get
	lda #BK_ETAGS
	tam #4
	jsr slot61_edge_get
	pha
	lda #BK_EDATA2
	tam #4
	pla
	bcs .fb_p_rx
	sta <t1
	lda c_built
	bne .emit_e
	ldx pbat_n
	cpx #48
	bcs .emit_e
	lda #BK_ETAGS
	tam #4
	lda <prev_rL
	and #$7E
	lsr a
	clc
	adc <bat_lo
	sta PBAT_LO_M4,x
	lda <bat_hi
	adc #0
	sta PBAT_HI_M4,x
	lda <t1
	sta PBAT_SLOT_M4,x
	inc pbat_n
	lda #BK_EDATA2
	tam #4
.emit_e:lda <t1
	clc
	adc #<POOLBASE
	ldy <prev_rL
.wlo_e:	sta $D000,y
	lda #>POOLBASE
	ora c_pal
.whi_e:	sta $D001,y
	ldx <t_nextL
	jmp .cell_nx

.sv_cache:
	lda #1
	sta m1_bat_ok
	tii n0_cur, m1_bat_n0, 3
	lda dn
	sta m1_bat_dn
	lda slots_cur
	sta m1_bat_slots

.do_blast:
	lda cur_mcol
	tam #3
	lda OP_MAWRLO
	sta <bat_lo
	lda OP_MAWRHI
	sta <bat_hi
	lda m1_blast_pg
	beq .sk_bl
	ldx #16
	jsr blast_rows
	lda ac_dn0_ovl
	beq .sk_bl
	stz ac_dn0_ovl
	lda #$71
	jsr call_cold2
.sk_bl:
	pla
	tam #6
	pla
	tam #4
set_upl:
	lda slots_cur
	beq .no_up
	lda #1
	sta upl
.no_up:	rts

wait_split2:
	lda FRAMES
	cmp lastrf
	bne .wx
	lda SPLITN
	cmp #2
	bcs .nw_l
	lda cur_ac
	beq .w
	lda #$41
	jsr call_cold
	bcs .nw_l
.w:	lda SPLITN
	cmp #2
	bcs latch_split2
	lda FRAMES
	cmp lastrf
	beq .w
.wx:	rts
.nw_l:	lda s2_latched
	cmp #2
	bcs .wx
set_s2_lat:
	lda #2
	sta s2_latched
	lda #28
	sta row_vlim
	lda #33
	sta row_vlim_hi
	rts

latch_split2:
	jsr set_s2_lat
	jsr read_timer_7f
	sta row_timer
	sec
	sbc #31
	bcs .svb
	adc timer_per
.svb:	sta s2_vb_tc
	stz s2_vb_frac
	lda FRAMES
	sta s2_last_fr
	lda row_timer
.do_pe:	clc
	adc #62
	cmp timer_per
	bcc .lok
	sbc timer_per
.lok:	sta prev_early_rt
	ldx #1
	stx s2_vb_ok
	stx early_valid
.lx:	rts

adv_s2_vb:
	lda s2_vb_ok
	beq .av_x
	lda FRAMES
	sec
	sbc s2_last_fr
	beq .av_x
	cmp #4
	bcc .av_ok
	stz s2_vb_ok
	stz early_valid
	rts
.av_ok:	tax
	lda FRAMES
	sta s2_last_fr
.av_lp:	lda s2_vb_frac
	clc
	adc #220
	sta s2_vb_frac
	bcc .av_nx
	ldy #1
.av_d2:	lda prev_early_rt,y
	bne .av_d1
	lda #116
.av_d1:	dec a
	sta prev_early_rt,y
	dey
	bpl .av_d2
.av_nx:	dex
	bne .av_lp
.av_x:	rts

m0_wait_top_idle:
	stz <t2
m0w_go:	tst #$08, LOCKB
	bne .ok
	lda s2_vb_ok
	beq .not_ok
.w_sp0:	lda FRAMES
	cmp lastrf
	bne .chk_s
	lda SPLITN
	beq .w_sp0
.chk_s:	jsr read_timer_7f
	ldx SPLITN
	sec
	sbc s2_vb_tc
	bcs .dl_ok
	adc timer_per
.dl_ok:	dex
	bne .sp_ne1
	cmp #51
	bcs .chk_s
	bra .chk_t2
.sp_ne1:dex
	bne .not_ok
	cmp #40
	bcs .not_ok
.chk_t2:cmp <t2
	bcs .ok
.not_ok:lda <t2
	beq .ok
.w_s0:	lda FRAMES
	sta <t1
.ws0_lp:lda SPLITN
	beq .wr1
	jsr .chk_f2
	bcc .ws0_lp
	rts
.wr1:	lda SPLITN
	bne .got1
	jsr .chk_f2
	bcc .wr1
	rts
.got1:	lda s2_vb_ok
	bne .chk_s
.wr2:	lda SPLITN
	cmp #2
	bcs .ok
	jsr .chk_f2
	bcc .wr2
.ok:	rts
.chk_f2:lda FRAMES
	sec
	sbc <t1
	cmp #2
	rts

read_timer_7f:
	lda TIMER
	and #$7F
	cmp #116
	bcc .rt
	cla
.rt:	rts

row_elapsed:
	jsr read_timer_7f
	sta <t0
	lda row_timer
	sec
	sbc <t0
	bcs .ok
	adc timer_per
	bpl .ok
	cla
.ok:	rts

; ---------------------------------------------------------------- satbody ($80:4C85)
; Commit pend_bxr -> BXRV atomically right before returning to satstub (arms SATF).
satbody:
	jsr satbody_in
	sei
	lda pend_bxr
	sta BXRV
	rts
satbody_in:
	jsr sprest
	lda upl
	beq .no_u
	jmp satbody_u
.no_u:	lda zpend
	beq .pw
	jmp zchunk
.pw:	lda eng
	beq .x
	lda held
	bne .x
	cli
	jsr zp_enter
	lda cur_mode
	bne .pw1
	jmp sat_m0_idle
.pw1:	jmp sat_m1_idle
.x:	rts

sat_m0_idle:
	; Mode 0 ph59 == 0: either continue prewarming or pre-build & pre-upload next ph=7/1 tiles
	lda pw_done
	bmi .pre_next
	tst #$08, LOCKB
	bne .pw_dark
	lda FRAMES
	cmp lastrf
	bne .done
	jsr row_elapsed
	cmp row_vlim
	bcs .done
	lda #6
	bra .run_pw
.pw_dark:
	lda #16
.run_pw:sta pw_bud
	lda #$62
	jsr call_cold2
.done:	jmp sat_zp_x

.pre_next:
	; Skip next-phase pool pre-upload while stationary at ph=0 (ph=0 uses 0 pool tiles)
	tst #$A0, $2228
	bne .pre_go
	bra .done
.pre_go:
	; Predict next non-zero phase: left -> (n0-1, m0-1, ph=1), right -> (n0, m0-1, ph=7)
	lda m0_59
	sec
	sbc #1
	and #$1F
	sta pred_m0_v
	lda n0_cur
	ldx last_dx_neg
	beq .pr_r
	dec a
	ldx #1
	bra .pr_s
.pr_r:	ldx #7
.pr_s:	sta pred_n0_v
	stx pred_ph_v
	txa
	jsr calc59_banks

	; Ensure M0_BAT_TOP + SL_* is cached for (pred_n0_v, pred_m0_v, pred_mv)
	jsr ac_next_mvar
	sta <t2
	lda pred_n0_v
	sta <t0
	lda pred_m0_v
	sta <t1
	jsr m0_chk_ab
	bmi .need_pre_bat
	bne .jb_b
	jmp .bat_a
.jb_b:	jmp .bat_b
.need_pre_bat:
	lda n0_cur
	pha
	lda m0_59
	pha
	lda mvar_cur
	pha
	lda pred_n0_v
	sta n0_cur
	lda pred_m0_v
	sta m0_59
	jsr ac_next_mvar
	sta mvar_cur
	stz m0_skip_tw
	stz m0_part
	lda #$FF
	sta m0_stop_row
	; Reuse partial stage or pre-copied .tw if matching pred_n0_v
	jsr m0_try_resume_part
	bcc .p0_cktw
	lda m0_p_dst
	bra .p0_bld
.p0_cktw:
	lda m0_tw_b_n0
	cmp pred_n0_v
	bne .p0_fresh
	lda #1
	sta m0_skip_tw
	lda m0_tw_dst
	bra .p0_bld
.p0_fresh:
	lda #$60
	ldx m0_sl_src
	beq .p0_bld
	cla
.p0_bld:sta m0_nz_dst
	jsr build_m0_nz
	stz m0_skip_tw
	pla
	sta mvar_cur
	pla
	sta m0_59
	pla
	sta n0_cur
	ldx m0_nz_dst
	stz m0_nz_dst
	lda m0_b_row
	bmi .b_ok_fin
	jmp .pre_all_done
.b_ok_fin:
	txa
	bne .bat_b
.bat_a:	jsr m0_sel_a
	bra .bat_rdy
.bat_b:	jsr m0_sel_b
.bat_rdy:
	; Check if pre_valid already matches this exact target
	jsr ac_next_mvar
	sta <t2
	lda pre_valid
	beq .new_pre
	lda pred_n0_v
	cmp pre_n0
	bne .new_pre
	lda pred_m0_v
	cmp pre_m0
	bne .new_pre
	lda <t2
	cmp pre_mvar
	bne .new_pre
	lda pred_ph_v
	cmp pre_ph
	beq .cont_pre
.new_pre:
	stz pre_s0_dn
	lda slots1_ptr
	sta pre_s1_dn
	lda pred_n0_v
	sta pre_n0
	lda pred_m0_v
	sta pre_m0
	jsr ac_next_mvar
	sta pre_mvar
	lda pred_ph_v
	sta pre_ph
	stz pre_valid
.cont_pre:
	; Check if already uploaded all slots
	lda pre_s0_dn
	cmp slots0
	bcc .go_pre_up
	lda pre_s1_dn
	cmp #POOLCAP
	bcs .pre_all_done
.go_pre_up:
	lda prev_used_pool
	beq .up_pre
	lda FRAMES
	cmp lastrf
	bne .pre_all_done
	jsr row_elapsed
	clc
	adc #4
	cmp row_vlim_hi
	bcs .pre_all_done
	jsr m0_wait_top_idle
.up_pre:
	lda pred_ph_v
	jsr calc59_banks
	lda #$1A
	jsr call_cold2
.pre_all_done:
	stz prev_used_pool
sat_zp_x:
	jsr zp_leave
	sei
	rts

set_pool_mawr_y:
	phy
	tya
	clc
	adc #<POOLBASE
	sta <t0
	lda #>POOLBASE
	adc #0
	sta <t1
	jsr tile_vram_addr
	jsr vdc_mawr
	ply
	rts

sat_m1_idle:
	jsr ac_update_dir
	lda cur_ac
	beq .s_scd
	lda #$44
	jsr call_cold
	stz prev_used_pool
	jmp sat_zp_x
.s_scd:	stz prev_used_pool
	lda #$4A
	jsr call_cold
	jmp sat_zp_x

satbody_u:
	stz upl
	cli
	jsr zp_enter

	lda cur_mode
	bne .m1_u
	jmp satbody_u_m0
.m1_u:
	; --- Mode 1 upload path (shared SCD + AC) ---
	lda pw_mode
	beq .bd_sk
	tma #3
	pha
	lda #BK_UTIL
	tam #3
	cly
.blp:	cpy slots_cur
	bcs .bdone
	lda SL_MISS_M3,y
	and #3
	beq .bnxt
	sty cur_slot_y
	lda #$0C
	jsr call_cold           ; cold_build_slot (handles both near_shift == 2 and edge_tile == 1/3)
	ldy cur_slot_y
.bnxt:	iny
	bra .blp
.bdone:	pla
	tam #3
	stz pw_mode
.bd_sk:

	jsr maybe_pal_sync
	lda vram_valid
	beq .need_up1
	lda pbat_n
	bne .need_up1
	jsr chk_vkeys
	bne .need_up1
	lda slots_cur
	beq .sk_m1p
	lda #1
.sk_m1p:sta prev_used_pool
	jsr ac_update_dir
	jmp .m1_post_up

.need_up1:
	lda cur_ac
	beq .ws1_go
	lda pbat_n
	bne .ws1_go
	lda slots_cur
	beq .j_done_m1
	lda #$50
	jsr call_cold           ; ac_chk_up_needed: C=1 if dn=0 already pre-uploaded all PN+ED slots
	bcc .ws1_go
.j_done_m1:
	jmp .done_m1_up
.ws1_go:
	lda prev_used_pool
	beq .no_ws1
	tst #$08, LOCKB
	bne .no_ws1
	jsr wait_split2
.no_ws1:
	; Patch any Pal-3 upgraded BAT words in hidden BAT
	ldx pbat_n
	beq .up_t1
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	lda #BK_ETAGS
	tam #4
	dex
.plp:	ldy PBAT_SLOT_M4,x
	lda SL_MISS_M3,y
	asl a
	lda #$94
	adc #0
	sta .prp+2
	lda SL_K0_M3,y
	sta .prp+1
.prp:	lda $9400
	cmp #$30
	bne .pnxt
	phy
	lda PBAT_LO_M4,x
	ldy PBAT_HI_M4,x
	jsr vdc_mawr
	pla
	clc
	adc #<POOLBASE
	sta VDC_DATA_L
	lda #(>POOLBASE) | $30
	sta VDC_DATA_H
	stz m1_bat_ok
.pnxt:	dex
	bpl .plp
	pla
	tam #4
	pla
	tam #3

.up_t1:	lda slots_cur
	beq .done_m1_up
	lda cur_ac
	beq .up_scd
	lda #$4D
	jsr call_cold
	bra .done_m1_up
.up_scd:
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	stz cur_b4
	lda #<($772 * 16)
	ldy #>($772 * 16)
	jsr vdc_mawr
	cly
.ulp:	lda SL_BANK_M3,y
	cmp cur_b4
	beq .bk_ok
	sta cur_b4
	tam #4
.bk_ok:	lda SL_ALO_M3,y
	sta .utia+1
	lda SL_AHI_M3,y
	sta .utia+2
.utia:	tia $8000, VDC_DATA_L, 32
	iny
	cpy slots_cur
	bne .ulp
	pla
	tam #4
	pla
	tam #3
.done_m1_up:
	jsr ac_update_dir
	jsr save_vkeys
	lda slots_cur
	beq .sp1_z
	lda #1
.sp1_z:	sta prev_used_pool
.m1_post_up:
	lda cur_ac
	beq .scd_m1pw
	lda #$44
	jsr call_cold
	bra .m1_x
.scd_m1pw:
	; Run prewarm when dark, or on bright frames while row_elapsed < row_vlim
	tst #$08, LOCKB
	bne .m1_pw
	lda FRAMES
	cmp lastrf
	bne .m1_x
	jsr row_elapsed
	cmp row_vlim
	bcs .m1_x
.m1_pw:	lda #$4A
	jsr call_cold
.m1_x:	jmp sat_zp_x

	; --- Mode 0 upload path ---
satbody_u_m0:
	lda pw_done
	bmi .m0_chk_vram
	; Prewarm only during dark spans on non-zero phase frames
	tst #$08, LOCKB
	beq .m0_bchk
	lda #12
	sta pw_bud
	lda #$62
	jsr call_cold2
.m0_bchk:
	jsr ensure_m0_slots_built

.m0_chk_vram:
	lda vram_valid
	beq .need_up0
	jsr chk_vkeys
	bne .need_up0
	stz pre_valid
	jmp .no_pscan_chk

.need_up0:
	tma #3
	pha
	tma #4
	pha
	lda m0_blast_bk
	tam #3
	cly
	ldx slots1_ptr
	lda pre_valid
	beq .full_m0
	lda n0_cur
	cmp pre_n0
	bne .full_m0
	lda m0_59
	cmp pre_m0
	bne .full_m0
	lda mvar_cur
	cmp pre_mvar
	bne .full_m0
	lda ph59
	cmp pre_ph
	bne .full_m0
	ldx pre_s1_dn
	ldy pre_s0_dn
	lda pre_valid
	bra .wait_m0
.full_m0:
	lda slots_cur
	lsr a
	lsr a
	sec
	sbc #2
	bcs .fm0_ok
	cla
.fm0_ok:inc a
.wait_m0:
	phx
	phy
	stz pre_valid
	sta <t2
	jsr m0w_go
	ply
	cpy slots0
	bcs .skip_s0
	ldx slots0
	lda #$80
	sta <t2
	lda m0_bk_lo
	jsr um0_span
.skip_s0:
	ply                     ; Y = s1 start (slots1_ptr or pre_s1_dn)
	cpy #POOLCAP
	bcs .up0_done
	ldx #POOLCAP
	lda m0_ahi_off
	sta <t2
	lda m0_bk_hi
	jsr um0_span
.up0_done:
	pla
	tam #4
	pla
	tam #3

.no_pscan_chk:
	lda FRAMES
	cmp lastrf
	bne .no_pscan
	jsr row_elapsed
	clc
	adc #8
	cmp row_vlim
	bcs .no_pscan
	cla
	jsr call_cold2
.no_pscan:

	jsr save_vkeys
	sta prev_used_pool
	jmp sat_zp_x

um0_span:
	stx <t3
	sty <t4
	ldx cur_ac
	bne .um0_ac_init
	tam #4
	bra .um0_mawr
.um0_ac_init:
	lda #$40
	tam #4
	jsr ac_set_p0_ctrl
	lda ph59
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .um0_t5+1
.um0_mawr:
	ldy <t4
	jsr set_pool_mawr_y
	lda cur_ac
	bne .um0_ac_s
.um0_lp:
	lda SL_ALO_M3,y
	sta .um0_a+1
	lda SL_AHI_M3,y
	ora <t2
	sta .um0_a+2
.um0_a:	tia $8000, VDC_DATA_L, 32
	iny
	cpy <t3
	bne .um0_lp
	rts
.um0_ac_s:
	lda SL_MISS_M3,y
	asl a
	lda #$08
	adc #0
	tax
.um0_ac:
.um0_t5:lda #0
	sta $1A02
	lda SL_K0_M3,y
	sta $1A03
	stx $1A04
	tia $8000, VDC_DATA_L, 32
	iny
	cpy <t3
	bne .um0_ac
	rts

chk_vkeys:
	jsr prep_vkeys
	ldx #3
.ck_vl:	lda <t0,x
	cmp vram_key0,x
	bne .ck_vx
	dex
	bpl .ck_vl
	inx
.ck_vx:	rts

save_vkeys:
	jsr prep_vkeys
	tii $20C8, vram_key0, 4
	lda #1
	sta vram_valid
	rts

prep_vkeys:
	lda n0_cur
	sta <t0
	lda mvar_cur
	sta <t2
	lda m0_59
	ldx ph59
	ldy cur_mode
	beq .vk0
	lda dn
	ldx moff_cur
.vk0:	sta <t1
	stx <t3
	rts

ac_update_dir:
	lda CAMX
	cmp last_cam_lo
	bne .chg
	lda CAMX+1
	cmp last_cam_hi
	bne .chg
	lda $2228
	and #$A0
	beq .x
	and #$80
	sta last_dx_neg
	rts
.chg:	sec
	lda CAMX
	sbc last_cam_lo
	lda CAMX+1
	sbc last_cam_hi
	and #$80
	sta last_dx_neg
.sv:	tii CAMX, last_cam_lo, 2
.x:	rts

ac_set_p0_ctrl:
	tii .p0_cfg, $1A05, 5
	rts
.p0_cfg:.db 0, 0, 1, 0, $11

ac_p0_set_24:
	pha
	jsr ac_set_p0_ctrl
	stx $1A02
	sty $1A03
	pla
	sta $1A04
	rts

pop643_rts:
	pla
	tam #6
pop43_rts:
	pla
	tam #4
	pla
	tam #3
	rts

calc_m0_addr:
	lda ph59
	jsr calc59_banks
	ldx <t4
	jsr mul32_x
	sta <t7
	lda m0_bk_lo
	ldy #$80
	ldx <t5
	beq .lo
	lda m0_bk_hi
	ldy m0_ahi_off
.lo:	sta <t6
	tya
	clc
	adc <t8
	sta <t8
	rts

m0_copy_top_dst:
	sta m0_tw_dst
	bne .ct_b
	stz m0_nz_ok
	bra .ct_go
.ct_b:	stz m0_b_ok
.ct_go:	lda #$FF
	sta m0_b_row
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	lda <t7
	pha
	lda <t4
	pha
	lda #BK_UTIL
	tam #3
	lda #BK_EDATA2
	tam #4
	lda m0_tw_dst
	beq .ct_a
	lda #BK_M0_CB
	tam #6
	lda #$D0
	bra .ct_run
.ct_a:	lda #$70
.ct_run:jsr m0_tw_run
	lda n0_cur
	sta m0_tw_b_n0
	pla
	sta <t4
	pla
	sta <t7
	jmp pop643_rts

bank0_end:

	.bank 1
	.org $C000
	jmp cold_setup59
	jmp cold_setup61
	jmp cold_ac_idle_rts
	jmp cold_pw61_step
	jmp cold_build_slot
	.db "ILB79C01"
	jmp cold_ac_idle_rts
	jmp ensure_mid61
	jmp cold_ensure_m0_slots
	jmp cold_edge_alloc
	jmp cold_idlework_vb
	jmp cold_ac_idle_rts
	jmp cold_ac_idle_rts
	jmp cold_ac_idle_rts
	jmp cold_ac_idle_rts
	jmp ensure_mid61
	jmp cold_ac_idle_rts
	jmp cold_ac_idle_rts
	jmp cold_ac_idle_rts
	jmp cold_ac_ownrows
	jmp cold_ac_pre_split2
	jmp cold_ac_m1_idle
	jmp cold_ac_idle_rts
	jmp cold_m1_run_prewarm
	jmp cold_ac_upload_vram
	jmp ac_chk_up_needed
	jmp ac_pb_fid_all
	jmp ensure_near_t6
	jmp set_sp_lr
	jmp cold_ac_idle_rts
	jmp ac_build_edge_triple

; Moved sh_init to Bank 2 ($7D) entry $2C.

cold_setup59:
	lda #$2C
	jsr call_cold2
	tma #3
	pha
	tma #4
	pha
	lda cur_ac
	beq .m0_build
	lda #$03
	jsr call_cold2
	bcc .m0_build
	jmp pop43_rts
.m0_build:
	lda #$41
	jsr call_cold2          ; b2_init_m0_pools

	lda mvar_cur
	pha
	stz mvar_cur
.mv_s:	jsr pw59_scan
	lda mvar_cur
	clc
	adc #$20
	sta mvar_cur
	bpl .mv_s
	pla
	sta mvar_cur
	pla
	tam #4
	pla
	tam #3
	lda #$0F
	sta pw_mvar_m
	lda #$35
	jsr call_cold2          ; m0_build_edatas
	lda #$38
	jsr call_cold2          ; m0_build_ph0_mid
	lda cur_ac
	bne .m0_ac_bake
	; Prewarm initial batch right at setup (SCD) so pw_done=$80 finishes before lit frame 0
	lda #$FF
	sta pw_bud
	lda #$62
	jmp call_cold2
.m0_ac_bake:
	lda #$06
	jmp call_cold2

ensure_mid59:
	beq .ex59
	phx
	tax
	tma #3
	pha
	tma #4
	pha
	lda #BK_NPAL
	tam #3
	lda $7200,x
	bne .done
	inc $7200,x
	lda #BK_NEAR
	tam #4
	jsr rv_load_mbase
.done:	pla
	tam #4
	pla
	tam #3
	plx
.ex59:	rts

slot59_find_alloc:
	lda <t2
	asl a
	eor <t3
	tax
	lda $8000,x
	sta <t4
	lda $8100,x
	bmi s59_new
	sta <t5
s59_lp:	jsr s59_setp
	ldy <t4
	lda [t0],y
	inc <t1
	cmp <t2
	bne s59_nxt
	lda [t0],y
	cmp <t3
	beq s59_hit
s59_nxt:inc <t1
	inc <t1
	lda [t0],y
	bmi s59_new
	sta <t5
	dec <t1
	lda [t0],y
	sta <t4
	lda <t5
	bra s59_lp
s59_hit:clc
	rts
s59_setp:
	asl a
	asl a
	asl a
	clc
	adc #$82
	stz <t0
	sta <t1
	rts
s59_new:
	lda m0_cnt_lo
	cmp #$80
	lda m0_cnt_hi
	sbc #1
	bcc s59_al
s59_full:
	sec
	rts
s59_al:	tii m0_cnt_lo, $2000 + t4, 2
	inc m0_cnt_lo
	bne s59_ni
	inc m0_cnt_hi
s59_ni:	lda <t5
	jsr s59_setp
	ldy <t4
	lda <t2
	jsr .sw
	lda <t3
	jsr .sw
	lda $8000,x
	jsr .sw
	lda $8100,x
	jsr .sw
	cla
	jsr .sw
	inc <t1
	sta [t0],y
	lda <t4
	sta $8000,x
	lda <t5
	sta $8100,x
	clc
	rts
.sw:	sta [t0],y
	inc <t1
	rts

pw59_scan:
	lda #BK_M0HI
	tam #3
	lda #BK_NPAL
	tam #4
	stz <row_idx
.sr_lp:	lda <row_idx
	ora #$60
	sta .sml+2
	sta .smr+2
	lda <row_idx
	lsr a
	tax
	cla
	ror a
	ora mvar_cur
	sta m0_rbase
	txa
	clc
	adc #$96
	sta .wpl+2
	adc #4
	sta .wph+2
	clx
.sc_lp:	stx <t6
	txa
	ora mvar_cur
	tay
.sml:	lda $6000,y
	sta <t2
	inx
	txa
	and #$1F
	ora mvar_cur
	tay
.smr:	lda $6000,y
	sta <t3
	ora <t2
	sec
	beq .sz
	lda <t2
	jsr ensure_mid59
	lda <t3
	jsr ensure_mid59
	phx
	jsr slot59_find_alloc
	plx
	bcs .snx
	clc
.sz:	lda <t6
	ora m0_rbase
	tay
	lda #$FF
	bcs .wph
	lda <t4
.wpl:	sta $9600,y
	lda <t5
.wph:	sta $9A00,y
.snx:	cpx #32
	bne .sc_lp
	inc <row_idx
	lda <row_idx
	cmp #8
	bne .sr_lp
	rts

; Moved m0_build_edatas to Bank 2 ($7D) entry $35.

; Moved m0_build_ph0_mid to Bank 2 ($7D) entry $38.

; Moved calc_m0_addr to Bank 0 ($7E) before bank0_end.

; ---------------------------------------------------------------- Cold Mode 1 Setup & Prewarm ($79)
cold_setup61:
	lda #$2C
	jsr call_cold2
	lda cur_ac
	beq .s61_cold
	lda #$09
	jsr call_cold2
	bcc .s61_cold
	jmp cold_build_anim_list
.s61_cold:
	stz pal1_blk1
	lda PALRAM + 34
	ora PALRAM + 35
	bne .sb1
	inc pal1_blk1
.sb1:	stz np_cnt
	stz pair_cnt
	jsr clr_pw_state
	lda n0_cur
	sta pw_n0_ctr
	ldx #7
.zph:	stz pal2_has,x
	dex
	bpl .zph
	inc pal2_has
	inc pal3_has

	lda #$3E
	jsr call_cold2          ; b2_init_m1_pools (+ b2_reset_edge_cache)
	tma #3
	pha
	tma #4
	pha
	lda #$2F
	jsr call_cold2          ; m1_build_cell_pid (+ preload near cmasks)
	lda #$29
	jsr call_cold2          ; m1_build_pid_tables
	lda #$32
	jsr call_cold2          ; b2_build_midbat_moff
	lda #BK_UTIL
	tam #3
	lda #BK_M0HI
	tam #4
	lda #$80
	sta .rd+2
.pg_lp:	cly
.rd:	lda $8000,y
	beq .nxt
	tax
	lda $6100,x
	bit #1
	bne .nxt
	phy
	txa
	jsr ensure_mid61
	ply
.nxt:	iny
	bpl .rd
	inc .rd+2
	lda .rd+2
	cmp #$90
	bne .pg_lp
	pla
	tam #4
	pla
	tam #3
	lda cur_ac
	beq .scd_pw
	jsr cold_build_anim_list
	lda #$0C
	jmp call_cold2
.scd_pw:
	; Initial dark prewarm burst right at setup
	lda #160
	sta pw_bud
	jmp cold_pw61_step

cold_build_anim_list:
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	lda #BK_M0HI
	tam #4
	clx
	stz <t0
.ar_lp:	stz <t4
	lda <t0
	ora #$80
	sta .rd_y+2
	stz <t1
.ac_lp:	lda <t1
	clc
	adc m1_cached_moff
	and #$1F
	sta <t2
	tay
	jsr .rd_y
	sta <t3
.ck_m:	tya
	clc
	adc #$20
	tay
	bmi .ac_nx
	jsr .rd_y
	cmp <t3
	beq .ck_m
	cpx #128
	bcc .ba_ok
	ldx #$FF
	stx AC_ANIM_RM_LO
	stx AC_ANIM_RM_HI
	bra .ba_dn
.ba_ok:	smb0 <t4
	lda <t0
	lsr a
	ora #$98
	sta $7280,x
	lda <t1
	bcc .ba_ev
	ora #$40
.ba_ev:	asl a
	sta $7200,x
	lda #$73
	sta .wlo+2
	sta .whi+2
	ldy <t2
.sv4:	jsr .rd_y
	clc
	adc mbase_lo
.wlo:	sta $7300,x
	lda m0_whi
	adc #0
.whi:	sta $7380,x
	inc .wlo+2
	inc .whi+2
	tya
	clc
	adc #$20
	tay
	bpl .sv4
	inx
.ac_nx:	inc <t1
	lda <t1
	cmp #33
	bcc .ac_lp
	lsr <t4
	ror AC_ANIM_RM_HI
	ror AC_ANIM_RM_LO
	inc <t0
	lda <t0
	cmp #16
	bcs .ba_dn
	jmp .ar_lp
.ba_dn:	stx $6C88
	jmp pop43_rts
.rd_y:	lda $8000,y
	rts

; Moved reset_edge_cache to Bank 2 ($7D) entry $3B.


ensure_near_fast:
	sta <t6
ensure_near_t6:
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	ldx <t6
	lda $7700,x
	bit #1
	bne .done
	ora #1
	sta $7700,x
	lda #BK_NEAR
	tam #4
	txa
	clc
	adc nbase_lo
	sta <t0
	lda nbase_hi
	adc #0
	sta <t1
	jsr rv_tile_80
	jsr rv_d0_t01
	lda <t6
	jsr mul8_x70
	sta .wm+1
	txa
	clc
	adc #$20
	sta .wm+2
	stz <t2
	lda #$FF
	sta <t3
	clx
.ml:	txa
	asl a
	tay
	lda [t0],y
	iny
	ora [t0],y
	pha
	tya
	ora #16
	tay
	pla
	ora [t0],y
	dey
	ora [t0],y
.wm:	sta $9000,x
	pha
	ora <t2
	sta <t2
	pla
	and <t3
	sta <t3
	inx
	cpx #8
	bne .ml
	lda #BK_ETAGS
	tam #4
	ldx <t6
	lda <t2
	sta $9E00,x
	lda <t3
	sta $9E80,x
.done:	jmp pop43_rts

tr_ld_row:
	sty <t4
	lda [t6],y
	sta <rm_p0
	iny
	lda [t6],y
	sta <rm_p1
	ora <rm_p0
	sta <t0
	tya
	ora #16
	tay
	lda [t6],y
	sta <rm_p3
	dey
	lda [t6],y
	sta <rm_p2
	ora <rm_p3
	ora <t0
	rts

calc_tile_cmask:
	stz <t2
	stz <t3
	ldy #14
cm_row:	jsr tr_ld_row
	beq cm_skrow
	ldx #4
cm_px:	cla
	asl <rm_p3
	rol a
	asl <rm_p2
	rol a
	asl <rm_p1
	rol a
	asl <rm_p0
	rol a
	beq cm_p2
	bit #$08
	bne cm_h1
	tay
	lda bit_tab,y
	ora <t2
	sta <t2
	bra cm_p2
cm_h1:	and #7
	tay
	lda bit_tab,y
	ora <t3
	sta <t3
cm_p2:	cla
	asl <rm_p3
	rol a
	asl <rm_p2
	rol a
	asl <rm_p1
	rol a
	asl <rm_p0
	rol a
	beq cm_np
	bit #$08
	bne cm_hi
	tay
	lda bit_tab,y
	ora <t2
	sta <t2
	dex
	bne cm_px
	bra cm_skrow
cm_hi:	and #7
	tay
	lda bit_tab,y
	ora <t3
	sta <t3
cm_np:	dex
	bne cm_px
cm_skrow:
	ldy <t4
	dey
	dey
	bpl cm_row
	rts

remap_tile:
	ldy #14
rm_r:	jsr tr_ld_row
	beq rm_z
	ldy #4
rm_px:	cla
	asl <rm_p3
	rol a
	asl <rm_p2
	rol a
	asl <rm_p1
	rol a
	asl <rm_p0
	rol a
	beq rm_z1
	tax
rm_lut:	lda $0000,x
	beq rm_z1
	lsr a
	rol <rm_o0
	lsr a
	rol <rm_o1
	lsr a
	rol <rm_o2
	lsr a
	rol <rm_o3
	bra rm_px2
rm_z1:	asl <rm_o0
	asl <rm_o1
	asl <rm_o2
	asl <rm_o3
rm_px2:	cla
	asl <rm_p3
	rol a
	asl <rm_p2
	rol a
	asl <rm_p1
	rol a
	asl <rm_p0
	rol a
	beq rm_px0
	tax
rm_lut2:lda $0000,x
	beq rm_px0
	lsr a
	rol <rm_o0
	lsr a
	rol <rm_o1
	lsr a
	rol <rm_o2
	lsr a
	rol <rm_o3
	dey
	bne rm_px
	bra rm_wy
rm_px0:	asl <rm_o0
	asl <rm_o1
	asl <rm_o2
	asl <rm_o3
	dey
	bne rm_px
rm_wy:	lda <t4
	ora #16
	tay
	bra rm_w
rm_z:	stz <rm_o0
	stz <rm_o1
	stz <rm_o2
	stz <rm_o3
rm_w:	lda <rm_o2
	sta [bat_lo],y
	iny
	lda <rm_o3
	sta [bat_lo],y
	ldy <t4
	lda <rm_o0
	sta [bat_lo],y
	iny
	lda <rm_o1
	sta [bat_lo],y
	dey
	dey
	dey
	bmi rm_x
	jmp rm_r
rm_x:	rts

ensure_near_cmask:
	bpl .cm_go
	rts
.cm_go:	pha
	jsr ensure_near_fast
	pla
	cly
	bra ensure_cmask
ensure_mid_cmask:
	pha
	jsr ensure_mid61
	pla
	ldy #1
ensure_cmask:
	tax
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	lda cm_fhi,y
	sta .cf0+2
	sta .cf1+2
.cf0:	lda $7700,x
	bit #2
	bne .done
	ora #2
.cf1:	sta $7700,x
	lda cm_bk,y
	tam #4
	phy
	phx
	jsr mul32_x
	sta <t6
	lda <t8
	ora #$80
	sta <t7
	jsr calc_tile_cmask
	plx
	ply
	cpy #0
	bne .cm_m
	lda <t2
	sta $7800,x
	lda <t3
	sta $7880,x
	bra .done
.cm_m:	lda <t2
	sta $7B00,x
	lda <t3
	sta $7C00,x
.done:	jmp pop43_rts
cm_fhi:  .db $77, $61
cm_bk:   .db BK_NEAR, BK_MORIG

ensure_mid61:
	sta <t6
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	ldx <t6
	lda $6100,x
	bit #1
	bne .done
	ora #1
	sta $6100,x
	lda #BK_MORIG
	tam #4
	jsr rv_mbase_t01

	lda pal1_blk1
	bne .calc_nb
	lda #$FF
	bra .sv_nb
.calc_nb:
	cla
	ldy #31
.nb_hi:	ora [t0],y
	dey
	cpy #15
	bne .nb_hi
.nb_od:	ora [t0],y
	dey
	dey
	bpl .nb_od
.sv_nb:	ldx <t6
	sta $7F00,x
.done:	jmp pop43_rts
rv_mbase_t01:
	jsr rv_load_mbase
rv_d0_t01:
	lda rv_d0+1
	sta <t0
	lda rv_d0+2
	sta <t1
	rts

alloc_edge_pal:
	cly
	jsr .chk_has
	beq .fit0
	lda pal3_n
	beq .slow
	ldy #4
	jsr .chk_has
	bne .slow
	lda #1
.fit0:	sta pal_fit_p
	rts
.chk_has:
	lda pal2_has,y
	eor #$FF
	and need_nm_l
	bne .chn
	lda pal2_has+1,y
	eor #$FF
	and need_nm_h
	bne .chn
	lda pal2_has+2,y
	eor #$FF
	and need_cm_l
	bne .chn
	lda pal2_has+3,y
	eor #$FF
	and need_cm_h
.chn:	rts

.slow:	lda pal2_n
	cmp #15
	bcs .s_p3
	stz pal_fit_p
	jsr try_fit_cur
	bcc .fit_ok
.s_p3:	lda #1
	sta pal_fit_p
	lda pal3_n
	cmp #15
	bcs .done
	jsr try_fit_cur
	bcc .fit_ok
	lda <t1
	cmp #15
	bcs .done
	lda #15
	ldx #1
	bra .c3
.fit_ok:
	lda pal_fit_p
	asl a
	asl a
	tay
	clx
.uh:	lda pal2_has,y
	ora need_nm_l,x
	sta pal2_has,y
	iny
	inx
	cpx #4
	bne .uh
.fit_dn:ldx pal_fit_p
	lda <t0
	cmp <t1
	beq .done
	cmp #16
	bcc .c3
	lda #15
.c3:	sta pal2_n,x
	jsr rebuild_remap
	jmp pal_sync
.done:	rts

set_pal_off_t4:
	ldx pal_fit_p
	jsr mul32_x
	sta <t4
	lda pal2_n,x
	sta <t0
	sta <t1
	rts

try_fit_cur:
	jsr set_pal_off_t4
	ldx #1
tfp_lp:	txa
	and #$0F
	beq tfp_nx
	txa
	lsr a
	lsr a
	lsr a
	tay
	lda need_nm_l,y
	pha
	txa
	and #7
	tay
	pla
	and bit_tab,y
	beq tfp_nx
	jsr read_pal_x
	beq tfp_nx
	jsr find_in_pal
	bcs tfp_nx
	inc <t0
	lda <t0
	cmp #16
	bcs tfp_ovf
	ora <t4
	tay
	lda <t2
	sta pal2_lo,y
	lda <t3
	sta pal2_hi,y
tfp_nx:	inx
	cpx #32
	bne tfp_lp
	clc
	rts
tfp_ovf:sec
	rts

read_pal_x:
	txa
	asl a
	tay
	lda PALRAM,y
	sta <t2
	lda PALRAM + 1,y
	sta <t3
	ora <t2
	rts

find_in_pal:
	lda <t0
	beq fip_no
	ora <t4
	tay
fip_lp:	lda pal2_lo,y
	cmp <t2
	bne fip_nx
	lda pal2_hi,y
	cmp <t3
	beq fip_yes
fip_nx:	dey
	tya
	and #$0F
	bne fip_lp
fip_no:	clc
	rts
fip_yes:sec
	rts

rebuild_remap:
	jsr set_pal_off_t4
	ldx #31
.l1:	txa
	and #$0F
	beq .rz
	jsr read_pal_x
	beq .rz_h
	jsr find_in_pal
	bcc .rz
	tya
	and #$0F
	bra .ws_h
.rz_h:	cla
.ws_h:	pha
	txa
	ora <t4
	lsr a
	lsr a
	lsr a
	tay
	txa
	and #7
	stx <t2
	tax
	lda pal2_has,y
	ora bit_tab,x
	sta pal2_has,y
	ldx <t2
	pla
	bra .ws
.rz:	cla
.ws:	pha
	txa
	ora <t4
	tay
	pla
	sta remap_n2,y
	dex
	bpl .l1
	tma #3
	pha
	lda #BK_EDATA0
	tam #3
	lda #$FF
	sta $7FFE
	pla
	tam #3
	rts

set_rm_ptrs:
	jsr mul32_x
	sta <t6
	sta <bat_lo
	lda <t8
	clc
	adc <t7
	sta <bat_hi
	lda <t8
	adc #$60
	sta <t7
	rts

rm_fhi:  .db $77, $77, $61, $61
rm_sbk:  .db BK_NEAR, BK_NEAR, BK_MORIG, BK_MORIG
rm_dbk:  .db BK_NPAL, BK_NPAL, BK_MP2, BK_MP3
rm_dhi:  .db $80, $90, $80, $80
rm_llo:  .db <remap_n2, <remap_n3, <remap_m2, <remap_m3
rm_lhi:  .db >remap_n2, >remap_n3, >remap_m2, >remap_m3

ensure_near_remap:
	bpl .rm_go
	rts
.rm_go:	cly
	bra ensure_remap
ensure_mid_remap:
	ldy #2
ensure_remap:
	sta <t6
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	tya
	ora pal_fit_p
	tay
	lda rm_fhi,y
	sta .ckf+2
	sta .stf+2
	ldx pal_fit_p
	lda bit_tab+2,x
	sta <t0
	ldx <t6
.ckf:	lda $7700,x
	bit <t0
	bne .done
	ora <t0
.stf:	sta $7700,x
	lda rm_llo,y
	sta rm_lut+1
	sta rm_lut2+1
	lda rm_lhi,y
	sta rm_lut+2
	sta rm_lut2+2
	lda rm_dhi,y
	sta <t7
	lda rm_sbk,y
	tam #3
	lda rm_dbk,y
	tam #4
	jsr set_rm_ptrs
	jsr remap_tile
.done:	jmp pop43_rts

cold_build_slot:
	ldy cur_slot_y
	lda SL_MISS_M3,y
	and #3
	cmp #2
	bne .is_edge
	; Build pure near pair slot Y (call ensure_near_fast before setting t6/t7 since it clobbers t6)
	lda SL_AHI_M3,y
	sta cur_dhi
	lda SL_K0_M3,y
	sta cur_b4
	jsr ensure_pair_nL_nR
	ldy cur_slot_y
	lda SL_BANK_M3,y
	sta <t6
	lda SL_ALO_M3,y
	sta <t7
	jsr build_near_shift_raw
	ldy cur_slot_y
	cla
	sta SL_MISS_M3,y
	rts

.is_edge:
	lda SL_K0_M3,y
	sta cur_eid_l
	tax
	lda SL_MISS_M3,y
	asl a
	cla
	rol a
	sta cur_eid_h
	jsr build_edge_tile_raw
	ldy cur_slot_y
	lda SL_MISS_M3,y
	and #$80
	sta SL_MISS_M3,y
	rts

ensure_pair_nL_nR:
	ldx cur_b4
	lda $7100,x
	sta <c_nL
	lda $7200,x
	sta <c_nR
	lda <c_nL
	bmi .chk_r
	jsr ensure_near_fast
.chk_r:	lda <c_nR
	bmi .done_np
	jmp ensure_near_fast
.done_np:
	rts

build_near_shift_raw:
	lda cur_dhi
	sta sp_sd+2
	jsr set_sp_lr
	lda dn
	jsr sp_run
	ldx dn
	lda bit_tab-1,x
	ldx cur_b4
	ora $7400,x
	sta $7400,x
	rts

build_edge_tile_raw:
	tma #4
	pha
	lda #BK_ETAGS
	tam #4
	lda #$84
	clc
	adc cur_eid_h
	sta .r_p+2
	adc #4
	sta .r_m+2
	ldx cur_eid_l
.r_p:	lda $8400,x             ; z_pid
	sta <z_pid
.r_m:	lda $8800,x
	sta <c_mt
	pla
	tam #4
build_edge_tile_key:
	jsr load_pid_nl_nr
	lda dn
	asl a
	ora #$60
	tay
	iny
	jsr canon_nl_nr_ay
	jsr prep_edge_pal_remaps
	jsr edge_comp_7e
	tma #4
	pha
	lda cur_eid_h
	clc
	adc #$94
	sta .epl+2
	sec
	sbc #10
	sta .erd+2
	sta .ewd+2
	lda #BK_ETAGS
	tam #4
	lda c_pal
	ldy cur_eid_l
.epl:	sta $9400,y
.erd:	lda $8A00,y
	ora #$80
.ewd:	sta $8A00,y
	pla
	tam #4
	rts


load_pid_nl_nr:
	tma #4
	pha
	lda #BK_EDATA2
	tam #4
	ldy <z_pid
	lda $9E00,y             ; PID_NL
	sta <c_nL
	lda $9F00,y             ; PID_NR
	sta <c_nR
	pla
	tam #4
	rts


; Canonicalize c_nL against shl page A and c_nR against shr page Y (in BK_UTIL MPR3).
canon_nl_nr_ay:
	sta .cs+2
	sty <t0
	tma #3
	pha
	tma #4
	pha
	lda #BK_ETAGS
	tam #4
	lda #BK_UTIL
	tam #3
	clx
.clp:	ldy <c_nL,x
	bmi .cok
	lda $9E00,y
	tay
.cs:	lda $6200,y
	bne .cok
	lda #$FF
	sta <c_nL,x
.cok:	lda <t0
	sta .cs+2
	inx
	cpx #2
	bcc .clp
	jmp pop43_rts

prep_near_nm:
	lda <c_nL
	jsr ensure_near_cmask
	lda <c_nR
	jsr ensure_near_cmask
	lda #BK_UTIL
	tam #3
	stz need_nm_l
	stz need_nm_h
	ldx <c_nL
	jsr or_nm_sub
	ldx <c_nR
or_nm_sub:
	txa
	bmi .on_x
	lda $7800,x
	ora need_nm_l
	sta need_nm_l
	lda $7880,x
	ora need_nm_h
	sta need_nm_h
.on_x:	rts

prep_edge_pal_remaps:
	tma #3
	pha
	jsr prep_near_nm
	jsr load_need_cm
	pla
	tam #3

	jsr alloc_edge_pal

	jsr ensure_near_lr_remap
	lda <c_mt
	jsr ensure_mid_remap

	lda pal_fit_p
	asl a
	asl a
	asl a
	asl a
	ora #$20
	sta c_pal
	rts

ensure_near_lr_remap:
	lda <c_nL
	jsr ensure_near_remap
	lda <c_nR
	jmp ensure_near_remap

load_need_cm:
	lda #BK_UTIL
	tam #3
	ldx <c_mt
	lda $6100,x
	bit #2
	bne .lnc_ok
	txa
	jsr ensure_mid_cmask
	ldx <c_mt
.lnc_ok:lda $7B00,x
	sta need_cm_l
	lda $7C00,x
	sta need_cm_h
	rts

get_ring_off:
	txa
	lsr a
	bcc .even
	inc a
	rts
.even:	eor #$FF
	inc a
	rts

pw_cap_hit:
	lda edge_cnt_l
	cmp #240
	lda edge_cnt_h
	sbc #1
	rts

cold_pw61_step:
	lda pw_done
	beq .go
	rts
.go:	tma #3
	pha
	tma #4
	pha
	lda dn
	pha
	lda #BK_UTIL
	tam #3
	lda #8
	sta pw_pass
	stz pw_even_m

	jsr pw_cap_hit
	bcc .ring_lp
.pw_fin:lda #1
	sta pw_done
	jmp .exit

.ring_lp:
	ldx pw_ring_i
	cpx #65
	bcs .pw_fin
	jsr get_ring_off
	bpl .ro_pos
	clc
	adc pw_n0_ctr
	bcs .ro_ok
	bra .j_nring
.ro_pos:clc
	adc pw_n0_ctr
	bcs .j_nring
.ro_ok:	cmp m1_max_col
	bcc .row_lp
.j_nring:jmp .nxt_ring

.row_lp:
	ldx pw_row
	cpx #16
	bcc .rw_has
	jmp .nxt_ring
.rw_has:lda $60C0,x
	beq .j_nrow
.col_lp:
	lda pw_col
	cmp #33
	bcc .cl_ok
.j_nrow:jmp .nxt_row
.cl_ok:	; On dark frames, bound cell scan to 2048 checks + pw_bud=48; on bright dn==0, obey < 56
	lda LOCKB
	and #$08
	beq .br_lim
	inc pw_even_m
	bne .do_c
	dec pw_pass
	bne .do_c
	bra .j_ex
.br_lim:lda FRAMES
	cmp lastrf
	bne .j_ex
	jsr row_elapsed
	cmp #56
	bcc .do_c
.j_ex:	jmp .exit
.do_c:	lda #BK_EDATA2
	tam #4
	lda pw_row
	ora #$80
	sta .r_cp+2
	ldx pw_ring_i
	jsr get_ring_off
	clc
	adc pw_n0_ctr
	clc
	adc pw_col
	bcs .j_advc
	tax
.r_cp:	lda $8000,x
	cmp #$FF
	beq .j_advc
	sta pw_pid_l
	sta <z_pid

.dn_lp:	ldx pw_dn_i
	cpx #3
	bcc .dn_c1
.j_advc:jmp .adv_c
.dn_c1:	inx
	txa
	asl a
	sta dn
	jsr mc_set_dn
	lda dn
	dec a
	ora #$90
	sta .p_nca+2
	clc
	adc #7
	sta .p_npid+2
	sta rnp_wnp+2
	lda #BK_EDATA2
	tam #4
	lda pw_pid_l
	sta <z_pid
	tay
.p_npid:lda $9700,y
	cmp #$FF
	beq .j_ndn
	sta <z_npid
	cmp #$FE
	bne .np_has
	jsr resolve_npid_fallback
	cmp #$FF
	bne .np_has
.j_ndn:	jmp .nxt_dn
.np_has:tay
	lda np_dn_bit
	and $7400,y
	bne .np_dn_ok
	sty cur_b4
	jsr ensure_pair_nL_nR
	ldy cur_b4
	lda np_bk_cur
	sta <t6
	lda $7480,y
	sta <t7
	lda $7580,y
	ora np_hi_cur
	sta cur_dhi
	jsr build_near_shift_raw
.np_dn_ok:
	lda #BK_EDATA2
	tam #4
.chk_ed:ldy pw_pid_l
	sty <z_pid
.p_nca:	lda $9000,y
	beq .nxt_dn
	sta pw_pid_h

.mv_lp:	ldx pw_mvar_i
	cpx #4
	bcs .nxt_dn
	jsr pw_cap_hit
	bcc .mv_go
	jmp .pw_fin
.mv_go:	jsr mul32_x
	clc
	adc mvar_cur
	and #$60
	sta <z_mvar

	; Check mid tile at (pw_row, (pw_col + moff_cur) & $1F | z_mvar)
	lda #BK_M0HI
	tam #4
	ldy pw_col
	lda $9F20,y
	ora <z_mvar
	tay
	lda pw_row
	ora #$80
	sta .r_mt+2
.r_mt:	lda $8000,y
	beq .nxt_mv
	sta <c_mt
	jsr ensure_mid61
	ldx <c_mt
	lda $7F00,x
	and pw_pid_h
	beq .nxt_mv
.do_ed:
	; Edge tile!
	lda #BK_ETAGS
	tam #4
	jsr cold_edge_alloc
	clc
	lda <t5
	adc #$8A
	sta .ce+2
	ldy <t4
.ce:	lda $8A00,y
	bmi .nxt_mv
.ed_new:sty cur_eid_l
	lda <t5
	sta cur_eid_h
	jsr build_edge_tile_raw
.pw_built:
	dec pw_bud
	beq .exit
	bmi .exit
.nxt_mv:
	inc pw_mvar_i
	bra .mv_lp
.nxt_dn:
	stz pw_mvar_i
	inc pw_dn_i
	jmp .dn_lp
.adv_c:
	jsr clr_pw_d_m
	inc pw_col
	jmp .col_lp
.nxt_row:
	jsr clr_pw_c_d_m
	inc pw_row
	jmp .row_lp
.nxt_ring:
	jsr clr_pw_r_c_d_m
	inc pw_ring_i
	jmp .ring_lp

.exit:	pla
	sta dn
	jmp pop43_rts

clr_pw_state:
	stz pw_pass
	stz pw_ring_i
	stz pw_done
clr_pw_r_c_d_m:
	stz pw_row
clr_pw_c_d_m:
	stz pw_col
clr_pw_d_m:
	stz pw_dn_i
	stz pw_mvar_i
	rts

cold_ensure_m0_slots:
	inc ac_m0_rt_sp
	bne .m0_rt_ok
	inc ac_m0_rt_sp+1
.m0_rt_ok:
	tma #3
	pha
	lda m0_blast_bk
	tam #3
	clx
.l0:	cpx slots0
	bcs .chk1
	jsr .chk_slot_x
	inx
	bra .l0
.chk1:	ldx slots1_ptr
.l1:	cpx #POOLCAP
	bcs .ok3
	jsr .chk_slot_x
	inx
	bra .l1
.ok3:	pla
	tam #3
	rts
.chk_slot_x:
	tma #4
	pha
	lda #BK_NPAL
	tam #4
	ldy SL_K0_M3,x
	lda SL_MISS_M3,x
	bmi .is1
	lda $8800,y
	bra .tst
.is1:	lda $9000,y
.tst:	ldy ph59
	and bit_tab-1,y
	bne .ok_x
	phx
	lda SL_K0_M3,x
	sta <t4
	lda SL_MISS_M3,x
	rol a
	cla
	rol a
	sta <t5
	jsr calc_m0_addr
	jsr fetch_m0_keys
	jsr build_slot59_raw
	plx
.ok_x:	pla
	tam #4
	rts


cold_edge_alloc:
	lda <z_pid
	asl a
	eor <c_mt
	tax
	lda <z_pid
	lsr a
	lsr a
	eor <c_mt
	and #1
	ora #$80
	sta .hb0+2
	ora #2
	sta .hb1+2
.hb0:	lda $8000,x
	sta <t4
.hb1:	lda $8200,x
	bmi .see_new
	sta <t5
.see_disp:
	stz <t2
	ldy <t4
	lda <t5
	clc
	adc #$84
	sta <t3
	lda [t2],y
	cmp <z_pid
	bne .dnx
	jsr .ad4
	lda [t2],y
	cmp <c_mt
	bne .dnx
	jsr .ad2
	lda [t2],y
	and #7
	cmp dn
	beq .see_hit
.dnx:	lda <t5
	clc
	adc #$8E
	sta <t3
	lda [t2],y
	bmi .see_new
	sta <t5
	dec <t3
	dec <t3
	lda [t2],y
	sta <t4
	bra .see_disp
.see_hit:
	clc
	rts

.see_new:
	lda edge_cnt_h
	cmp #2
	bcc .ec_al
	stz <t4
	lda #1
	sta <t5
	bra .ins
.ec_al:	tii edge_cnt_l, $2000 + t4, 2
	inc edge_cnt_l
	bne .ins
	inc edge_cnt_h
.ins:	stz <t2
	lda <t5
	clc
	adc #$84
	sta <t3
	ldy <t4
	lda <z_pid
	sta [t2],y
	jsr .ad4
	lda <c_mt
	sta [t2],y
	jsr .ad2
	lda dn
	sta [t2],y
	stx <t0
	lda .hb0+2
	jsr .hsw
	lda <t4
	sta [t0]
	lda .hb1+2
	jsr .hsw
	lda <t5
	sta [t0]
	jsr .ad4
	cla
	sta [t2],y
	jsr .ad2
	lda #$20
	sta [t2],y
	clc
	rts
.hsw:	sta <t1
	jsr .ad2
	lda [t0]
	sta [t2],y
	rts
.ad4:	lda #4
	.db $2C
.ad2:	lda #2
.ad3:	clc
	adc <t3
	sta <t3
	rts

; Moved cold_clear_stamps to Bank 2 ($7D) entry $56.
; Moved cold_chk_hooked/hookin/hookout/palz to Bank 2 ($7D).

; Moved cold_build_m0_ph0 to Bank 2 ($7D) entry $59.

; Moved cold_reset_cache_state and cold_setup_vars to Bank 2 ($7D).

; ---------------------------------------------------------------- Mode 1 (cold_ac_detect moved to Bank 2)

ac_lut_lookup_fast:
	lda <c_mt
	asl a
	sta $1A02
	lda <prev_nwl
	rol a
	sta $1A03
	lda ac_lut_bkhi
	sta $1A04
ac_lut_read:
	lda $1A00
	sta cur_eid_l           ; tid_lo
	lda $1A00
	bmi .miss
	tay
	and #$07
	sta cur_eid_h           ; tid_hi (0..5)
	tya
	and #$40
	lsr a
	lsr a
	ora #$20
	sta c_pal
	tya
	and #$20
	beq .lut_ok
	lda dn
	lsr a
	bcc .lut_ok
	tii cur_eid_l, edge_ring_l, 2
	lda #$80
	bra .set_cb
.lut_ok:jmp ac_tid_to_b012
.miss:	cla
.set_cb:sta ac_comp_buf
	clc
	rts

ac_chk_dict_cap:
	lda ac_dict_cnt_l
	cmp ac_edge_max_l
	lda ac_dict_cnt_h
	sbc ac_edge_max_h
	bcc .dc_ok
	inc ac_full_hits
	bne .dc_ok
	inc ac_full_hits+1
.dc_ok:	rts

ac_build_edge_triple_vb:
ac_build_edge_1dn:
ac_build_edge_triple:
	lda ac_comp_buf
	bmi bet_sp
	jsr ac_chk_dict_cap
	bcc bet_sp
	cla
	clc
	rts
bet_sp:	jsr ac_prep_fid_nl_nr
	jsr prep_edge_pal_remaps
	tma #3
	pha
	tma #4
	pha
	jsr ac_ed0_chk_cache
	beq .bet_c7
	sec
	jsr ed0_step
.bet_c7:lda #BK_EDATA0
	tam #3
	lda #8
	sta $7FFD
	jsr ed0_hit
	jsr ac_emit_triple_cur
	lda #1
	sta ws8_dirty
	sec
	jmp pop43_rts

ac_emit_triple_cur:
	jsr ac_set_p1_lhi
	lda ac_comp_buf
	bmi .in_pl
	tii ac_dict_cnt_l, edge_ring_l, 2
	inc ac_dict_cnt_l
	bne .in_pl
	inc ac_dict_cnt_h
.in_pl:	stz ac_comp_buf
	tii edge_ring_l, cur_eid_l, 2
	lda #BK_AC
	tam #3
	jsr ac_tid_to_b012
	lda #BK_EDATA0
	tam #3
	ldx cur_dhi
	ldy cur_eid_l
	lda cur_eid_h
	jsr ac_p0_set_24
	clx
ed0_c7:	phx
	jsr ac_ed0_comp_x
	tia $8220, $1A00, 32
	plx
	inx
	cpx #7
	bcc ed0_c7
	ldx edge_ring_l
	lda edge_ring_h
ac_wr_p1_lut:
	tay
	lda <prev_nwl
	asl a
	pha
	lda <c_mt
	asl a
	sta $1A12
	pla
	adc #0
	sta $1A13
	stx $1A10
	tya
	ldx pal_fit_p
	beq .lut_p2
	ora #$40
.lut_p2:sta $1A10
	rts
ac_set_p1_lhi:
	lda ac_lut_bkhi
	sta $1A14
	rts

ac_ed0_chk_cache:
	lda #BK_EDATA0
	tam #3
	lda $7FFE
	cmp <prev_rR
	bne .ecc_no
	lda $7FFF
	cmp pal_fit_p
	bne .ecc_no
	lda $7FFD
	and #$7F
	cmp #8
	sec
	rts
.ecc_no:clc
	rts

ac_rebind_ac_lut:
	lda #BK_AC
	tam #3
	lda ac_bat_bk
	tam #4
	jsr ac_set_p0_ctrl
	lda ac_lut_bkhi
	sta $1A04
	rts

ac_prep_fid_nl_nr:
	lda <prev_rR
	sta <z_pid
	jsr load_pid_nl_nr
	lda #$62
	ldy #$6F
	jmp canon_nl_nr_ay

ed0_step:
	lda #2
	bcc .e_st
	dec a
.e_st:	sta <t2
	sta <t3
	lda <prev_rR
	sta $7FFE
	lda pal_fit_p
	sta $7FFF
	jsr ac_ed0_prep_ptrs
ed0_blp:
	lda #BK_UTIL
	tam #4
	lda <t3
	jsr ac_ed0_build_1dn
	lda #BK_EDATA0
	tam #3
	ldx <t3
	dex
	lda ac_b0_shl5,x
	sta ed0_t32+3
	lsr a
	sta ed0_t16+3
ed0_t32:tii $9EA0, $6000, 32
ed0_t16:tii $9EC0, $6100, 16
	lda <t3
	clc
	adc <t2
	sta <t3
	sta $7FFD
	cmp #8
	bcc ed0_blp
	sec
	rts
ed0_hit:
	lda pal_fit_p
	clc
	adc #BK_MP2
	tam #3
	lda #BK_EDATA0
	tam #4
	ldx <c_mt
	jsr set_near_src
	sta ed0_cmt+1
	sty ed0_cmt+2
ed0_cmt:tii $6000, $8200, 32
	rts

ac_ed0_comp_x:
	lda ac_b0_shl5,x
	sta .n0+1
	lsr a
	sta <t1
	ldy #31
.lp:	tya
	and #$0F
	ora <t1
	tax
	lda $8100,x
	and $8200,y
.n0:	ora $8000,y
	sta $8220,y
	dey
	bpl .lp
	rts

ac_ed0_prep_ptrs:
	lda <c_nL
	jsr ed0_ptr_sub
	sta ed0_ml+1
	stx ed0_ml+2
	sty ed0_sl+2
	lda <t0
	sta ed0_sl+1
	lda <c_nR
	jsr ed0_ptr_sub
	sta ed0_mr+1
	stx ed0_mr+2
	sty ed0_sr+2
	lda <t0
	sta ed0_sr+1
	rts
ed0_ptr_sub:
	tax
	bpl ed0_ptr_ok
	clx
	cly
	rts
ed0_ptr_ok:
	jsr mul32_x
	sta <t0
	lda pal_fit_p
	asl a
	asl a
	asl a
	asl a
	adc #$60
	adc <t8
	pha
	txa
	jsr mul8_x70
	ply
	rts

ac_ed0_build_1dn:
	asl a
	ora #$80
	sta ed0_tl0+2
	sta ed0_tl1+2
	inc a
	sta ed0_tr0+2
	sta ed0_tr1+2
	lda #BK_NEAR
	tam #3
	ldy #7
	ldx #14
ed0_mlp:stx <t1
	cla
	ldx ed0_ml+2
	beq ed0_mr0
ed0_ml:	lda $7000,y
	tax
ed0_tl0:lda $8200,x
ed0_mr0:sta <t0
	ldx ed0_mr+2
	beq ed0_msv
ed0_mr:	lda $7000,y
	tax
ed0_tr0:lda $8300,x
	ora <t0
ed0_msv:eor #$FF
	ldx <t1
	sta $9EC0,x
	sta $9EC1,x
	dex
	dex
	dey
	bpl ed0_mlp
	lda #BK_NPAL
	tam #3
	ldy #31
ed0_slp:cla
	ldx ed0_sl+2
	beq ed0_nr0
ed0_sl:	lda $6000,y
	tax
ed0_tl1:lda $8200,x
ed0_nr0:sta <t0
	ldx ed0_sr+2
	beq ed0_ssv
ed0_sr:	lda $6000,y
	tax
ed0_tr1:lda $8300,x
	ora <t0
ed0_ssv:sta $9EA0,y
	dey
	bpl ed0_slp
	rts

ac_b0_shl5: .db $00, $20, $40, $60, $80, $A0, $C0, $E0

ac_std_m1: .db $AC, $8C, $6C, $4C, $2C, $0C
ac_a1e_m1: .db $80, $60
ac_tid_to_b012:
	ldy cur_eid_l
	ldx cur_eid_h
	lda ac_slot_cur
	bne .b_std
	cpy #<973
	txa
	sbc #>973
	bcc .b_std
	tax
	tya
	sbc #<973
	tay
	lda #$1E
	sta <t0
	lda ac_a1e_m1,x
	bra .b_com
.b_std:	lda ac_near_bkhi
	sta <t0
	lda ac_std_m1,x
.b_com:	clc
	adc $7100,y
	sta cur_eid_l
	txa
	adc <t0
	sta cur_eid_h
	lda $7000,y
	sta cur_dhi
	sec
	rts

; ---------------------------------------------------------------- Mode 1 AC ownrows ($3E)
; Moved ac_copy_mid_out + ac_m1_dn0_ownrows to Bank 2 ($7D) entry $53.

cold_ac_ownrows:
	lda OP_MAWRLO
	sta cur_mawr_lo
	lda OP_MAWRHI
	sta cur_mawr_hi
	lda #BK_AC
	tam #3
	lda dn
	bne .ck_act
	lda #$77
	jsr call_cold2
	bcc .d0_nb
	stz m1_blast_pg
	stz slots_cur
	rts
.d0_nb:	stz <t6
	lda #$71
	jsr call_cold2
	lda #BK_EDATA1
	sta m1_blast_bk
	stz slots_cur
	jsr ac_stamp_vbat
	bra .bl16

.ck_act:
	stz AC_UP_SNAP
	jsr ac_flush_pid_pend
	lda ac_lazy_pal_ok
	beq .rebuild
	lda dn
	jsr ac_act_match
	bcs .fin_b2
.rebuild:
	jsr ac_ownrows_inner
.fin_b2:lda #$7A
	jsr call_cold2
	lda m1_blast_pg
	beq .nb16
.bl16:	stz m1_blast_pg
	lda <t3
	ora <t4
	beq .nb16
	lda m1_blast_bk
	tam #4
	tii cur_mawr_lo, $2000 + bat_lo, 2
	lda #$98
	jsr .st_hi
	lda #2
	sta <VDCREG
	ldx #8
.bl8:	lsr <t4
	ror <t3
	bcs .go_e
	jsr .adv_b
	bra .do_o
.go_e:	jsr .vrow
.e0:	tia $9800, VDC_DATA_L, 32
.e1:	tia $9820, VDC_DATA_L, 32
.e2:	tia $9840, VDC_DATA_L, 2
.do_o:	lsr <t4
	ror <t3
	bcs .go_o
	jsr .adv_b
	bra .nx_p
.go_o:	jsr .vrow
.o0:	tia $9880, VDC_DATA_L, 32
.o1:	tia $98A0, VDC_DATA_L, 32
.o2:	tia $98C0, VDC_DATA_L, 2
.nx_p:	lda .e0+2
	inc a
	jsr .st_hi
	dex
	bne .bl8
.nb16:	rts
.st_hi:	sta .e0+2
	sta .e1+2
	sta .e2+2
	sta .o0+2
	sta .o1+2
	sta .o2+2
	rts
.vrow:	sei
	st0 #0
	lda <bat_lo
	sta VDC_DATA_L
	lda <bat_hi
	sta VDC_DATA_H
	st0 #2
	cli
.adv_b:	clc
	lda <bat_lo
	adc #64
	sta <bat_lo
	bcc .ab_x
	inc <bat_hi
.ab_x:	rts

ac_stamp_zp = rm_p0
ac_ed_zp    = rm_p1
ac_np_zp    = rm_p2
ac_mvhi_zp  = rm_p3
ac_pal_zp   = rm_o0
ac_b1_zp    = rm_o1
ac_b2_zp    = rm_o2
ac_frcnt_zp = rm_o3

ac_ownrows_inner:
	cla
	bra ac_ownrows_ex
ac_ownrows_yield:
	lda #1
ac_ownrows_ex:
	sta AC_OWN_YLD
	jsr ac_flush_pid_pend
	jsr ac_ensure_nl_fr
	jsr ac_apply_pn_bat_all
	jsr ac_rebind_ac_lut
	lda AC_OWN_PART
	beq .own_init
	lda n0_cur
	cmp AC_OWN_N0
	bne .own_init
	lda mvar_cur
	cmp AC_OWN_MV
	bne .own_init
	lda moff_cur
	cmp AC_OWN_MO
	bne .own_init
	jsr ac_reload_inner_zp
	ldx AC_OWN_IDX
	jmp .fr_go_x
.own_init:
	stz AC_OWN_PART
	jsr ac_chk_fr_mv
	bne .fr_set_cold
	lda ac_odd_cnt
	beq .fr_ck_cap
.fr_rf_w:
	lda #$65
	jsr call_cold2
	lda #BK_AC
	tam #3
	jsr ac_rebind_ac_lut
.fr_ck_cap:
	lda ac_fr_ed_cnt
	sta <ac_ed_zp
	sta ac_ed_cnt
	bne .eh_nw
	jsr ac_bump_eh_stamp
.eh_nw:	lda #POOLCAP
	sec
	sbc AC_PN_BASE_BAT
	sbc ac_nl_pn_np
	bcc .fr_rf_w
	sbc <ac_ed_zp
	bcc .fr_rf_w
	lda #$80
	sta .fr_cm_j
	lda #(.fr_cm_warm - .fr_cm_j - 2)
	sta .fr_cm_j+1
	bra .fr_st_np
.fr_set_cold:
	inc ac_nl_gen
	bne .fg_ok
	inc ac_nl_gen
.fg_ok:	stz ac_fr_ed_cnt
	stz <ac_ed_zp
	stz ac_ed_cnt
	jsr ac_bump_eh_stamp
	lda #$EA
	sta .fr_cm_j
	sta .fr_cm_j+1
.fr_st_np:
	jsr bump_stamp
	lda cur_stamp
	sta <ac_stamp_zp
	lda ac_nl_pn_np
	sta <ac_np_zp
	sta ac_np_cnt
	stz ac_odd_cnt
	lda #1
	sta ac_lazy_pal_ok
	ldx dn
	lda ac_b0_shl5,x
	sta ac_work_dn
	jsr ac_reload_inner_zp

.fr_go:	clx
.fr_go_x:
	cpx <ac_frcnt_zp
	bne .fr_lp
	jmp .r_fin
.fr_lp:
	lda $8380,x
	sta <t2
	lda $8300,x
	sta <t3
	ldy $8400,x
	sty <prev_rR
.fr_nca:lda $9700,y
	beq .fr_nl
	sta <prev_nwh
.fr_cm_j:
	bra .fr_cm_warm
	lda [t2]
	sec
	sbc mbase_lo
	sta $8600,x
	ldy <prev_nwh
	iny
	beq .fr_mid
.fr_cm_go:
	tay
	beq .fr_nl
	sty <c_mt
	lda AC_SEEN_M3,y
	and <prev_nwh
	beq .fr_nl
	jmp .fr_edge
.fr_cm_warm:
	ldy <prev_nwh
	iny
	beq .fr_mid_w
	ldy $8980,x
	bpl .fr_eidx_hit
	lda $8600,x
	bra .fr_cm_go
.fr_mid_w:
	lda $8600,x
	bra .fr_mid
.fr_eidx_hit:
	lda AC_ED_PAL_M3,y
	sta <ac_pal_zp
	jmp .ed_wb
.fr_nl:	lda #$FF
	sta $8980,x
	ldy <prev_rR
.fr_near:
	lda AC_NP_STAMP_M3,y
	cmp <ac_stamp_zp
	beq .np_hit
	lda <t4
	beq .fb_near_y
	dec <t4
	stx <prev_cls
	ldx <ac_np_zp
	inc <ac_np_zp
	lda <ac_stamp_zp
	sta AC_NP_STAMP_M3,y
	tya
	sta AC_NP_PID_M3,x
	txa
	clc
	adc AC_PN_BASE_BAT
	adc #<POOLBASE
	sta AC_NP_SLOT_M3,y
	ldx <prev_cls
	bra .np_wr
.np_hit:lda AC_NP_SLOT_M3,y
.np_wr:	sta [t2]
	ldy #1
	lda #>POOLBASE
	sta [t2],y
	jmp .fr_nx

.fr_mid:
	sta <c_mt
	lda #$FF
	sta $8980,x
	lda <c_mt
	clc
	adc mbase_lo
	sta [t2]
	lda m0_whi
	adc #0
	ldy #1
	sta [t2],y
	jmp .fr_nx

.fb_near_y:
	lda #$FF
	sta $8980,x
	lda #BK_EDATA2
	tam #4
	lda $9E00,y
	pha
	lda ac_bat_bk
	tam #4
	pla
	bmi .fb_dn
	clc
	adc nbase_lo
	sta [t2]
	lda nbase_hi
	adc #0
	ldy #1
	sta [t2],y
.fb_dn:	jmp .fr_nx

.fr_edge:
	lda $8480,x
	sta <prev_nwl
	stx <prev_cls
	asl a
	eor <c_mt
	tax
.eh_lp:	lda AC_EH_STAMP_M3,x
	cmp ac_eh_stamp
	bne .eh_miss
	ldy AC_EH_SLOT_M3,x
	lda AC_ED_TR_LO_M3,y
	cmp <prev_nwl
	bne .eh_nxt
	lda AC_ED_TR_HI_M3,y
	cmp <c_mt
	beq .eh_hit
.eh_nxt:inx
	bra .eh_lp
.eh_hit:lda AC_ED_PAL_M3,y
	sta <ac_pal_zp
	ldx <prev_cls
	lda AC_ED_B2_M3,y
	bmi .eh_wb
	tya
	jmp .ed_wr
.eh_wb:	jmp .ed_wb
.eh_miss:
	lda <t4
	beq .fb_near_x2
	phx
	ldx <prev_cls
	bra .ed_lut_in
.fb_near_x2:
	ldx <prev_cls
	ldy <prev_rR
	jmp .fb_near_y
.ed_lut_in:
	jsr ac_lut_lookup_fast
	bcc .eb_mk
	lda cur_eid_l
	sta <ac_b1_zp
	lda cur_eid_h
	sta <ac_b2_zp
	lda c_pal
	sta <ac_pal_zp
	dec <t4
	jmp .ed_got
.eb_mk:	jsr ac_sv_nped
	lda LOCKB
	and #$08
	bne .eb_7s
	lda AC_OWN_YLD
	beq .eb_7s
	cmp #30
	bcs .eb_yld
	jsr ac_same_vb
	bcc .eb_yld
	jsr ac_vb_rem
	cmp #9
	bcs .eb_7s
.eb_yld:plx
	ldx <prev_cls
	jmp .own_yld_sv
.eb_7s:	jsr ac_build_edge_triple
.eb_af:	php
	pha
	jsr ac_rebind_ac_lut
	jsr ac_reload_inner_zp
	ldx <prev_cls
	lda $8380,x
	sta <t2
	lda $8300,x
	sta <t3
	lda cur_eid_l
	sta <ac_b1_zp
	lda cur_eid_h
	sta <ac_b2_zp
	lda c_pal
	sta <ac_pal_zp
	pla
	plp
	bcs .eb_dec
	plx
	cmp #0
	bne .eb_ysv
	jmp .fb_near_x2
.eb_ysv:ldx <prev_cls
	jmp .own_yld_sv
.eb_dec:
	dec <t4
.ed_got:
	plx
	ldy <ac_ed_zp
	inc <ac_ed_zp
	lda ac_eh_stamp
	sta AC_EH_STAMP_M3,x
	tya
	sta AC_EH_SLOT_M3,x
	lda <prev_nwl
	sta AC_ED_TR_LO_M3,y
	lda <c_mt
	sta AC_ED_TR_HI_M3,y
	lda cur_dhi
	sta AC_ED_B0_M3,y
	lda <ac_b1_zp
	sta AC_ED_B1_M3,y
	ldx <prev_cls
	lda <ac_pal_zp
	sta AC_ED_PAL_M3,y
	lda <ac_b2_zp
	sta AC_ED_B2_M3,y
	bmi .ed_wb
	tya
.ed_wr:	sta $8980,x
.ed_wb:	tya
	eor #$FF
.ed_w0:
	sta [t2]
	ldy #1
	lda #>POOLBASE
	ora <ac_pal_zp
	sta [t2],y
.fr_nx:	inx
	cpx <ac_frcnt_zp
	beq .r_fin
	txa
	and #7
	beq .fr_ck_y
.fr_lpj:jmp .fr_lp
.fr_ck_y:
	lda AC_OWN_YLD
	beq .fr_lpj
	lda LOCKB
	and #$08
	bne .fr_lpj
	lda AC_OWN_YLD
	cmp #30
	bcc .fr_vy
	lda SPLITN
	cmp #2
	bcs .own_yld_sv
.fr_vy:	phx
	jsr ac_same_vb
	bcc .fr_ypx
	jsr ac_vb_rem_fine
	plx
	cmp AC_OWN_YLD
	bcs .fr_lpj
	bra .own_yld_sv
.fr_ypx:plx
.own_yld_sv:
	stx AC_OWN_IDX
	jsr ac_sv_nped
	tii n0_cur, AC_OWN_N0, 3
	lda #1
	sta AC_OWN_PART
	clc
	rts

.r_fin:	stz AC_OWN_PART
	jsr ac_sv_nped
	sta ac_fr_ed_cnt
	clc
	adc ac_np_cnt
	sta slots_cur
	lda #1
	sta ac_act_ok
	sta ac_fr_mv_ok
	tii n0_cur, ac_act_n0, 3
	tii mvar_cur, ac_fr_mv, 2
	lda dn
	sta ac_bat_dn
	sec
	rts
ac_sv_nped:
	lda <ac_np_zp
	sta ac_np_cnt
	lda <ac_ed_zp
	sta ac_ed_cnt
	rts

ac_bump_eh_stamp:
	inc ac_eh_stamp
	bne .bes
	inc ac_eh_stamp
	jmp clear_stamps
.bes:	rts

ac_reload_inner_zp:
	lda cur_stamp
	sta <ac_stamp_zp
	lda ac_ed_cnt
	sta <ac_ed_zp
	lda ac_np_cnt
	sta <ac_np_zp
	lda #POOLCAP
	sec
	sbc AC_PN_BASE_BAT
	sbc <ac_np_zp
	bcc .riz_0
	sbc <ac_ed_zp
	bcs .riz_ok
.riz_0:	cla
.riz_ok:sta <t4
	lda moff_cur
	sta <t5
	lda ac_nl_fr_cnt
	sta <ac_frcnt_zp
	lda mvar_cur
	lsr a
	lsr a
	lsr a
	lsr a
	ora #$78
	sta <ac_mvhi_zp
	rts

; Ensure BK_M1_BAT pure-near list matches n0_cur. MPR3=BK_AC.
ac_ensure_nl_fr:
	jsr ac_chk_nl_cur
	beq .nl_ready
	jmp ac_build_nlist
.nl_ready:
	rts

ac_chk_nl_cur:
	lda ac_nl_ok
	beq .cnl_no
	lda n0_cur
	cmp ac_nl_n0
	rts
.cnl_no:lda #1
	rts

ac_chk_fr_mv:
	lda ac_fr_mv_ok
	beq .cfm_no
	lda mvar_cur
	cmp ac_fr_mv
	bne .cfm_no
	lda moff_cur
	cmp ac_fr_mo
	rts
.cfm_no:lda #1
	rts

ac_swap_bat_st:
	ldx ac_bat_bk
	lda ac_st_bk
	sta ac_bat_bk
	stx ac_st_bk
	rts

ac_build_nlist:
	cla
	.db $2C
ac_build_nlist_yield:
	lda #$FF
ac_build_nlist_ex:
	pha
	lda ac_st_n0
	cmp n0_cur
	bne .bn_init
	lda ac_st_ok
	beq .bn_part
	pla
	jmp ac_swap_st_commit
.bn_part:
	lda ac_st_row
	beq .bn_init
	tii ac_st_blk, ac_work_blk, 5
	bra .bn_go
.bn_init:
	stz ac_work_row
.bn_go:
	lda #$FF
	sta ac_work_lim
	pla
	beq .bn_nol
	jsr ac_chk_fine_1
	bcc .bn_rts
	lda LOCKB
	and #$08
	bne .bn_nol
	lda #1
	sta ac_work_lim
.bn_nol:
	lda n0_cur
	cmp ac_st_n0
	beq .bn_k_st
	sta ac_st_n0
	stz ac_st_ok
	stz ac_st_row
.bn_k_st:
	lda ac_st_bk
	sta ac_work_bk
	lda n0_cur
	sta ac_work_n0
	jsr ac_nlist_step
	tii ac_work_blk, ac_st_blk, 5
	bcc .bn_rts
	lda #5
	sta ac_st_ok
	bra ac_swap_st_commit
.bn_rts:
	rts

ac_swap_st_defer_pid:
	lda #1
	.db $2C
ac_swap_st_commit:
	lda #0
ac_swap_st_com:
	pha
	jsr ac_swap_bat_st
	stz ac_bat_ok
	stz ac_fr_mv_ok
	stz ac_odd_cnt
	lda ac_st_ok
	cmp #5
	bcc .sw_nb
	lda n0_cur
	sta ac_bat_m0_n0
	tii ac_st_mv, ac_bat_m0_mv, 2
	lda #4
	sta ac_bat_ok
	lda ac_st_ok
	cmp #6
	bcc .sw_nb
	lda ac_st_mv
	cmp mvar_cur
	bne .sw_nb
	lda ac_st_mo
	cmp moff_cur
	bne .sw_nb
	lda #1
	sta ac_fr_mv_ok
	tii mvar_cur, ac_fr_mv, 2
	stz ac_fr_ed_cnt
.sw_nb:	lda ac_st_pn_np
	sta ac_nl_pn_np
	lda ac_st_fr_cnt
	sta ac_nl_fr_cnt
	stz ac_st_ok
	stz ac_st_row
	lda #$FF
	sta ac_st_n0
	pla
	sta AC_PID_PEND
	bne ac_nc_meta
	stz ac_vram_pn_ok
ac_nlist_commit:
	lda n0_cur
	sta ac_nl_n0
	stz AC_PID_PEND
	stz vram_valid
	jsr ac_copy_nl_pids
	lda n0_cur
	cmp ac_vram_pn_n0
	beq .kp_vp
	stz ac_vram_pn_ok
.kp_vp:	cmp AC_VRAM_ED_M3
	beq ac_nc_meta
	stz ac_vram_ed_ok
ac_nc_meta:
	inc ac_nl_gen
	bne .ng_ok
	inc ac_nl_gen
.ng_ok:	lda #1
	sta ac_nl_ok
	lda n0_cur
	sta ac_nl_n0
	stz ac_act_ok
	stz AC_OWN_PART
	rts

ac_flush_pid_pend:
	lda AC_PID_PEND
	beq ac_cp_pids_x
	stz AC_PID_PEND
	stz vram_valid
	stz ac_vram_pn_ok
	stz ac_vram_ed_ok
ac_copy_nl_pids:
	clx
	lda eng_sc
	cmp #62
	beq .cp_pb
	lda ac_nl_n0
	lsr a
	bcc .cp_pb
	ldx #55
.cp_pb:	stx AC_PN_BASE_BAT
	lda ac_nl_pn_np
	beq ac_cp_pids_x
	sta <t0
	lda ac_bat_bk
	tam #4
	stz .pn_t+1
	stz .pn_t+3
.pn_cp:
.pn_t:	tii $8A00, AC_NP_PID_M3, 32
	lda <t0
	sec
	sbc #32
	beq ac_cp_pids_x
	bcc ac_cp_pids_x
	sta <t0
	lda .pn_t+1
	clc
	adc #32
	sta .pn_t+1
	sta .pn_t+3
	bra .pn_cp
ac_cp_pids_x:
	rts

ac_calc_stg_mv:
	lda #10
	ldx last_dx_neg
	beq .mv_sr
	lda dn
	inc a
	inc a
	bra .mv_sh
.mv_sr:	sec
	sbc dn
.mv_sh:	lsr a
	jmp ac_mvar_ahead

ac_stage_st_ps:
ac_stage_st_mid:
ac_stage_st_in:
	lda ac_st_ok
	cmp #6
	bcc .ss_b2
	jsr ac_calc_stg_mv
	cmp ac_st_mv
	bne .ss_b2
	lda moff_cur
	cmp ac_st_mo
	bne .ss_b2
	clc
	rts
.ss_b2:	lda #$7D
	jsr call_cold2
	sec
	rts

ac_prebuild_d0_ps:
	lda #$80 | 33
	.db $2C
ac_prebuild_d0_bat:
	lda #2
	sta <t8
	jsr .pd0_chk
	bcc .pd0_x
	lda n0_cur
	pha
	lda mvar_cur
	pha
	lda last_dx_neg
	bne .pd0_l
	lda n0_cur
	cmp #255
	beq .pd0_p
	inc n0_cur
	lda #9
	sec
	sbc dn
	bra .pd0_m
.pd0_l:	lda dn
	inc a
.pd0_m:	lsr a
	jsr ac_mvar_ahead
	sta mvar_cur
.pd0_lp:lda #1
	sta <t6
	lda #$71
	jsr call_cold2
	lda #BK_AC
	tam #3
	lda AC_D0_OK
	cmp #6
	bcs .pd0_p
	jsr .pd0_chk
	bcs .pd0_lp
.pd0_p:	pla
	sta mvar_cur
	pla
	sta n0_cur
.pd0_x:	rts
.pd0_chk:
	lda <t8
	bpl .pd0_vb
	ldx SPLITN
	cpx #2
	bcs .pd0_no
	and #$7F
.pd0_vb:jmp ac_chk_vb_a
.pd0_no:clc
	rts

ac_nlist_step:
	lda #$5C
	jmp call_cold2

ac_chk_st_rr:
	lda ac_st_n0
	cmp <prev_rR
	bne .no
	lda ac_st_ok
	rts
.no:	cla
	rts

cold_ac_pre_split2:
	lda cur_mode
	beq .ps_x
	lda dn
	bne .ps_in
.ps_x:	clc
	rts
.ps_in:	jsr ac_update_dir
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	jsr ac_calc_target_n0_dn
	bcs .ps_ht
.ps_bgj:jmp .ps_bg
.ps_ht:	sta <prev_rR
	lda last_dx_neg
	bne .ps_ckl
	lda dn
	cmp #6
	bcc .ps_mid
	lda vram_valid
	bne .ps_end
	bra .ps_mid
.ps_ckl:lda dn
	cmp #3
	bcs .ps_mid
.ps_end:lda ac_nl_ok
	beq .ps_stg
	jsr ac_calc_stg_mv
	tay
	ldx <prev_rR
	lda ac_nl_n0
	cmp <prev_rR
	bne .ps_ck_st
	stz <t7
	jmp .ps_go_b
.ps_ck_st:
	jsr ac_chk_st_rr
	bne .ps_swp
.ps_do_sg:
	phy
	lda #34
	jsr ac_stage_nlist_with_lim
	ply
	jsr ac_chk_st_rr
	beq .ps_bg
.ps_swp:jsr ac_chk_ps_33
	bcc .ps_bg
	ldx <prev_rR
	lda #1
	sta <t7
	bra .ps_go_b
.ps_mid:
	jsr ac_chk_st_rr
	beq .ps_stg
.ps_sm_lp:
	lda ac_st_ok
	beq .ps_stg
	jsr ac_chk_ps_33
	bcc .ps_bg
	jsr ac_stage_st_ps
	bcs .ps_sm_lp
	bra .ps_bg
.ps_stg:lda #34
	jsr ac_stage_nlist_with_lim
	lda SPLITN
	cmp #2
	bcs .ps_p
	jsr ac_chk_st_rr
	bne .ps_sm_lp
.ps_bg:	jsr ac_prebuild_d0_ps
.ps_p:	lda SPLITN
	cmp #2
	jmp pop43_rts
.ps_go_b:
	lda n0_cur
	pha
	lda mvar_cur
	pha
	stx n0_cur
	sty mvar_cur
	lda <t7
	beq .ps_blp
	jsr ac_swap_st_defer_pid
.ps_blp:jsr ac_chk_ps_33
	bcc .ps_pop
	stz <t6
	jsr ac_apply_pn_bat
	bcc .ps_blp
.ps_own:lda #2
	ldx last_dx_neg
	beq .ps_dck
	lda #6
.ps_dck:pha
	jsr ac_act_match
	bcs .ps_ppop
	lda SPLITN
	cmp #2
	bcs .ps_ppop
	lda #40
	jsr ac_chk_vb_a
	bcc .ps_ppop
	lda AC_UP_SNAP
	bne .ps_do_own
	lda ac_odd_cnt
	bne .ps_ppop
	ldy ac_ed_cnt
	cpy #33
	bcs .ps_ppop
	tya
	clc
	adc ac_np_cnt
	cmp #80
	bcs .ps_ppop
	jsr ac_snap_up_m3
.ps_do_own:
	pla
	ldy #39
	jsr ac_run_own_dn_ay
	bra .ps_pop
.ps_ppop:
	pla
.ps_pop:pla
	sta mvar_cur
	pla
	sta n0_cur
	jmp .ps_bg

ac_run_own_dn_ay:
	ldx slots_cur
	phx
	ldx dn
	phx
	sta dn
	tya
	jsr ac_ownrows_ex
	pla
	sta dn
	pla
	sta slots_cur
	rts

ac_snap_up_m3:
	ldx ac_np_cnt
	stx AC_SCRATCH_M3+$E0
	sty AC_SCRATCH_M3+$E2
	lda AC_PN_BASE_BAT
	sta AC_SCRATCH_M3+$E4
	lda #1
	sta AC_UP_SNAP
	tii AC_NP_PID_M3,    AC_SCRATCH_M3,    32
	tii AC_NP_PID_M3+32, AC_SCRATCH_M3+32, 32
	tii AC_NP_PID_M3+64, AC_SCRATCH_M3+64, 32
	tii AC_ED_B0_M3,      AC_SCRATCH_M3+$60, 32
	tii AC_ED_B1_M3,      AC_SCRATCH_M3+$80, 32
	tii AC_ED_B2_M3,      AC_SCRATCH_M3+$A0, 32
	rts

ac_chk_ps_33:
	lda SPLITN
	cmp #2
	bcs .cps_no
	phy
	lda #33
	jsr ac_chk_vb_a
	ply
	rts
.cps_no:clc
	rts

ac_stage_nlist_step:
	lda #1
ac_stage_nlist_with_lim:
	sta ac_work_lim
	jsr ac_calc_target_n0_dn
	bcs .st_chk
	rts
.st_chk:
	sta <t4                 ; target_n0
	cmp ac_st_n0
	bne .st_new
	lda ac_st_ok
	beq .st_new
.st_x0:	rts
.st_new:
	lda LOCKB
	and #$08
	bne .st_unl
	lda s2_vb_ok
	beq .st_x0
	jsr ac_chk_fine_1
	bcc .st_x0
	bra .st_go
.st_unl:lda #$FF
	sta ac_work_lim
.st_go:
	lda <t4
	cmp ac_st_n0
	bne .st_init
	lda ac_st_row
	beq .st_init
	tii ac_st_blk, ac_work_blk, 5
	bra .st_run
.st_init:
	lda <t4
	sta ac_st_n0
	stz ac_st_ok
	stz ac_st_row
	stz ac_work_row
.st_run:
	lda ac_st_bk
	sta ac_work_bk
	lda <t4
	sta ac_work_n0
	jsr ac_nlist_step
	bcc .st_sv
	lda #5
	sta ac_st_ok
.st_sv:	tii ac_work_blk, ac_st_blk, 5
.st_x:	rts

ac_calc_target_n0_dn:
	lda n0_cur
	ldx last_dx_neg
	bne .ct_l
	ldx dn
	cpx #2
	bcc .ct_no
	cmp #255
	bcs .ct_no
	inc a
	ldx #2
	sec
	rts
.ct_l:	ldx dn
	beq .ct_no
	cpx #7
	bcs .ct_no
	tay
	beq .ct_no
	dec a
	ldx #6
	sec
	rts
.ct_no:	clc
	rts

ac_chk_fine_1:
	lda #1
	.db $2C
ac_chk_fine_2:
	lda #2
	sta <t1
	lda LOCKB
	and #$08
	bne ac_cf_ok
	jsr ac_same_vb
	bcc ac_cf_no
	jsr ac_vb_rem_fine
	cmp <t1
	rts
ac_chk_vb_a:
	tay
	lda LOCKB
	and #$08
	bne ac_cf_ok
	jsr ac_same_vb
	bcc ac_cf_no
	sty <t1
	jsr ac_vb_rem
	cmp <t1
	rts
ac_cf_ok:sec
ac_cf_no:rts

ac_vb_rem_fine:
	lda #2
	.db $2C
ac_vb_rem:
	lda #0
ac_vb_rem_k:
	pha
	lda s2_vb_ok
	bne .vb_h
	jsr row_elapsed
	sta <t0
	pla
	clc
	adc #84
	sec
	sbc <t0
	bcs .vb_ok
	cla
.vb_ok:	rts
.vb_h:	jsr read_timer_7f
	sec
	sbc s2_vb_tc
	bcs .vb_m
	adc timer_per
.vb_m:	sta <t0
	pla
	pha
	clc
	adc <t0
	cmp timer_per
	bcc .vb_nw
	sbc timer_per
.vb_nw:	sta <t0
	lda SPLITN
	cmp #2
	bcs .vb_95
	lda s2_latched
	bne .vb_95
	lda FRAMES
	cmp lastrf
	beq .vb_95
	pla
	clc
	adc #110
	bra .vb_cp
.vb_95:	pla
	clc
	adc #95
.vb_cp:	cmp <t0
	beq .vb_z
	bcc .vb_z
	lda <t0
	rts
.vb_z:	cla
	rts

ac_apply_pn_bat_all:
	stz <t6
.ab_lp:	jsr ac_apply_pn_bat
	bcc .ab_lp
	rts

ac_apply_pn_bat_yield:
	lda #1
	sta <t6
	jsr ac_apply_pn_bat
	bcs .ay_ok
.ay_lp:	jsr ac_chk_fine_2
	bcc .ay_no
.ay_go:	stz <t6
	jsr ac_apply_pn_bat
	bcc .ay_lp
.ay_ok:	rts
.ay_no:	clc
	rts

ac_apply_pn_bat:
	lda #$68
	jmp call_cold2

ac_stamp_vbat:
	lda #$74
	jmp call_cold2

ac_chk_pn_key:
	cly
	ldx ac_vram_pn_ok
	beq .cpk_no
	cmp ac_vram_pn_dn
	bne .cpk_z
	lda n0_cur
	cmp ac_vram_pn_n0
	bne .cpk_z
	txa
	tay
	cmp <t4
	rts
.cpk_z:	stz ac_vram_pn_ok
.cpk_no:clc
	rts

ac_chk_ed_key:
	ldx ac_vram_ed_ok
	beq .cek_0
	cmp AC_VRAM_ED_M3+1
	bne .cek_z
	lda n0_cur
	cmp AC_VRAM_ED_M3
	bne .cek_z
	lda mvar_cur
	cmp AC_VRAM_ED_M3+2
	bne .cek_z
	lda moff_cur
	cmp AC_VRAM_ED_M3+3
	bne .cek_z
	txa
	cmp ac_ed_cnt
	rts
.cek_z:	stz ac_vram_ed_ok
.cek_0:	cla
	clc
	rts

; Return C=1 when all PN & ED slots for current dn are already uploaded in VRAM (AC_UP_SNAP == 0).
ac_chk_up_needed:
	tma #3
	pha
	lda #BK_AC
	tam #3
	lda AC_UP_SNAP
	bne .cun_no
	lda ac_np_cnt
	beq .cun_ed
	sta <t4
	lda dn
	jsr ac_chk_pn_key
	bcc .cun_no
.cun_ed:lda ac_ed_cnt
	beq .cun_ok
	lda dn
	jsr ac_chk_ed_key
	bcc .cun_no
.cun_ok:jsr ac_rec_live_cur
	sec
	bra .cun_x
.cun_no:clc
.cun_x:	pla
	tam #3
	rts

; ---------------------------------------------------------------- Mode 1 AC VRAM Upload ($4D)
cold_ac_upload_vram:
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	lda #$40
	tam #4
	jsr ac_set_p0_ctrl
	lda AC_UP_SNAP
	beq .norm_up
	stz AC_UP_SNAP
	ldx dn
	stx <t5
	lda ac_b0_shl5-1,x
	sta <t3
	lda AC_SCRATCH_M3+$E0
	beq .sn_ed
	sta <t4
	lda AC_SCRATCH_M3+$E4
	sta <t2
	stz <t6
	lda #>AC_SCRATCH_M3
	sta ac_pn_f+2
	cly
	jsr ac_pn_upload_common
	lda #>AC_NP_PID_M3
	sta ac_pn_f+2
.sn_ed:	lda AC_SCRATCH_M3+$E2
	beq .sn_dn
	sta <t4
	lda #POOLCAP
	sec
	sbc <t4
	tay
	jsr set_pool_mawr_y
	ldy <t4
	dey
.sn_elp:lda AC_SCRATCH_M3+$60,y
	clc
	adc <t3
	sta $1A02
	lda AC_SCRATCH_M3+$80,y
	adc #0
	sta $1A03
	lda AC_SCRATCH_M3+$A0,y
	adc #0
	sta $1A04
	tia $8000, VDC_DATA_L, 32
	dey
	bpl .sn_elp
.sn_dn:	lda AC_SCRATCH_M3+$E4
	ldx AC_SCRATCH_M3+$E0
	ldy AC_SCRATCH_M3+$E2
	jsr ac_rec_live_axy
	stz ac_vram_pn_ok
	stz ac_vram_ed_ok
	bra .clc_x
.norm_up:
	jsr ac_rec_live_cur
	stz <t6
	lda ac_np_cnt
	beq .do_ed
	sta <t4
	lda dn
	jsr ac_chk_pn_key
	bcs .do_ed
	jsr ac_save_pn_key
	sta <t5
	lda AC_PN_BASE_BAT
	sta <t2
	jsr ac_pn_upload_common
	sty ac_vram_pn_ok
	bcs .up_yld

.do_ed:	lda ac_ed_cnt
	beq .done
	lda dn
	jsr ac_chk_ed_key
	bcs .done
	lda dn
	jsr ac_ed_upload_common
	bcs .up_yld
.done:	lda ac_np_cnt
	sta ac_vram_pn_ok
	jsr ac_save_pn_key
	lda ac_ed_cnt
	sta ac_vram_ed_ok
	lda dn
	jsr ac_save_ed_key
.clc_x:	clc
	jmp pop43_rts
.up_yld:
	lda #2
	sta upl
	lda #1
	sta prev_used_pool
	sec
	jmp pop43_rts

ac_save_pn_key:
	lda n0_cur
	sta ac_vram_pn_n0
	lda dn
	sta ac_vram_pn_dn
	rts

ac_save_ed_key:
	sta AC_VRAM_ED_M3+1
	lda n0_cur
	sta AC_VRAM_ED_M3
	tii mvar_cur, AC_VRAM_ED_M3+2, 2
	rts

ac_rec_live_cur:
	lda AC_PN_BASE_BAT
	ldx ac_np_cnt
	ldy ac_ed_cnt
ac_rec_live_axy:
	sta ac_live_pn_b
	stx <t0
	clc
	adc <t0
	sta ac_live_pn_e
	sty <t0
	lda #POOLCAP
	sec
	sbc <t0
	sta AC_PN_BASE_ST
	rts

ac_prep_ed_up:
	lda ac_b0_shl5-1,x
	sta <t3
	lda #$40
	tam #4
	jsr ac_set_p0_ctrl
	lda #POOLCAP
	sec
	sbc ac_ed_cnt
	clc
	adc ac_vram_ed_ok
	tay
	jsr set_pool_mawr_y
	lda ac_ed_cnt
	sec
	sbc ac_vram_ed_ok
	tay
	dey
	rts

ac_ed_upload_common:
	pha
	jsr ac_save_ed_key
	plx
	jsr ac_prep_ed_up
	lda <t6
	bne .ed_lp
.ed_f:	lda AC_ED_B0_M3,y
	clc
	adc <t3
	sta $1A02
	lda AC_ED_B1_M3,y
	adc #0
	sta $1A03
	lda AC_ED_B2_M3,y
	adc #0
	sta $1A04
	tia $8000, VDC_DATA_L, 32
	dey
	bpl .ed_f
	clc
	rts
.ed_lp:	lda AC_ED_B0_M3,y
	clc
	adc <t3
	sta $1A02
	lda AC_ED_B1_M3,y
	adc #0
	sta $1A03
	lda AC_ED_B2_M3,y
	adc #0
	sta $1A04
	tia $8000, VDC_DATA_L, 32
	inc ac_vram_ed_ok
	dey
	bmi .ed_dn
	lda <t6
	beq .ed_lp
	bmi .ed_ck
	lda ac_vram_ed_ok
	and #3
	bne .ed_lp
.ed_ck:	jsr ac_ul_chk_t6
	bcs .ed_lp
	sec
	rts
.ed_dn:	clc
	rts

ac_ul_chk_t6:
	lda LOCKB
	and #$08
	bne .uc_ok
	jsr ac_same_vb
	bcc .uc_no
	phy
	lda <t6
	and #$7F
	jsr ac_vb_rem_k
	ply
	cmp #2
	bcc .uc_no
	cmp #4
	bcs .uc_ok
	smb7 <t6
.uc_ok:	sec
	rts
.uc_no:	clc
	rts

ac_pn_upload_common:
	lda <t5
	lsr a
	bcc .pn_ev_ok
	lda $6C6C
	bne .pn_ev_ok
	inc $6C6C
	lda #$89
	jsr call_cold2
.pn_ev_ok:
	lda #$40
	tam #4
	jsr ac_set_p0_ctrl
	ldx <t5
	lda ac_b0_shl5-1,x
	sta <t3
	lda ac_near_bkhi
	sta $1A04
	stz <prev_ca
	phy
	tya
	clc
	adc <t2
	tay
	jsr set_pool_mawr_y
	ply
	lda <t6
	bne ac_pn_lp
ac_pn_f:
	ldx AC_NP_PID_M3,y
	lda $7000,x
	clc
	adc <t3
	sta $1A02
	lda $7100,x
	adc #0
	sta $1A03
	tia $8000, VDC_DATA_L, 32
	iny
	cpy <t4
	bne ac_pn_f
	clc
	rts
ac_pn_lp:
	ldx AC_NP_PID_M3,y
	lda $7000,x
	clc
	adc <t3
	sta $1A02
	lda $7100,x
	adc #0
	sta $1A03
	tia $8000, VDC_DATA_L, 32
	iny
	cpy <t4
	beq .pn_dn
	lda <t6
	beq ac_pn_lp
	bmi .pn_chk
	inc <prev_ca
	lda <prev_ca
	and #3
	bne ac_pn_lp
.pn_chk:jsr ac_ul_chk_t6
	bcs ac_pn_lp
	sec
	rts
.pn_dn:	clc
	rts

; ---------------------------------------------------------------- Mode 1 AC Idle Lookahead ($44) / Stub ($41)
cold_ac_idle_rts:
	rts

cold_ac_m1_idle:
	lda dn
	beq .idle_d0
	jmp .idle_stg
.idle_d0:
	jsr ac_chk_fine_1
	bcs .id0_go
.id0_rts:
	rts
.id0_go:
	tma #3
	pha
	tma #4
	pha
	lda n0_cur
	pha
	lda mvar_cur
	pha
	ldx last_dx_neg
	beq .d0_dk
	lda n0_cur
	beq .d0_dk
	dec n0_cur
.d0_dk:	jsr ac_next_mvar
	sta mvar_cur
	lda #BK_AC
	tam #3
	jsr ac_flush_pid_pend
.d0_nllp:
	jsr ac_chk_nl_cur
	beq .d0_nlok
	jsr ac_chk_fine_2
	bcc .d0_x
	jsr ac_build_nlist_yield
	bra .d0_nllp
.d0_nlok:
	lda #2
	ldx last_dx_neg
	beq .td_s
	lda #6
.td_s:	sta ac_cur_idx
	jsr .prep_cur_idx
	php
	jsr .d0_pre_pn
	plp
	bcc .d0_x
	lda ac_vram_pn_ok
	cmp ac_np_cnt
	bcc .d0_x
.d0_ed:	lda ac_ed_cnt
	beq .d0_x
	lda ac_cur_idx
	jsr ac_chk_ed_key
	bcs .d0_x
	lda LOCKB
	and #$08
	bne .de_go
	lda prev_used_pool
	beq .de_go
	lda AC_PN_BASE_ST
	cmp #POOLCAP
	beq .de_go
	jsr ac_same_vb
	bcc .d0_x
	jsr wait_split2
.de_go:	lda #4
	sta <t6
	jsr ac_ul_chk_t6
	bcc .d0_x
	stz vram_valid
	lda ac_cur_idx
	jsr ac_ed_upload_common
.d0_x:	pla
	sta mvar_cur
	pla
	sta n0_cur
	jmp pop43_rts

.prep_cur_idx:
	lda ac_cur_idx
	jsr ac_act_match
	bcs .pci_ok
	jsr ac_apply_pn_bat_yield
	bcc .pci_ok
.d0_try_own:
	jsr ac_chk_fine_1
	bcc .pci_ok
	lda ac_cur_idx
	ldy #1
	jmp ac_run_own_dn_ay
.pci_ok:rts

.d0_pre_pn:
	lda ac_cur_idx
	jsr ac_act_match
	bcs .np_a
	lda ac_nl_pn_np
	bra .np_c
.np_a:	lda ac_np_cnt
.np_c:	sta <t4
	beq .pu_ok
	lda ac_cur_idx
	jsr ac_chk_pn_key
	bcc .pu_go
.pu_ok:	clc
	rts
.pu_go:	lda #4
	sta <t6
	lda LOCKB
	and #$08
	bne .pu_st
	jsr ac_same_vb
	bcc .pu_yld
	lda #$86
	jsr call_cold2
	bcs .pu_chk
	jsr wait_split2
.pu_chk:jsr ac_ul_chk_t6
	bcc .pu_yld
.pu_st:	stz vram_valid
	lda n0_cur
	sta ac_vram_pn_n0
	lda ac_cur_idx
	sta ac_vram_pn_dn
	sta <t5
	lda AC_PN_BASE_BAT
	sta <t2
	ldy ac_vram_pn_ok
	jsr ac_pn_upload_common
	sty ac_vram_pn_ok
	rts
.pu_yld:sec
	rts

.is_chk_end:
	lda last_dx_neg
	bne .ice_l
	lda dn
	cmp #6
	rts
.ice_l:	lda #2
	cmp dn
	rts

.idle_stg:
	jsr ac_chk_fine_2
	bcs .is_go
	rts
.is_go:	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	jsr ac_flush_pid_pend
	jsr .is_chk_end
	bcc .ck_sm_go
	jsr ac_prebuild_d0_bat
	bra .is_nl
.ck_sm_go:
	lda #6
	jsr ac_chk_vb_a
	bcc .is_nl
	lda #4
	sta ac_cur_idx
	jsr ac_chk_nl_cur
	bne .is_nl
	lda mvar_cur
	pha
	jsr ac_next_mvar
	sta mvar_cur
	jsr .prep_cur_idx
	pla
	sta mvar_cur
.is_nl:
	lda #1
	jsr ac_chk_vb_a
	bcs .is_nlg
.is_xj:	jmp .is_x
.is_nlg:jsr ac_calc_target_n0_dn
	bcc .is_xj
	sta <prev_rR
	stx ac_cur_idx
	lda dn
	and #1
	beq .is_td_ok
	lda #1
	ldx last_dx_neg
	beq .is_td_s
	lda #7
.is_td_s:
	sta ac_cur_idx
.is_td_ok:
	lda ac_nl_ok
	beq .is_fb_st
	lda ac_nl_n0
	cmp <prev_rR
	beq .is_do_sl
	cmp n0_cur
	bne .is_fb_st
	jsr .is_chk_end
	bcs .is_end_n0
.is_fb_st:
	jsr ac_stage_nlist_step
.is_sm_lp:
	jsr ac_chk_st_rr
	beq .is_x
	lda #3
	jsr ac_chk_vb_a
	bcc .is_x
.is_sm:	jsr ac_stage_st_mid
	bcs .is_sm_lp
	jsr ac_prebuild_d0_bat
	bra .is_x
.is_end_n0:
	jsr ac_stage_nlist_step
	jsr ac_chk_st_rr
	beq .is_x
	jsr ac_prebuild_d0_bat
.is_do_sl:
	lda #6
	jsr ac_chk_vb_a
	bcc .is_x
	lda n0_cur
	pha
	lda mvar_cur
	pha
	lda <prev_rR
	sta n0_cur
	jsr ac_calc_stg_mv
	sta mvar_cur
	jsr ac_chk_nl_cur
	beq .is_sl_dn
	jsr ac_build_nlist_yield
	lda ac_nl_ok
	beq .is_sl_pop
.is_sl_dn:
	jsr .prep_cur_idx
.is_sl_pop:
	jmp .d0_x
.is_x:	jmp pop43_rts

ac_act_match:
	ldx ac_act_ok
	beq .am_no
	ldx ac_odd_cnt
	beq .am_dn
	cmp ac_bat_dn
	bne .am_no
.am_dn:	lda n0_cur
	cmp ac_act_n0
	bne .am_no
	lda mvar_cur
	cmp ac_act_mvar
	bne .am_no
	lda moff_cur
	cmp ac_act_moff
	bne .am_no
	sec
	rts
.am_no:	clc
	rts

ac_same_vb:
	lda FRAMES
	cmp lastrf
	beq .sv_ok
	sec
	sbc lastrf
	cmp #1
	bne .sv_no
	lda SPLITN
	cmp #2
	bcc .sv_no
	lda s2_latched
	bne .sv_ok
	jsr set_s2_lat
.sv_ok:	sec
	rts
.sv_no:	clc
	rts

cold_m1_run_prewarm:
	lda LOCKB
	and #$08
	beq .same_ctr
	lda n0_cur
	sec
	sbc pw_n0_ctr
	bpl .ap
	eor #$FF
	inc a
.ap:	cmp #24
	bcc .same_ctr
	lda n0_cur
	sta pw_n0_ctr
	jsr clr_pw_state
.same_ctr:
	lda pw_done
	bne .px
	lda LOCKB
	and #$08
	bne .dark_pw
	lda dn
	bne .px
	lda FRAMES
	cmp lastrf
	bne .px
	jsr row_elapsed
	cmp #56
	bcs .px
	lda #12
	.db $2C
.dark_pw:
	lda #48
.call_p:sta pw_bud
	jmp cold_pw61_step
.px:	rts

cold_idlework_vb:
	lda LOCKB
	and #$08
	ora held
	bne .ix
	lda s2_vb_ok
	bne .iw_late
	lda STUB_DGEN+1
	cmp FRAMES
	bne .ix
.wvb:	cmp FRAMES
	beq .wvb
	jsr read_timer_7f
	clc
	adc #16
	cmp timer_per
	bcc .tok
	sbc timer_per
.tok:	sta s2_vb_tc
	stz s2_vb_frac
	lda FRAMES
	sta s2_last_fr
	lda #1
	sta s2_vb_ok
.ix:	rts
.iw_late:
	lda cur_mode
	beq .ix
	lda dn
	beq .ix
	bbr1 <$B1, .ix
	ldx FRAMES
	txa
	sec
	sbc lastrf
	cmp #1
	bne .ix
	stx lastrf
	stz s2_latched
	jsr adv_s2_vb
	php
	cli
.iw_w1:	bbr1 <$B1, .iw_px
	lda FRAMES
	cmp lastrf
	bne .iw_px
	jsr read_timer_7f
	sec
	sbc s2_vb_tc
	bcs .iw_m
	adc timer_per
.iw_m:	cmp #8
	bcc .iw_px
	cmp #88
	bcs .iw_w1
	jsr zp_enter
	lda <VDCREG
	pha
	jsr ac_update_dir
	jsr cold_ac_m1_idle
	pla
	sei
	sta <VDCREG
	sta VDC_SR
	jsr zp_leave
.iw_px:	plp
	rts

ac_pb_fid_all:
	tma #3
	pha
	tma #4
	pha
	stz ac_comp_buf
	jsr ac_prep_fid_nl_nr
	jsr prep_near_nm

	lda #BK_M1_BAT
	tam #4
	stz ac_work_mf
.pa_lp:	ldy ac_work_mf
	ldx $8100,y
	stx <c_mt
	jsr load_need_cm
	jsr alloc_edge_pal
	ldy ac_work_mf
	lda pal_fit_p
	sta $8300,y
	iny
	sty ac_work_mf
	cpy ac_mt_cnt
	bcc .pa_lp

	; Sub-pass B: pal_pass = 0 (Pal 2), then 1 (Pal 3)
	stz ac_work_mv
.pp_lp:	lda #BK_M1_BAT
	tam #4
	ldy ac_mt_cnt
	dey
.pp_ck:	lda $8300,y
	cmp ac_work_mv
	beq .pp_has
	dey
	bpl .pp_ck
	jmp .pp_nx

.pp_has:lda ac_work_mv
	sta pal_fit_p
	jsr ensure_near_lr_remap
	lda #BK_EDATA0
	tam #3
	clc
	jsr ed0_step            ; build even shifts 2, 4, 6 into BK_EDATA0 once for (fid, pal_pass)
	stz $7FFD
	lda #$80
	jsr call_cold2

	ldy ac_mt_cnt
.pm_lp:	dey
	sty ac_work_mf
	lda #BK_M1_BAT
	tam #4
	lda $8300,y
	cmp ac_work_mv
	bne .pm_nx
	jsr ac_chk_dict_cap
	bcs .pp_dn
	ldx $8100,y
	stx <c_mt
	lda #BK_UTIL
	tam #3
	ldy ac_work_mv
	lda bit_tab+2,y
	and $6100,x
	bne .sk_rm
	txa
	jsr ensure_mid_remap
.sk_rm:	jsr ed0_hit
	lda ac_slot_cur
	bne .rj_go
	lda ac_dict_cnt_l
	cmp #<973
	bne .rj_go
	lda ac_dict_cnt_h
	cmp #>973
	bne .rj_go
	lda #$1E
	ldy #$80
	clx
	jsr ac_p0_set_24
.rj_go:	jsr $8300
	ldx ac_dict_cnt_l
	lda ac_dict_cnt_h
	ora #$20
	jsr ac_wr_p1_lut
	inc ac_dict_cnt_l
	bne .pm_nx
	inc ac_dict_cnt_h
.pm_nx:	ldy ac_work_mf
	bne .pm_lp

.pp_nx:	lda ac_work_mv
	bne .pp_dn
	inc ac_work_mv
	jmp .pp_lp
.pp_dn:	jmp pop43_rts
bank1_end:

	.bank 2
	.org $C000
	jmp m0_run_lookahead
	jmp ac_m0_try_restore
	jmp ac_m0_bake_all
	jmp ac_m1_try_restore
	jmp ac_init_room
	.db "ILB7CC01"
	jmp ac_ws8_write_tag
	jmp m0_pre_upload
	jmp ac_m0_bat_restore
	jmp ac_m0_ph0_restore
	jmp m0_row_idle
	jmp cold_ac_detect
	jmp m1_build_pid_tables
	jmp sh_init
	jmp m1_build_cell_pid
	jmp b2_build_midbat_moff
	jmp m0_build_edatas
	jmp m0_build_ph0_mid
	jmp b2_reset_edge_cache
	jmp b2_init_m1_pools
	jmp b2_init_m0_pools
	jmp b2_reset_cache_state
	jmp b2_setup_vars
	jmp b2_hookin
	jmp b2_hookout
	jmp ac_xfer_8k_t0
	jmp b2_build_dn0_runs
	jmp b2_clear_stamps
	jmp b2_build_m0_ph0
	jmp b2_nlist_step
	jmp b2_build_col_pack
	jmp b2_pw59_step
	jmp b2_refresh_fr_mv
	jmp b2_apply_pn_bat
	jmp b2_pal_sync
	jmp b2_copy_prop
	jmp b2_blast_dn0_near
	jmp b2_stamp_vbat
	jmp b2_chk_vbat
	jmp b2_finish_ownrows
	jmp b2_stage_st_mid
	jmp b2_gen_jit_ed0
	jmp b2_run_jit_ed0
	jmp b2_d0_pre_split2
	jmp b2_fill_odd_np

m0_build_ph0_mid:
	tma #3
	pha
	tma #4
	pha
	lda #BK_M0HI
	tam #3
	lda #BK_EDATA1
	tam #4
	stz <t4
	lda #$88
	sta .wlo+2
	lda #$8C
	sta .whi+2
.mv:	stz <row_idx
.rl:	ldx <row_idx
	txa
	ora #$60
	sta .rdm+2
	jsr mul32_x
	sta <t5                 ; row * 32
	cly
.cl:	tya
	ora <t4
	tax
.rdm:	lda $6000,x
	sta <t0
	beq .cw
	clc
	adc mbase_lo
	sta <t0
	lda m0_whi
	adc #0
.cw:	pha
	tya
	ora <t5
	tax
	pla
.whi:	sta $8C00,x
	lda <t0
.wlo:	sta $8800,x
	iny
	cpy #32
	bne .cl
	inc <row_idx
	bbr3 <row_idx, .rl
	inc .wlo+2
	inc .whi+2
	lda <t4
	clc
	adc #$20
	sta <t4
	bpl .mv
	jmp pop43_rts

m0_build_edatas:
	tma #3
	pha
	tma #4
	pha
	stz <t2
	lda #$80
	sta <t3
	stz <row_idx
.row_lp:
	lda #BK_SCRATCH1
	tam #3
	lda #BK_NPAL
	tam #4
	lda <row_idx
	ora #$70
	sta .tii_r+2
.tii_r:	tii $7000, $9F00, 256

	lda #BK_NPAL
	tam #3
	lda #BK_EDATA2
	tam #4
	stz <t4
	cly
.col_lp:ldx <t4
	lda $7F00,x
	tax
	lda $7300,x
	sta [t2],y
	iny
	lda $7400,x
	sta [t2],y
	iny
	bne .nc
	inc <t3
.nc:	inc <t4
	bne .col_lp

	lda <row_idx
	cmp #8
	bcs .skip_nt
	ora #$90
	sta .wnt+2
	lda #BK_EDATA1
	tam #4
	clx
.nt_lp:	ldy $7F00,x
	lda $7500,y
	and #$80
.wnt:	sta $9000,x
	inx
	bne .nt_lp
.skip_nt:
	inc <row_idx
	bbr4 <row_idx, .row_lp

	lda #1
	sta m0_edata_ok
	jmp pop43_rts

b2_build_midbat_moff:
	tma #3
	pha
	tma #4
	pha
	lda moff_cur
	sta m1_cached_moff
	lda #BK_M0HI
	tam #3
	clx
	cly
.mf:	txa
	clc
	adc m1_cached_moff
	and #$1F
	sta $7F20,x
	sta $7E00,y             ; moff_tab_dbl even row (col*2)
	sta $7E80,y             ; moff_tab_dbl odd row (col*2 | $80)
	iny
	iny
	inx
	cpx #33
	bne .mf

	lda m1_cached_moff
	ldy #33
	ldx cur_ac
	beq .do_b
	ldx m1_cache_ok
	bne .done_mb
	cla
	ldy #64
.do_b:	sta .mo_a+1
	sty .mo_c+1
	lda #BK_SCRATCH1
	tam #4
	stz <t2
	lda #$80
	sta <t3
	stz <t5
.mv_lp:	stz <row_idx
.rw_lp:	lda <row_idx
	ora #$60
	sta .rm+2
	stz <t4
	cly
.cl_lp:	lda <t4
	clc
.mo_a:	adc #0
	and #$1F
	ora <t5
	tax
.rm:	lda $6000,x
	clc
	adc mbase_lo
	sta [t2],y
	iny
	lda m0_whi
	adc #0
	sta [t2],y
	iny
	inc <t4
	lda <t4
.mo_c:	cmp #33
	bne .cl_lp
	clc
	lda <t2
	adc #128
	sta <t2
	bcc .r_nx
	inc <t3
.r_nx:	inc <row_idx
	lda <row_idx
	cmp #16
	bne .rw_lp
	lda <t5
	clc
	adc #$20
	sta <t5
	bpl .mv_lp
	lda #1
	sta m1_cache_ok
.done_mb:
	jmp pop43_rts

m1_build_cell_pid:
	lda #BK_ETAGS
	tam #4
	lda #$FF
	clx
.zh:	sta $9600,x             ; tmp_head = $FF
	inx
	bne .zh

	stz m1_max_col
	stz <row_idx
.rlp:	lda #BK_SCRATCH1
	tam #3
	lda <row_idx
	ora #$70
	sta .ti_r+2
	clx
.ti_r:	lda $7000,x
	sta $9A00,x
	inx
	bne .ti_r

	lda #BK_EDATA2
	tam #3
	lda <row_idx
	ora #$60
	sta .wp+2

	stz <t5
	ldy $9A00
	lda $9D00,y
	sta <c_nR
	clx
.clp:	lda <c_nR
	sta <c_nL
	cpx #255
	beq .c255
	ldy $9A01,x
	lda $9D00,y
	sta <c_nR
.c255:	and <c_nL
	bpl .has_p
.emp_c:	lda #$FF
	bra .wr_c
.has_p:	lda #1
	sta <t5
	cpx m1_max_col
	bcc .mc_ok
	stx m1_max_col
.mc_ok:	; Lookup/alloc (c_nL, c_nR) in tmp hash
	lda <c_nL
	asl a
	eor <c_nR
	tay
	lda $9600,y
.hlp:	cmp #$FF
	beq .hnew
	sta <t4
	phx
	ldx <t4
	lda $9700,x
	cmp <c_nL
	bne .hnx
	lda $9800,x
	cmp <c_nR
	beq .hhit
.hnx:	lda $9900,x
	plx
	bra .hlp
.hhit:	plx
	lda <t4
	bra .wr_c
.hnew:	lda pair_cnt
	cmp #$C4
	bcc .hal
	lda #$FF
	bra .wr_c
.hal:	inc pair_cnt
	phx
	tax
	lda <c_nL
	sta $9700,x
	sta $7E00,x
	lda <c_nR
	sta $9800,x
	sta $7F00,x
	lda $9600,y
	sta $9900,x
	txa
	sta $9600,y
	plx
.wr_c:
.wp:	sta $6000,x
	inx
	beq .clp_dn
	jmp .clp
.clp_dn:
	lda #BK_UTIL
	tam #3
	ldy <row_idx
	lda <t5
	sta $60C0,y
	iny
	sty <row_idx
	cpy #16
	beq .s_dn
	jmp .rlp
.s_dn:	lda m1_max_col
	sec
	sbc #29
	bcs .mx_ok
	lda #1
.mx_ok:	sta m1_max_col
	lda #BK_M0HI
	tam #4
	tii $60C0, $9F10, 16
	lda #BK_ETAGS
	tam #4
	clx
.lut_e:	jsr mul32_x
	sta $9600,x
	lda <t8
	ora #$80
	sta $9700,x
	inx
	bne .lut_e
	clx
.pnc_lp:cpx pair_cnt
	bcs .pnc_dn
	ldy #$9E
	jsr .pnc_en
	ldy #$9F
	jsr .pnc_en
	inx
	bra .pnc_lp
.pnc_dn:rts
.pnc_en:lda #BK_EDATA2
	tam #4
	sty .pnc_r+2
.pnc_r:	lda $9E00,x
	bmi .pnc_dn
	sta <t6
	phx
	lda #$56
	jsr call_cold
	plx
	rts

sh_init:
	tma #4
	pha
	lda #BK_UTIL
	tam #4
	cly
.sy:	tya
	stz <t1
	ldx #$82
.sd:	stx .shl+2
	inx
	stx .shr+2
	inx
	asl a
	rol <t1
.shl:	sta $8200,y
	pha
	lda <t1
.shr:	sta $8300,y
	pla
	cpx #$90
	bcc .sd
	iny
	bne .sy
	pla
	tam #4
	rts


m1_build_pid_tables:
	lda #1
	sta dn
.dn_lp:	lda dn
	asl a
	ora #$60
	sta .slo+2
	inc a
	sta .sro+2

	lda dn
	dec a
	clc
	adc #$90
	sta .wnca+2
	adc #7
	sta .wnpid+2

	cly
.p_lp:	cpy pair_cnt
	bcs .dn_nx
	lda #BK_EDATA2
	tam #4
	lda $9E00,y
	sta <c_nL
	lda $9F00,y
	sta <c_nR

	lda #BK_ETAGS
	tam #4
	lda #BK_UTIL
	tam #3
	cla
	jsr .sh_pair
	bne .has_co
	lda #$FF
	tax
	bra .wr_t
.has_co:
	lda #$80
	jsr .sh_pair
	eor #$FF
	ldx #$FE
.wr_t:	pha
	lda #BK_EDATA2
	tam #4
	pla
.wnca:	sta $9000,y
	txa
.wnpid:	sta $9700,y
	iny
	bra .p_lp

.dn_nx:	inc dn
	lda dn
	cmp #8
	bne .dn_lp
	rts
.sh_pair:
	sta .sp_l+1
	sta .sp_r+1
	cla
	ldx <c_nL
	bmi .co_l
.sp_l:	lda $9E00,x
	tax
.slo:	lda $6000,x
.co_l:	sta <t0
	cla
	ldx <c_nR
	bmi .co_r
.sp_r:	lda $9E00,x
	tax
.sro:	lda $6100,x
.co_r:	ora <t0
	rts

cold_ac_detect:
	lda ac_chk
	bne .done
	lda #1
	sta ac_chk
	stz ac_ok
	lda $1AFF
	cmp #$51
	bne .done
	lda #$A5
	sta $1A02
	cmp $1A02
	bne .done
	lda #1
	sta ac_ok
.done:	rts

m0_row_idle:
	lda pw_done
	bpl .mri_x
	lda ph59
	beq .mri_x
	tax
	lda last_dx_neg
	bne .mri_l
	lda cur_ac
	bne .mri_ac_r
	lda mri_scd_rtbl-1,x
	bra .mri_go
.mri_ac_r:
	lda mri_rtbl-1,x
	bra .mri_go
.mri_l:	lda mri_ltbl-1,x
.mri_go:beq .mri_x
.mri_lim:
	tax
	lda row_vlim
	pha
	lda row_vlim_hi
	pha
	stx row_vlim
	inx
	inx
	stx row_vlim_hi
	jsr m0_run_lookahead
	pla
	sta row_vlim_hi
	pla
	sta row_vlim
.mri_x:	rts
mri_ltbl:     .db 22, 26, 28, 24, 0, 26, 28
mri_rtbl:     .db 28, 26, 24, 0, 26, 26, 0
mri_scd_rtbl: .db 22, 20, 16, 0, 20, 16, 0

m0_run_lookahead:
	; Pre-build ph=0 BAT across last 3 frames before ph=0 (right: ph=3,2,1; left: ph=5,6,7)
	lda ph59
	bne .p0_nz
	rts
.p0_nz:	ldx last_dx_neg
	bne .ck_l_p0
	cmp #4
	bcc .p0_r
	jmp m0_rla_norm
.p0_r:
	jsr ac_mvar_ahead
	sta <t3
	lda n0_cur
	inc a
	bra .p0_ck
.ck_l_p0:
	cmp #5
	bcc m0_rla_norm
	lda #8
	sbc ph59
	jsr ac_mvar_ahead
	sta <t3
	lda n0_cur
.p0_ck:	sta <t1
	lda m0_59
	inc a
	and #$1F
	sta <t2
	lda ph0_ok
	beq .p0_try
	lda <t1
	cmp ph0_n0
	bne .p0_try
	lda <t2
	cmp ph0_m0
	bne .p0_try
	lda <t3
	cmp ph0_mvar
	beq m0_rla_norm
.p0_try:jsr m0_chk_tw4
	bcs m0_rla_ret
.p0_go:	lda #$FF
	sta ph0_stop
	lda n0_cur
	pha
	lda m0_59
	pha
	lda mvar_cur
	pha
	lda <t1
	sta n0_cur
	lda <t2
	sta m0_59
	lda <t3
	sta mvar_cur
	jsr build_m0_ph0
	pla
	sta mvar_cur
	pla
	sta m0_59
	pla
	sta n0_cur
	lda ph0_ok
	bne m0_rla_norm
m0_rla_ret:
	rts
m0_rla_norm:
	lda ph59
	jsr m0_in_grp_mv
	beq m0_rla_grp
	sta <t2
	lda n0_cur
	bra m0_rs_cm0
m0_rla_grp:
	lda ph59
	cmp #5
	bcc .grp_b
	ldx last_dx_neg
	bne .ga_l
	sbc #4
	jsr ac_mvar_ahead
	sta <t2
	lda n0_cur
	inc a
	sta <t0
	lda m0_59
	inc a
	bra m0_rs_m
.ga_l:
	lda #9
	sbc ph59
	jsr ac_mvar_ahead
	sta <t2
	lda n0_cur
	dec a
	bra m0_rs_cm0
.grp_b:	ldx last_dx_neg
	beq .gb_r
	lda dn
	cmp #7
	beq m0_rla_ret
	lsr a
	inc a
	jsr ac_mvar_ahead
	sta <t2
	lda n0_cur
	dec a
	sta <t0
	lda m0_59
	dec a
	bra m0_rs_m
.gb_r:
	inc a
	jsr ac_mvar_ahead
	sta <t2
	lda n0_cur
	inc a
m0_rs_cm0:
	sta <t0
	lda m0_59
m0_rs_m:and #$1F
	sta <t1
m0_prep_b:
	jsr m0_chk_ab
	bmi .go
	jmp .pb_tw
.go:	lda #$60
	ldx m0_sl_src
	beq .dst_ok
	cla
.dst_ok:sta m0_tgt_dst
	lda n0_cur
	pha
	lda m0_59
	pha
	lda mvar_cur
	pha
	lda <t0
	sta n0_cur
	lda <t1
	sta m0_59
	lda <t2
	sta mvar_cur
	lda m0_bat_pre_ok
	beq .chk_part
	lda #8
	jsr m0_chk_ela
	bcs .out
	lda m0_tgt_dst
	sta m0_nz_dst
	jsr ac_m0_bat_restore
	stz m0_nz_dst
	bcs .out
.chk_part:
	; Resume partial stage in inactive buffer if (t0, t1, t2) and dst match
	lda m0_b_row
	bmi .tw_chk
	lda m0_p_dst
	cmp m0_tgt_dst
	bne .tw_chk
	ldx #2
.ckp:	lda <t0,x
	cmp m0_p_n0,x
	bne .tw_chk
	dex
	bpl .ckp
	lda #2
	bra .run_b
.tw_chk:lda m0_tw_b_n0
	cmp n0_cur
	bne .do_tw
	lda m0_tw_dst
	cmp m0_tgt_dst
	beq .do_p1_r
.do_tw:	jsr m0_chk_tw4
	bcs .out
	lda m0_tgt_dst
	jsr m0_copy_top_dst
.do_p1_r:
	lda #1
	sta m0_skip_tw
.run_b:	sta m0_part
	lda #$FF
	sta m0_stop_row
	lda m0_tgt_dst
	sta m0_nz_dst
	jsr build_m0_nz
	stz m0_nz_dst
	stz m0_skip_tw
.out:	pla
	sta mvar_cur
	pla
	sta m0_59
	pla
	sta n0_cur
	lda m0_b_row
	bpl .pb_x
.pb_tw:
	lda cur_ac
	bne .pb_x
	lda last_dx_neg
	beq .pb_x
	lda ph59
	cmp #3
	bne .pb_x
	lda m0_blast_bk
	cmp #BK_EDATA1
	beq .pb_x
	jsr m0_chk_tw4
	bcs .pb_x
	jsr b2_snap_sl
	lda m0_sl_src
	eor #1
	sta m0_sl_src
	jmp m0_rla_grp
.pb_x:	rts
m0_chk_tw4:
	lda #4
m0_chk_ela:
	sta <t4
	jsr row_elapsed
	clc
	adc <t4
	cmp row_vlim_hi
	rts
b2_snap_sl:
	tma #3
	pha
	tma #4
	pha
	lda m0_blast_bk
	tam #3
	lda #BK_EDATA1
	tam #4
	sta m0_blast_bk
	clx
.cp_sl:	lda SL_AHI_M3,x
	sta $9900,x
	lda SL_ALO_M3,x
	sta $9A00,x
	inx
	cpx #POOLCAP
	bne .cp_sl
	jmp pop43_rts

; Moved m0_copy_top_dst to Bank 0 ($7E) before bank0_end.

m0_pre_upload:
	tma #3
	pha
	tma #4
	pha
	lda m0_blast_bk
	tam #3
	stz <t4
	lda cur_ac
	beq .go_2s
	lda pred_ph_v
	asl a
	asl a
	asl a
	asl a
	asl a
	sta <t6
	lda #$40
	tam #4
	jsr ac_set_p0_ctrl
.go_2s:	ldy pre_s0_dn
	lda slots0
	sta <t5
	lda m0_bk_lo
	ldx #$80
	jsr .up_seg
	sty pre_s0_dn
	cpy <t5
	bne .calc_pv
	ldy pre_s1_dn
	lda #POOLCAP
	sta <t5
	lda m0_bk_hi
	ldx m0_ahi_off
	jsr .up_seg
	sty pre_s1_dn
.calc_pv:
	sec
	lda #POOLCAP
	sbc pre_s1_dn
	clc
	adc slots0
	sec
	sbc pre_s0_dn
	lsr a
	lsr a
	sec
	sbc #2
	bcs .pv_ok
	cla
.pv_ok:	inc a
	sta pre_valid
.dn:	jmp pop43_rts
.up_seg:cpy <t5
	bcs .uab
	stx <t2
	ldx cur_ac
	bne .up_mwr
	tam #4
.up_mwr:jsr set_pool_mawr_y
.ulp:	jsr .u_chk
	bcs .uab
	ldx cur_ac
	beq .ul
	lda <t6
	sta $1A02
	lda SL_K0_M3,y
	sta $1A03
	lda SL_MISS_M3,y
	asl a
	lda #$08
	adc #0
	sta $1A04
	tia $8000, VDC_DATA_L, 32
	bra .unx
.ul:	lda SL_ALO_M3,y
	sta .ut0+1
	lda SL_AHI_M3,y
	ora <t2
	sta .ut0+2
.ut0:	tia $8000, VDC_DATA_L, 32
.unx:	iny
	cpy <t5
	bne .ulp
.uab:	rts
.u_chk:	lda <t4
	bit #$03
	bne .u_ok
	lda FRAMES
	cmp lastrf
	bne .u_no
	lda s2_vb_ok
	beq .u_no
	jsr read_timer_7f
	sec
	sbc s2_vb_tc
	bcs .u_m
	adc timer_per
.u_m:	sec
	sbc #7
	cmp #81
	bcs .u_ret
.u_ok:	inc <t4
	clc
.u_ret:	rts
.u_no:	sec
	rts


ac_bank_to_card:
	cly
	bra ac_bc_xfer
ac_card_to_bank:
	ldy #1
ac_bc_xfer:
	sta .b2c+2
	sta .c2b+4
	stz .b2c+1
	stz .c2b+3
	tma #4
	pha
	lda <t0
	tam #4
.lp:	tya
	bne .c2b
.b2c:	tia $8000, $1A00, 32
	bra .nx
.c2b:	tai $1A00, $8000, 32
.nx:	lda .b2c+1
	clc
	adc #32
	sta .b2c+1
	sta .c2b+3
	bcc .nc
	inc .b2c+2
	inc .c2b+4
.nc:	dex
	bne .lp
	pla
	tam #4
	rts


; ---------------------------------------------------------------- Mode 0 AC Tag/Prebake
ac_m0_tag_ref: .db "Y3M0"
ac_m0_bt_ref:  .db "M0BT"

ac_m0_try_restore:
	jsr ac_seek_09e0
	clx
.cm:	lda $1A00
	cmp ac_m0_tag_ref,x
	bne .miss
	inx
	cpx #4
	bne .cm
	clx
.ck:	lda $1A00
	cmp cur_propl,x
	bne .miss
	inx
	cpx #6
	bne .ck
	tai $1A00, $2000 + t0, 4
	jsr ac_seek_cwf0
	clx
.cbt:	lda $1A00
	cmp ac_m0_bt_ref,x
	bne .miss
	inx
	cpx #4
	bne .cbt
	tii $2000 + t0, m0_cnt_lo, 2
	tii $2000 + t0, pw_pid_l, 2
	lda <t2
	sta m0_edata_ok
	lda <t3
	sta pw_done
	lda #$0F
	sta pw_mvar_m
	jsr b2_clr_near60
	stz <t1
	jsr ac_m0_xfer3
	lda #1
	sta m0_bat_pre_ok
	inc ws8_cache_hit
	bne .ok
	inc ws8_cache_hit+1
.ok:	sec
	rts
.miss:	clc
	rts

ac_m0_bks: .db BK_EDATA2, BK_EDATA1, BK_NPAL
ac_m0_xfer3:
	lda #$09
	ldy #$80
	clx
	jsr ac_p0_set_24
	clx
.lp:	phx
	lda ac_m0_bks,x
	jsr ac_xfer_8k_a
	plx
	inx
	cpx #3
	bne .lp
	rts

ac_m0_bat_copy:
	stz <t3
.rlp:	lda <t3
	lsr a
	php
	clc
	adc <t2
	jsr ac_m0_set_pg
	plp
	cla
	ror a
	tay
	lda #2
	sta <t4
	ldx #2
	jsr ac_m0_io_lp
	inc <t3
	bbr3 <t3, .rlp
	rts

ac_m0_sl_copy:
	lda #$7E
	jsr .one
	lda #$7D
.one:	jsr ac_m0_set_pg
	cly
	lda #14
	sta <t4
	ldx #4
ac_m0_io_lp:
	lda #32
.lp:	jsr ac_m0_chunk_io
	tya
	clc
	adc #32
	tay
	lda #32
	dex
	bmi .done
	bne .lp
	lda <t4
	bra .lp
.done:	rts

ac_m0_set_pg:
	sta mc_tc+2
	sta mc_fc+4
	rts
ac_m0_chunk_io:
	sta mc_tc+5
	sta mc_fc+5
	sty mc_tc+1
	sty mc_fc+3
	lda <t1
	bne mc_fr
mc_tc:	tia $7000, $1A00, 32
	rts
mc_fr:
mc_fc:	tai $1A00, $7000, 32
	rts

ac_m0_bt_addr:
	lda n0_cur
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #$18
	sta <t4
	lda n0_cur
	asl a
	asl a
	asl a
	asl a
	sta <t0
	lda mvar_cur
	lsr a
	lsr a
	lsr a
	ora <t0
	sta <t5
	rts

ac_m0_p0_addr:
	lda n0_cur
	and #$FE
	asl a
	sta <t0
	lda mvar_cur
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	ora <t0
	sta <t5
	stz <t4
	asl a
	rol <t4
	clc
	adc <t5
	sta <t5
	lda <t4
	adc #$0A
	sta <t4
	lda <t5
	rts

ac_m0_bat_restore:
	lda n0_cur
	bmi .miss
	jsr ac_m0_bt_addr
	clc
	adc #3
	tay
	lda <t4
	ldx #$2C
	jsr ac_p0_set_24
	lda #'B'
	ldx #'T'
	jsr ac_m0_chk_hdr
	bne .miss
	tai $1A00, $2000 + t6, 3
	lda $1A00
	cmp #1
	beq .go
.miss:	clc
	rts
.go:	lda #BK_UTIL
	ldx m0_nz_dst
	beq .bks
	lda #BK_M0_CB
.bks:	ldx #1
	ldy #$70
	jsr ac_m0_p0_bat_io
	lda #$FF
	sta m0_b_row
	sta m0_tw_b_n0
	stz m0_part
	clx
	cly
	lda m0_nz_dst
	beq .sv_a
	ldx #6
	iny
.sv_a:	lda #1
	sta m0_nz_ok,y
	lda n0_cur
	sta m0_nz_n0,x
	lda m0_59
	sta m0_nz_n0+1,x
	lda mvar_cur
	sta m0_nz_n0+2,x
	txa
	tay
	clx
.sv3:	lda <t6,x
	sta m0_nz_n0+3,y
	iny
	inx
	cpx #3
	bne .sv3
	sec
	rts

ac_m0_p0_bat_io:
	pha
	stx <t1
	sty <t2
	lda <t4
	ldy <t5
	clx
	jsr ac_p0_set_24
	tma #3
	plx
	pha
	txa
	tam #3
	jsr ac_m0_bat_copy
	lda <t2
	cmp #$70
	bne .pio_x
	jsr ac_m0_sl_copy
.pio_x:	pla
	tam #3
	rts

ac_m0_ph0_restore:
	lda n0_cur
	bmi .miss
	lsr a
	bcs .miss
	jsr ac_m0_p0_addr
	clc
	adc #2
	tay
	lda <t4
	adc #0
	ldx #$10
	jsr ac_p0_set_24
	lda #'P'
	ldx #'0'
	jsr ac_m0_chk_hdr
	bne .miss
	lda $1A00
	cmp #1
	beq .go
.miss:	clc
	rts
.go:	lda #BK_EDATA1
	ldx #1
	ldy #$60
	jsr ac_m0_p0_bat_io
	lda #1
	sta ph0_ok
	jsr b2_save_ph0
	sec
	rts
b2_save_ph0:
	lda #$FF
	sta ph0_row
	lda m0_59
	sta ph0_m0
	tii n0_cur, ph0_n0, 2
	rts
ac_m0_chk_hdr:
	cmp $1A00
	bne .mh_x
	cpx $1A00
	bne .mh_x
	lda $1A00
	cmp n0_cur
	bne .mh_x
	lda $1A00
	cmp m0_59
	bne .mh_x
	lda $1A00
	cmp mvar_cur
.mh_x:	rts

b2_cmp_m0_cnt:
	lda pw_pid_h
	cmp m0_cnt_hi
	bne .x
	lda pw_pid_l
	cmp m0_cnt_lo
.x:	rts

ac_m0_bake_all:
	lda ph59
	pha
	stz pw_pid_l
	stz pw_pid_h
.lp:	jsr b2_cmp_m0_cnt
	bcs .done_bk
.go:	tii pw_pid_l, $2000 + t4, 2
	jsr fetch_m0_keys
	cmp #$7F
	beq .nx
	lda pw_pid_h
	clc
	adc #$08
	ldy pw_pid_l
	ldx #$20
	jsr ac_p0_set_24
	lda #1
	sta ph59
.ph_lp:	lda #BK_M1_BAT
	sta <t6
	stz <t7
	lda #$80
	sta <t8
	jsr build_slot59_raw
	tma #4
	pha
	lda #BK_M1_BAT
	tam #4
	tia $8000, $1A00, 32
	pla
	tam #4
	inc ph59
	lda ph59
	cmp #8
	bne .ph_lp
.nx:	inc pw_pid_l
	bne .lp
	inc pw_pid_h
	bra .lp
.done_bk:
	pla
	sta ph59
	lda #$80
	sta pw_done
	lda #1
	sta <t1
	jsr ac_m0_xfer3
	jsr ac_seek_09e0
	tia ac_m0_tag_ref, $1A00, 4
	tia cur_propl, $1A00, 6
	tia m0_cnt_lo, $1A00, 2
	lda m0_edata_ok
	sta $1A00
	lda #$80
	sta $1A00
	lda #$08
	jsr ac_seek_a83
	stz $1A00
	lda #$18
	jsr ac_seek_a83
	stz $1A00

	lda n0_cur
	pha
	lda m0_59
	pha
	lda mvar_cur
	pha
	stz m0_bat_pre_ok
	stz n0_cur
.bn0:	lda n0_cur
	lsr a
	adc #$FE
	and #$1F
	sta m0_59
	stz mvar_cur
.bmv:	lda #8
	sta m0_stop_row
	stz m0_nz_dst
	stz m0_skip_tw
	stz m0_part
	lda #$FF
	sta m0_b_row
	sta m0_tw_b_n0
	jsr build_m0_nz
	jsr ac_m0_bt_addr
	lda #BK_UTIL
	clx
	ldy #$70
	jsr ac_m0_p0_bat_io
	lda #'B'
	ldx #'T'
	jsr ac_m0_wr_hdr
	tia m0_nz_s0, $1A00, 3
	lda #1
	sta $1A00
	jsr ac_adv_mv
	bpl .bmv
	inc n0_cur
	bmi .bn0_dn
	jmp .bn0
.bn0_dn:

	stz n0_cur
.pn0:	lda n0_cur
	lsr a
	dec a
	and #$1F
	sta m0_59
	stz mvar_cur
.pmv:	lda #8
	sta ph0_stop
	lda #$FF
	sta ph0_row
	jsr build_m0_ph0
	jsr ac_m0_p0_addr
	lda #BK_EDATA1
	clx
	ldy #$60
	jsr ac_m0_p0_bat_io
	lda #'P'
	ldx #'0'
	jsr ac_m0_wr_hdr
	lda #1
	sta $1A00
	jsr ac_adv_mv
	bpl .pmv
	inc n0_cur
	inc n0_cur
	bpl .pn0
.pn0_dn:
	jsr ac_seek_cwf0
	tia ac_m0_bt_ref, $1A00, 4

	pla
	sta mvar_cur
	pla
	sta m0_59
	pla
	sta n0_cur
	jsr b2_full_rst
	lda #1
	sta m0_bat_pre_ok
	rts
ac_m0_wr_hdr:
	sta $1A00
	stx $1A00
	lda n0_cur
	sta $1A00
	lda m0_59
	sta $1A00
	lda mvar_cur
	sta $1A00
	rts

; ---------------------------------------------------------------- Mode 1 Disjoint 2-Slot WS8 Tag & Snap
ac_slot_lut:  .db $08, $18
ac_slot_near: .db $09, $19
ac_m1_tag_ref:.db "Y3M1"

ac_set_slot_bases:
	tax
	lda ac_slot_lut,x
	sta ac_lut_bkhi
	lda ac_slot_near,x
	sta ac_near_bkhi
	lda #<1411
	sta ac_edge_max_l
	lda #>1411
	sta ac_edge_max_h
	rts

ac_chk_slot_tag:
	lda ac_slot_lut,x
	jsr ac_seek_a83
	clx
.cm:	lda $1A00
	cmp ac_m1_tag_ref,x
	bne .no
	inx
	cpx #4
	bne .cm
	lda $1A00
	cmp eng_sc
	bne .no
	lda $1A00
	cmp cur_propl
	bne .no
	lda $1A00
	cmp cur_proph
	bne .no
	sec
	rts
.no:	clc
	rts

ac_m1_try_restore:
	clx
	jsr ac_chk_slot_tag
	bcc .try_b
	cla
	bra .hit
.try_b:	ldx #1
	jsr ac_chk_slot_tag
	bcs .hit_b
	lda ac_slot_lru
	jsr .set_sl
	clc
	rts
.hit_b:	lda #1
.hit:	jsr .set_sl
.rd_meta:
	jsr ac_set_p1_ctrl

	; Read metadata + pal2/pal3/remap (already positioned at tag + 7)
	tai $1A00, ac_ws8_v6, 6
	clx
.rpal:	lda $1A00
	sta pal2_n,x
	inx
	cpx #138
	bne .rpal

	; Restore BK_EDATA2, BK_UTIL, and BK_AC (AC_FRINGE_ID_M3) from Slot A/B
	tma #3
	pha
	tma #4
	pha
	stz <t1
	jsr ac_ws8_xfer_banks

	jsr ac_build_bat_near0
	stz m1_cache_ok
	jsr b2_build_midbat_moff
	jsr ac_sync_ac_tables
	jsr b2_clr_ac_flags

	lda #1
	sta m1_cache_ok
	sta ac_lazy_pal_ok
	sta ac_eh_stamp
	jsr b2_pal_sync
	inc ws8_cache_hit
	bne .hx
	inc ws8_cache_hit+1
.hx:	sec
	jmp pop43_rts
.set_sl:sta ac_slot_cur
	eor #1
	sta ac_slot_lru
	eor #1
	jmp ac_set_slot_bases

ac_seek_a83:
	ldy #$83
	clx
	jmp ac_p0_set_24

ac_ws8_write_tag:
	lda ac_lut_bkhi
	jsr ac_seek_a83
	tia ac_m1_tag_ref, $1A00, 4
	lda eng_sc
	sta $1A00
	tia cur_propl, $1A00, 2
	tia ac_ws8_v6, $1A00, 6
	clx
.wpal:	lda pal2_n,x
	sta $1A00
	inx
	cpx #138
	bne .wpal
	rts

ac_ws8_save:
	tma #3
	pha
	tma #4
	pha
	lda #1
	sta <t1
	jsr ac_ws8_xfer_banks
	jsr ac_ws8_write_tag
	jmp pop43_rts

ac_ws8_xfer_banks:
	lda ac_lut_bkhi
	ldy #$40
	clx
	jsr ac_p0_set_24
	lda #BK_EDATA2
	jsr ac_xfer_8k_a
	lda #BK_UTIL
	jsr ac_xfer_8k_a
	lda #BK_AC
	sta <t0
	ldx #16
	lda #$80
	bra ac_wx_one
ac_xfer_8k_a:
	sta <t0
ac_xfer_8k_t0:
	clx
	lda #$80
ac_wx_one:
	ldy <t1
	bne .wx_sv
	jmp ac_card_to_bank
.wx_sv:	jmp ac_bank_to_card

ac_sync_ac_tables:
	lda #BK_AC
	tam #3
	lda #BK_UTIL
	tam #4
	tii $80C0, AC_ROW_HAS_M3, 16
	stz <t0
	stz <t1
	clx
.clr_rt:lda <t0
	sta $7000,x
	clc
	adc #$E0
	sta <t0
	lda <t1
	sta $7100,x
	adc #0
	sta <t1
	lda $9F00,x
	sta $6D00,x
	stz AC_NP_STAMP_M3,x
	stz AC_EH_STAMP_M3,x
	inx
	bne .clr_rt
	ldx #43
.cvbt:	stz AC_VBAT_M3-4,x
	dex
	bpl .cvbt
	stz $6C6C
	lda #POOLCAP
	sta AC_PN_BASE_ST
	lda m1_max_col
	clc
	adc #32
	bcc .rm_ok
	lda #$FF
.rm_ok:	sta AC_BG_RMAX_M3
	lda #BK_M0HI
	tam #4
	stz .mo_d+1
	lda #$78
	sta .mo_d+4
	stz .mo_d+3
.mo_mv:	lda #$80
	sta .mo_d+2
	ldx #16
.mo_rw:
.mo_d:	tii $8000, $7800, 32
	inc .mo_d+2
	lda .mo_d+3
	clc
	adc #32
	sta .mo_d+3
	bcc .mo_nc
	inc .mo_d+4
.mo_nc:	dex
	bne .mo_rw
	lda .mo_d+1
	clc
	adc #$20
	sta .mo_d+1
	bpl .mo_mv
	lda #BK_EDATA2
	tam #3
	lda #BK_M1_BAT
	tam #4
	clx
.bne_lp:
	lda $7100,x
	and $7300,x
	and $7500,x
	cmp #$FF
	beq .bne_st
	lda $7100,x
	ora $7300,x
	ora $7500,x
	cmp #$FF
	bne .bne_st
	dec a
.bne_st:
	sta $9700,x
	inx
	bne .bne_lp
	lda #BK_M1_BAT
	tam #3
	lda #BK_M1_BAT2
	tam #4
	clx
.cp97:	lda $7700,x
	sta $9700,x
	inx
	bne .cp97
	lda n0_cur
	sta pw_n0_ctr
	lda #BK_AC
	tam #3
	rts
ac_set_p1_ctrl:
	stz $1A15
	stz $1A16
	lda #1
	sta $1A17
	stz $1A18
	lda #$11
	sta $1A19
	rts

ac_clr_legacy_tags:
	jsr ac_seek_09e0
	stz $1A00
ac_clr_cwf0:
	jsr ac_seek_cwf0
	stz $1A00
	rts
ac_seek_09e0:
	lda #$09
	ldy #$E0
	clx
	jmp ac_p0_set_24
ac_seek_cwf0:
	lda #$0C
	ldy #$FF
	ldx #$F0
	jmp ac_p0_set_24

ac_init_room:
	jsr ac_clr_legacy_tags
	jsr ac_set_p1_ctrl
	lda ac_slot_cur
	jsr ac_set_slot_bases
	tma #3
	pha
	tma #4
	pha
	stz ac_dict_cnt_l
	stz ac_dict_cnt_h
	stz ac_fringe_cnt
	jsr b2_clr_ac_flags
	lda #1
	sta ac_eh_stamp
	sta ac_lazy_pal_ok
	jsr ac_sync_ac_tables
	jsr ac_build_bat_near0

	lda #BK_AC
	tam #3
	lda #BK_EDATA2
	tam #4
	cly
.np_lp:	cpy pair_cnt
	bcs .np_ps
	lda #$90
	sta .chk_n+2
	ldx #7
.chk_fl:
.chk_n:	lda $9000,y
	beq .cf_nx
	cmp #$FF
	bne .is_fr
.cf_nx:	inc .chk_n+2
	dex
	bne .chk_fl
	lda #$FF
	bra .st_fid
.is_fr:	lda ac_fringe_cnt
	cmp #32
	bcs .fr_ovf
	inc ac_fringe_cnt
	bra .st_fid
.fr_ovf:lda #$FF
.st_fid:sta AC_FRINGE_ID_M3,y
	iny
	bra .np_lp
.np_ps:	cla
	jsr b2_preshift_all

.np_dn:
	lda ac_fringe_cnt
	beq .lut_dn
	lda #BK_AC
	tam #3
	lda #$FF
	ldx #31
.f_ff:	sta AC_SCRATCH_M3,x
	dex
	bpl .f_ff
	lda ac_lut_bkhi
	cly
	clx
	jsr ac_p0_set_24
	lda ac_fringe_cnt
	sta <t4
.lc_o:	ldx #16
.lc_i:	tia AC_SCRATCH_M3, $1A00, 32
	dex
	bne .lc_i
	dec <t4
	bne .lc_o

.lut_dn:
	; Pre-build 100% of reachable (fid, c_mt) triples across cols 0..rmax before fade-in
	lda dn
	pha
	jsr ac_prebuild_room
	pla
	sta dn
	jsr b2_pal_sync
	lda #$5F
	jsr call_cold2
	jsr b2_build_dn0_runs
	jsr ac_ws8_save
	stz ws8_dirty
	jmp pop43_rts

ac_build_bat_near0:
	stz <row_idx
.bn_r:	lda #BK_EDATA2
	tam #3
	lda #BK_NPAIR
	tam #4
	lda <row_idx
	ora #$60
	sta .bn_p+2
	eor #$E0
	sta .bn_wl+2
	ora #$10
	sta .bn_wh+2
	cly
.bn_c:
.bn_p:	ldx $6000,y
	cpx #$FF
	beq .bn_emp
	lda $7E00,x             ; PID_NL[pid]
	bmi .bn_emp
	clc
	adc nbase_lo
.bn_wl:	sta $8000,y
	lda nbase_hi
	adc #0
	and #$7F
	bra .bn_w
.bn_emp:lda #$80
.bn_w:
.bn_wh:	sta $9000,y
	iny
	bne .bn_c
	inc <row_idx
	lda <row_idx
	cmp #16
	bne .bn_r
	lda #BK_EDATA1
	tam #4
	lda #$60
	sta .rw_c+2
	lda #$80
	sta .rw_s+2
.rw_r:	stz <t1
	ldx #$FF
.rw_c:	lda $6000,x
	cmp #$FF
	beq .rw_e
	lda #33
	sta <t1
.rw_e:	clc
	lda <t1
	beq .rw_s
	dec <t1
	sec
.rw_s:	ror $8000,x
	dex
	cpx #$FF
	bne .rw_c
	inc .rw_c+2
	lda .rw_c+2
	cmp #$68
	bne .rw_nh
	inc .rw_s+2
.rw_nh:	cmp #$70
	bcc .rw_r
	rts

ac_prebuild_room:
	lda ac_fringe_cnt
	bne .pb_go
	rts
.pb_go:	lda #BK_AC
	tam #3
	lda #BK_M1_BAT
	tam #4
	clx
.z_mts:	stz $8200,x             ; clear unique-c_mt stamp table once
	stz AC_SCRATCH_M3,x
	inx
	bne .z_mts
	stz ac_work_dn

	ldx #31
	lda #$FF
.i_fid:	sta $6A00,x
	stz $6A20,x
	stz $6A40,x
	dex
	bpl .i_fid

	; Scan CELL_PID across all 16 rows x cols 0..AC_BG_RMAX_M3 to populate FID_PID and 16-bit row masks
	lda #BK_EDATA2
	tam #4
	stz <prev_ca
.sc_rw:	ldy <prev_ca
	lda AC_ROW_HAS_M3,y
	beq .sc_rnx
	tya
	and #7
	tax
	lda bit_tab,x
	sta <t0                 ; row bit (1 << (row & 7))
	tya
	ora #$80
	sta .sc_rd+2
	clx                     ; col = 0..rmax
.sc_cl:
.sc_rd:	ldy $8000,x
	cpy #$FF
	beq .sc_cnx
	lda AC_FRINGE_ID_M3,y
	bmi .sc_cnx
	stx <prev_cls
	tax
	tya
	sta $6A00,x             ; FID_PID[fid] = pid
	lda <prev_ca
	cmp #8
	bcs .sc_rhi
	lda $6A20,x
	ora <t0
	sta $6A20,x
	bra .sc_rx
.sc_rhi:	lda $6A40,x
	ora <t0
	sta $6A40,x
.sc_rx:	ldx <prev_cls
.sc_cnx:	cpx AC_BG_RMAX_M3
	bcs .sc_rnx
	inx
	bne .sc_cl
.sc_rnx:	inc <prev_ca
	lda <prev_ca
	cmp #16
	bcc .sc_rw

	lda #BK_EDATA1
	tam #4
	stz <prev_ca
.pr_rw:	inc ac_work_dn
	lda <prev_ca
	clc
	adc #$88
	sta .pr_w+2
	sta .pr_z+2
	lda <prev_ca
	and #7
	tax
	lda b2_row_pn_lo,x
	sta .mv_r0+1
	lda <prev_ca
	lsr a
	lsr a
	lsr a
	ora #$78
	sta .mv_r0+2
	lda #4
	sta ac_work_mv
	cly
.mv_lp:	ldx #31
.mf_lp:
.mv_r0:	lda $7800,x
	beq .mf_nx
	phx
	tax
	lda AC_SEEN_M3,x
	beq .mf_px
	lda AC_SCRATCH_M3,x
	cmp ac_work_dn
	beq .mf_px
	lda ac_work_dn
	sta AC_SCRATCH_M3,x
	txa
.pr_w:	sta $8800,y
	iny
.mf_px:	plx
.mf_nx:	dex
	bpl .mf_lp
	inc .mv_r0+2
	inc .mv_r0+2
	dec ac_work_mv
	bne .mv_lp
	cla
.pr_z:	sta $8800,y
	inc <prev_ca
	lda <prev_ca
	cmp #16
	bcc .pr_rw
	stz ac_work_dn

	lda ac_lut_bkhi
	sta $1A14
	lda ac_near_bkhi
	ldy #$AC
	clx
	jsr ac_p0_set_24
	stz <prev_nwl
.fd_lp:	lda #BK_AC
	tam #3
	ldx <prev_nwl
	lda $6A00,x
	cmp #$FF
	bne .fd_go
	jmp .fd_nx
.fd_go:	sta <prev_rR            ; canonical pid for fid
	inc ac_work_dn
	stz ac_mt_cnt
	lda #BK_M1_BAT
	tam #4
	stz <prev_ca
.frw_lp:	lda <prev_ca
	and #7
	tax
	lda bit_tab,x
	ldx <prev_nwl
	ldy <prev_ca
	cpy #8
	bcs .ck_hi
	and $6A20,x
	bra .ck_go
.ck_hi:	and $6A40,x
.ck_go:	beq .frw_nx
	lda #BK_EDATA1
	tam #3
	tya
	clc
	adc #$68
	sta .ru_r+2
	cly
.ru_lp:
.ru_r:	ldx $6800,y
	beq .ru_dn
	lda $8200,x
	cmp ac_work_dn
	beq .ru_nx
	lda ac_work_dn
	sta $8200,x
	lda ac_mt_cnt
	cmp #$FE
	bcs .ru_nx
	phy
	tay
	txa
	sta $8100,y
	inc ac_mt_cnt
	ply
.ru_nx:	iny
	bra .ru_lp
.ru_dn:	lda #BK_AC
	tam #3
.frw_nx:	inc <prev_ca
	lda <prev_ca
	cmp #16
	bcc .frw_lp

	lda ac_mt_cnt
	beq .fd_nx
	lda #$53
	jsr call_cold           ; ac_pb_fid_all: build all Pal 2 + Pal 3 triples for fid with <=2 ed0_step calls
.fd_nx:	inc <prev_nwl
	lda <prev_nwl
	cmp ac_fringe_cnt
	bcs .fd_dn
	jmp .fd_lp
.fd_dn:	lda #BK_AC
	tam #3
	ldx #$5F
.z_ehs:	stz $6A00,x
	dex
	bpl .z_ehs
	rts

b2_reset_edge_cache:
	tma #3
	pha
	lda #BK_ETAGS
	tam #3
	lda #$FF
	clx
.lp:	sta $6200,x
	sta $6300,x
	stz $7200,x
	stz $7300,x
	inx
	bne .lp
	ldx #3
.ze:	stz edge_cnt_l,x
	dex
	bpl .ze
	pla
	tam #3
	rts

b2_init_m1_pools:
	tma #3
	pha
	tma #4
	pha
	lda #BK_UTIL
	tam #3
	lda #BK_ETAGS
	tam #4
	lda #$FF
	clx
.c0:	sta $7000,x             ; np_head = $FF
	sta $7F00,x             ; mid_inv = $FF
	stz $6100,x
	inx
	bne .c0
	clx
.c1:	stz $7400,x
	stz $7500,x
	jsr mul32_x
	sta $7480,x
	lda <t8
	sta $7580,x
	stz $7700,x
	stz $7800,x
	lda #$FF
	sta $9E00,x
	stz $9E80,x
	inx
	bpl .c1
	jsr b2_reset_edge_cache
	jmp pop43_rts

b2_init_m0_pools:
	tma #3
	pha
	lda #BK_NPAL
	tam #3
	lda #$66
	sta .zm0_p+2
	ldx #13
	cly
	cla
.zm0_p:	sta $6600,y
	iny
	bne .zm0_p
	inc .zm0_p+2
	dex
	bne .zm0_p
	clx
.ch:	lda #$FF
	sta $6100,x             ; head_hi[256] = $FF
	jsr mul32_x
	sta $6900,x
	lda <t8                 ; 0..$0F (bank half added dynamically!)
	sta $7E00,x
	inx
	bne .ch
	ldx #4
.zm5:	stz m0_cnt_lo,x
	dex
	bpl .zm5
	jsr b2_clr_near60
	pla
	tam #3
	rts
b2_clr_near60:
	lda #$FF
	sta pw_n0
	lda #BK_NEAR
	tam #3
	ldx #31
.z0:	stz $6000,x
	dex
	bpl .z0
	rts

hook_ref: .db $20, <STUB_MHOOK, >STUB_MHOOK
b2_chk_hooked:
	ldx #3
.lp:	lda HOOKSITE-1,x
	cmp hook_ref-1,x
	bne .no
	dex
	bne .lp
.no:	rts

b2_hookin:
	jsr b2_chk_hooked
	beq .ok
	tii HOOKSITE, orig_h0, 3
	tii hook_ref, HOOKSITE, 3
	lda #1
	sta has_orig_h
.ok:	lda #1
	sta hooked
	rts

b2_hookout:
	stz hooked
	lda has_orig_h
	beq .x
	jsr b2_chk_hooked
	bne .x
	tii orig_h0, HOOKSITE, 3
.x:	rts

b2_clr_ac_flags:
	ldx #27
.cl_f:	stz ac_clr_grp,x
	dex
	bpl .cl_f
	tma #3
	pha
	lda #BK_EDATA0
	tam #3
	lda #$FF
	sta $7FFE
	stz $7FFD
	pla
	tam #3
	rts

b2_reset_cache_state:
	jsr b2_clr_ac_flags
	lda #BK_M0HI
	ldx #$D0
	ldy cur_ac
	beq .set_mb
	lda #BK_M1_BAT
	ldx #$C0
.set_mb:sta m1_blast_bk
	stx m1_blast_pg
	ldx #11
.rz0:	stz rst_z0,x
	dex
	bpl .rz0
	stz ac_st_row
	lda #$FF
	sta ac_st_n0
	lda #BK_M1_BAT
	sta ac_bat_bk
	inc a                   ; BK_M1_BAT2 ($71)
	sta ac_st_bk
	lda #1
	sta ac_nl_stamp
	lda cur_ac
	beq b2_full_rst
	tma #3
	pha
	lda #BK_AC
	tam #3
	ldx #43
.zvbt:	stz AC_VBAT_M3-4,x
	dex
	bpl .zvbt
	lda #POOLCAP
	sta AC_PN_BASE_ST
	lda #BK_M1_BAT
	jsr b2_z_bat
	inc a                   ; BK_M1_BAT2 ($71)
	jsr b2_z_bat
	pla
	tam #3
	lda held
	beq b2_full_rst
	lda #1
	sta pal_vce_dirty
	rts
b2_full_rst:
	lda #BK_UTIL
	sta m0_blast_bk
	ldx #9
.rz1:	stz rst_z1,x
	dex
	bpl .rz1
	lda #$FF
	ldx #6
.rff:	sta rst_ff,x
	dex
	bpl .rff
	rts
b2_z_bat:
	tam #3
	stz $6F21
	clx
.zst0:	stz $6C00,x
	inx
	bne .zst0
	rts

b2_setup_vars:
	lda pend_mode
	sta cur_mode
	lda pend_ac
	sta cur_ac
	stz zpend
	ldx #2
.zpz:	stz pal_vce_dirty,x
	dex
	bpl .zpz
	jsr b2_reset_cache_state
	lda #1
	sta cur_stamp
	lda OP_NEARLO
	sta nbase_lo
	clc
	lda OP_NEARHI
	adc OP_NEARH0
	sta nbase_hi
	lda OP_MIDLO
	sta mbase_lo
	sta m0_wlo
	lda OP_MIDHI
	sta mbase_hi
	ora #$10
	sta m0_whi
	jsr snap_pass_ops
	tii CAMX, last_cam_lo, 2
	stz last_dx_neg
	rts

; In: A = dst high page ($98), X = dst bank, Y = pass (0..3: 4 rows per pass)
b2_copy_mid_out:
	sta <t2
	txa
	tam #4
	lda #BK_SCRATCH1
	tam #3
	lda mvar_cur
	lsr a
	lsr a
	ora #$60
	cpy #2
	bcc .cm_h0
	ora #$04
	pha
	lda <t2
	clc
	adc #4
	sta <t2
	pla
.cm_h0:	sta <t0
	tya
	ror a
	cla
	ror a
	sta <t1
	sta .cm0+3
	ora #32
	sta .cm1+3
	eor #$60
	sta .cm2+3
	lda moff_cur
	asl a
	ora <t1
	sta .cm0+1
	clc
	adc #32
	sta .cm1+1
	adc #32
	sta .cm2+1
	lda <t0
	sta .cm0+2
	sta .cm1+2
	sta .cm2+2
	lda <t2
	sta .cm0+4
	sta .cm1+4
	sta .cm2+4
	ldx #4
.row:
.cm0:	tii $6000, $9000, 32
.cm1:	tii $6020, $9020, 32
.cm2:	tii $6040, $9040, 2
	dex
	beq .cm_dn
	inc .cm0+2
	inc .cm1+2
	inc .cm2+2
	inc .cm0+4
	inc .cm1+4
	inc .cm2+4
	bra .row
.cm_dn:	rts

b2_bkt_thr: .db 0, 64, 128, 192
b2_build_dn0_runs:
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	lda #BK_NPAIR
	tam #4
	stz <t4
	lda #$BA
	sta <t5
	lda ac_lut_bkhi
	ldy #$BA
	clx
	jsr ac_p0_set_24
	stz <prev_ca
.r_lp:	stz <t7
	ldx <prev_ca
	lda AC_ROW_HAS_M3,x
	beq .r_end
	txa
	ora #$90
	sta .ck0+2
	sta .ck1+2
	cly
.c_lp:
.ck0:	lda $9000,y
	bpl .got_r
.c_nx:	iny
	bne .c_lp
	bra .r_end
.got_r:	lda #1
	sta $1A00
	tya
	sta $1A00
.in_r:	iny
	beq .end_r
.ck1:	lda $9000,y
	bpl .in_r
.end_r:	tya
	dec a
	sta $1A00
	sta <t0
.bk_lp:	ldx <t7
	cpx #4
	bcs .bk_dn
	lda <t0
	cmp b2_bkt_thr,x
	bcc .bk_dn
	jsr .wr_bkt
	bra .bk_lp
.bk_dn:	lda <t4
	clc
	adc #3
	sta <t4
	bcc .ck_y0
	inc <t5
.ck_y0:	cpy #0
	bne .c_nx
.r_end:	ldx <t7
	cpx #4
	bcs .re_w
	jsr .wr_bkt
	bra .r_end
.re_w:	stz $1A00
	inc <t4
	bne .r_nx
	inc <t5
.r_nx:	inc <prev_ca
	lda <prev_ca
	cmp #16
	bcc .r_lp
	lda ac_lut_bkhi
	ldy #$B8
	clx
	jsr ac_p0_set_24
	clx
.cp_rp:	lda AC_SCRATCH_M3,x
	sta $1A00
	inx
	bpl .cp_rp
	jmp pop43_rts
.wr_bkt:txa
	asl a
	asl a
	asl a
	asl a
	asl a
	ora <prev_ca
	tax
	lda <t4
	sta AC_SCRATCH_M3,x
	lda <t5
	sta AC_SCRATCH_M3+16,x
	inc <t7
	rts

b2_blast_dn0_near:
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	ldy AC_D0_OK
	beq .b_rst_j
	lda moff_cur
	cmp AC_D0_MO
	bne .b_rst_j
	lda n0_cur
	cmp AC_D0_N0
	bne .b_chk_inc
	lda mvar_cur
	cmp AC_D0_MV
	beq .b_smv_j
	cpy #6
	bcc .b_rst_j
	pha
	ldy #BK_EDATA1
	jsr b2_patch_anim_mv
	pla
	bcc .b_rst_j
	sta AC_D0_MV
.done0:	jmp pop43_rts
.b_smv_j:
	cpy #6
	bcs .done0
	jmp .b_step
.b_chk_inc:
	cpy #6
	bcc .b_rst_j
	sbc AC_D0_N0
	cmp #1
	beq .b_inc
	cmp #$FF
	beq .b_inc
.b_rst_j:
	jmp .b_rst
.b_inc:	sta <t7
	lda mvar_cur
	cmp AC_D0_MV
	beq .b_um
	ldy #BK_EDATA1
	jsr b2_patch_anim_mv
	bcc .b_rst_j
.b_um:	lda <t6
	pha
	lda AC_D0_N0
	ldx #BK_SCRATCH1
	jsr .b_prep_p0
	lda mvar_cur
	lsr a
	lsr a
	ora #$60
	sta <prev_cls
	stz <prev_ca
.bu_rlp:jsr .b_seek_row
	sta <t0
	lda moff_cur
	asl a
	ora <t0
	sta <t0
	lda <prev_ca
	lsr a
	ora <prev_cls
	sta <t1
.bu_run:lda $1A00
	beq .bu_rnx
	ldx $1A00
	lda $1A00
	cpx <t5
	beq .bu_sok
	bcs .bu_rnx
.bu_sok:cmp <prev_rL
	bcc .bu_run
	bit <t7
	bpl .bu_ep
	txa
	cmp <prev_rL
	bcc .bu_run
.bu_ep:	sec
	sbc <prev_rL
	cmp #33
	bcs .bu_run
	asl a
	tay
	lda [t0],y
	sta [t2],y
	iny
	lda [t0],y
	sta [t2],y
	bra .bu_run
.bu_rnx:inc <prev_ca
	lda <prev_ca
	cmp #16
	bcc .bu_rlp
	lda #BK_AC
	tam #3
	tii n0_cur, AC_D0_N0, 3
	ldy #4
	sty AC_D0_OK
	pla
	sta <t6
	beq .b_go
	jmp pop43_rts
.b_rst:	tii n0_cur, AC_D0_N0, 3
	cly
	sty AC_D0_OK
.b_step:cpy #4
	bcs .b_go
	jsr .b_cm
	lda #BK_AC
	tam #3
	ldy AC_D0_OK
	iny
	sty AC_D0_OK
	lda <t6
	beq .b_step
.done:	jmp pop43_rts
.b_go:	lda <t6
	pha
	cla
	ldx #8
	cpy #4
	beq .bg_r
	lda #8
	ldx #16
.bg_r:	sta <prev_ca
	stx <t7
	lda n0_cur
	ldx #BK_NPAIR
	jsr .b_prep_p0
.br_lp:	lda <prev_ca
	ora #$60
	sta .rl+2
	eor #$10
	sta .rh+2
	jsr .b_seek_row
.run_lp:lda $1A00
	beq .br_nx
	ldx $1A00
	lda $1A00
	cpx <t5
	beq .s_ok
	bcs .br_nx
.s_ok:	cmp n0_cur
	bcc .run_lp
	cmp <t5
	bcc .e_ok
	lda <t5
.e_ok:	sta <t0
	cpx n0_cur
	bcs .cs_ok
	ldx n0_cur
.cs_ok:	stx <t4
	sec
	sbc <t4
	inc a
	sta <t0
	lda <t4
	sec
	sbc n0_cur
	asl a
	tay
.c_lp:
.rl:	lda $6000,x
	sta [t2],y
	iny
.rh:	lda $7000,x
	sta [t2],y
	iny
	inx
	dec <t0
	bne .c_lp
	bra .run_lp
.br_nx:	inc <prev_ca
	lda <prev_ca
	cmp <t7
	bcc .br_lp
	lda #BK_AC
	tam #3
	inc AC_D0_OK
	ldy AC_D0_OK
	pla
	sta <t6
	bne .dn2
	cpy #6
	bcs .dn2
	jmp .b_go
.dn2:	jmp pop43_rts
.b_cm:	lda #$98
	ldx #BK_EDATA1
	jmp b2_copy_mid_out
.b_prep_p0:
	sta <prev_rL
	stx <t0
	and #$C0
	lsr a
	sta <t6
	lda <prev_rL
	jsr ac_clamp_t1
	clc
	lda <prev_rL
	adc <t1
	sta <t5
	lda #BK_EDATA1
	tam #4
	lda <t0
	tam #3
	jsr ac_set_p0_ctrl
	lda ac_lut_bkhi
	sta $1A04
	rts
.b_seek_row:
	lda #$B8
	sta $1A03
	lda <prev_ca
	ora <t6
	sta $1A02
	ldx $1A00
	ora #$10
	sta $1A02
	lda $1A00
	sta $1A03
	stx $1A02
	lda <prev_ca
	lsr a
	ora #$98
	sta <t3
	cla
	ror a
	sta <t2
	rts

b2_clear_stamps:
	lda #$FF
	sta m0_b_row
	tma #3
	pha
	lda cur_mode
	bne .m1
	lda #BK_NPAL
	tam #3
	clx
.l0:	stz $6600,x
	stz $6E00,x
	inx
	bne .l0
	bra .dn
.m1:	lda #BK_UTIL
	tam #3
	ldx #127
.l1:	stz $7500,x
	dex
	bpl .l1
	lda #BK_ETAGS
	tam #3
	clx
.l2:	stz $7200,x
	stz $7300,x
	inx
	bne .l2
	lda cur_ac
	beq .dn
	lda #BK_AC
	tam #3
	clx
.lac:	stz AC_NP_STAMP_M3,x
	stz AC_EH_STAMP_M3,x
	inx
	bne .lac
.dn:	pla
	tam #3
	rts

b2_build_m0_ph0:
	tma #3
	pha
	tma #4
	pha
	lda ph0_row
	cmp #8
	bcs .fresh
	lda m0_59
	cmp ph0_m0
	bne .fresh
	ldx #1
.cp0:	lda n0_cur,x
	cmp ph0_n0,x
	bne .fresh
	dex
	bpl .cp0
	bra .res4
.fresh:	lda ph0_stop
	bpl .fr_go
	jsr row_elapsed
	clc
	adc #2
	cmp row_vlim_hi
	bcc .fr_go
	jmp .dn_out
.fr_go:	stz ph0_ok
	jsr b2_save_ph0
	lda #BK_EDATA1
	tam #3
	lda #BK_EDATA2
	tam #4
	lda #$60
	jsr m0_tw_run
	lda #BK_EDATA1
	tam #4
	stz <row_idx
	bra .go_pt
.res4:	lda #BK_EDATA1
	tam #4
	lda ph0_row
	sta <row_idx
.go_pt:	lda #BK_UTIL
	tam #3
	lda mvar_cur
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #$88
	sta .rml+2
	adc #4
	sta .rmh+2
	lda m0_59
	sta <z_m0
.rlp:	lda ph0_stop
	bpl .rl_go
	lda FRAMES
	cmp lastrf
	bne .p4_yld
	jsr row_elapsed
	sec
	sbc #2
	bcs .rc0
	cla
.rc0:	cmp row_vlim
	bcs .p4_yld
.rl_go:	lda <row_idx
	jsr m0_load_row_mask
	ldy <row_idx
	jsr ac_get_baty_ptr
	sta .wby0+1
	stx .wby0+2
	lda <row_idx
	lsr a
	ora #$80
	sta .bw0+2
	sta .bw1+2
	ldx <row_idx
	jsr mul32_x
	sta <t1
	clx
.clp:	lda $7600,x
	bpl .cnxt
	txa
	clc
	adc <z_m0
	and #$1F
	ora <t1
	tay
.rmh:	lda $8C00,y
	beq .cnxt
	pha
.rml:	lda $8800,y
.wby0:	ldy m0_baty_e,x
.bw0:	sta $8000,y
	pla
.bw1:	sta $8001,y
.cnxt:	inx
	cpx #33
	bne .clp
.rnx:	inc <row_idx
	lda <row_idx
	cmp #8
	bne .rlp
	lda #1
	sta ph0_ok
	lda #$FF
	bra .p4_st
.p4_yld:lda <row_idx
.p4_st:	sta ph0_row
.dn_out:jmp pop43_rts

b2_row_pn_lo:
	.db $00,$20,$40,$60,$80,$A0,$C0,$E0,$00,$20,$40,$60,$80,$A0,$C0,$E0

b2_build_col_pack:
	tma #3
	pha
	tma #4
	pha
	lda #BK_AC
	tam #3
	lda ac_lut_bkhi
	sta <t5
	ldy #$86
	clx
	jsr ac_p0_set_24
	stz <t0                 ; ptr_lo
	lda #$86
	sta <t1                 ; ptr_hi
	stz <t2
.bcp_col:
	lda #BK_M1_BAT
	tam #4
	ldx <t2
	lda <t0
	sta $8000,x
	lda <t1
	sta $8100,x
	lda #BK_EDATA2
	tam #4
	cly
.bcp_row:
	tya
	ora #$80
	sta .bcp_rd+2
.bcp_rd:lda $8000,x             ; pid (X = col)
	cmp #$FF
	beq .bcp_rnx
	sty <t3                 ; save row
	tay                     ; Y = pid
	lda $6000,y             ; AC_FRINGE_ID_M3[pid] (BK_AC)
	bmi .bcp_pn
	pha
	lda <t3
	ora #$40
	sta $1A00
	tya
	sta $1A00
	pla
	sta $1A00
	lda #3
	bra .bcp_adv
.bcp_pn:
	lda <t3
	lsr a
	ora #$98
	bcc .bcp_pe
	and #$1F
.bcp_pe:sta $1A00
	tya
	sta $1A00
	lda #2
.bcp_adv:
	clc
	adc <t0
	sta <t0
	bcc .bcp_r0
	inc <t1
.bcp_r0:ldy <t3
.bcp_rnx:
	iny
	cpy #16
	bne .bcp_row
	stz $1A00
	inc <t0
	bne .bcp_c0
	inc <t1
.bcp_c0:inc <t2
	bne .bcp_col

	lda <t5
	ldy #$84
	clx
	jsr ac_p0_set_24
	lda #BK_M1_BAT
	sta <t0
	ldx #16
	lda #$80
	jsr ac_bank_to_card
	jmp pop43_rts

b2_nlist_step:
	lda ac_work_bk
	tam #4
.ns_mlp:lda ac_work_row
	cmp #4
	bcs .ns_cin
	jsr .ns_chk_cm
	bcc .ns_rts
	ldy ac_work_row
	bne .ns_cgo
	lda mvar_cur
	ldx ac_work_n0
	cpx n0_cur
	beq .mv_st
	jsr b2_calc_stg_mv
.mv_st:	sta ac_work_mv
	lda moff_cur
	sta ac_work_mf
.ns_cgo:jsr .ns_cmid
	inc ac_work_row
	lda ac_work_row
	cmp #4
	bcc .ns_mlp
	inc $8F21
	bne .ns_st_ok
	inc $8F21
	clx
.zst_a:	stz $8C00,x
	inx
	bne .zst_a
.ns_st_ok:
	stz ac_work_pn_np
	stz ac_work_fr_cnt
.ns_cin:jsr .ns_chk_vb
	bcs .ns_cols
.ns_rts:rts

.ns_cmid:
	lda mvar_cur
	pha
	lda ac_work_mv
	sta mvar_cur
	lda #$98
	ldx ac_work_bk
	jsr b2_copy_mid_out
	pla
	sta mvar_cur
	lda #BK_AC
	tam #3
	lda ac_work_bk
	tam #4
	rts

.ns_cols:
	clx
	lda eng_sc
	cmp #62
	beq .ns_pb0
	lda ac_work_n0
	lsr a
	bcc .ns_pb0
	ldx #55
.ns_pb0:stx AC_PN_BASE_WK
	lda ac_work_n0
	jsr ac_clamp_t1
	sty ac_col_end
	lda ac_work_pn_np
	sta <t2
	lda ac_work_fr_cnt
	sta <t3
	lda $8F21
	sta <t5
	lda ac_work_row
	sec
	sbc #4
	sta <prev_ca
	asl a
	sta <t6
	ora #$80
	sta <bat_lo
	lda <prev_ca
	clc
	adc ac_work_mf
	and #$1F
	sta <prev_rL
	lda ac_work_n0
	clc
	adc <prev_ca
	tay
	jsr ac_set_p0_ctrl
	lda ac_lut_bkhi
	sta $1A04
	lda #$84
	sta $1A03
	sty $1A02
	ldx $1A00               ; ptr_lo
	lda #$85
	sta $1A03
	sty $1A02
	lda $1A00               ; ptr_hi
	sta $1A03
	stx $1A02
	bra .cp_cell

.cp_pn_ev:
	sta <t7
	ldy $1A00
	lda $8C00,y
	cmp <t5
	bne .cp_new_ev
	lda $8B00,y
.cp_wr_ev:
	sta [t6]
	ldy #1
	lda #>POOLBASE
	sta [t6],y
.cp_cell:
	lda $1A00
	bmi .cp_pn_ev
	beq .cp_next_col
	bit #$40
	bne .cp_fr
	ora #$80
	sta <bat_hi
	ldy $1A00
	lda $8C00,y
	cmp <t5
	bne .cp_new_od
	lda $8B00,y
.cp_wr_od:
	sta [bat_lo]
	ldy #1
	lda #>POOLBASE
	sta [bat_lo],y
	bra .cp_cell
.cp_new_ev:
	jsr .cp_alloc
	bra .cp_wr_ev
.cp_new_od:
	jsr .cp_alloc
	bra .cp_wr_od

.cp_next_col:
	inc <prev_ca
	inc ac_work_row
	lda <prev_rL
	inc a
	and #$1F
	sta <prev_rL
	inc <t6
	inc <t6
	inc <bat_lo
	inc <bat_lo
	lda <prev_ca
	cmp ac_col_end
	bcc .cp_chk_lim
	beq .cp_chk_lim
	lda <t2
	sta ac_work_pn_np
	lda <t3
	sta ac_work_fr_cnt
	sec
	rts
.cp_chk_lim:
	cmp #32
	beq .cp_cell
	bit #1
	bne .cp_cell
	jsr .ns_chk_vb
	bcs .cp_cell
	lda <t2
	sta ac_work_pn_np
	lda <t3
	sta ac_work_fr_cnt
	clc
	rts

.cp_fr:
	and #$0F
	tay
	ldx <t3
	bmi .cp_fr_skip
	inc <t3
	lda $1A00               ; pid
	sta $8400,x             ; FR_PID
	lda $1A00               ; fid
	sta $8480,x             ; FR_FID
	lda b2_row_pn_lo,y
	ora <prev_rL
	sta $8500,x             ; FR_ROW_MOFF (((row&7)<<5) | ((col+moff)&$1F))
	tya
	lsr a
	ora #$98
	sta $8300,x
	lda <t6
	bcc .fr_ev
	ora #$80
.fr_ev:	sta $8380,x             ; FR_BLO
	jmp .cp_cell
.cp_fr_skip:
	lda $1A00
	lda $1A00
	jmp .cp_cell

.cp_alloc:
	ldx <t2
	txa
	clc
	adc AC_PN_BASE_WK
	cmp #POOLCAP
	bcs .ca_full
	inc <t2
	pha
	lda <t5
	sta $8C00,y
	tya
	sta $8A00,x
	pla
	adc #<POOLBASE
	sta $8B00,y
	rts
.ca_full:
	lda $8B00,y
	rts

.ns_chk_cm:
	lda #1
	ldx dn
	beq .ncv_go
	lda #2
	ldx slots_cur
	cpx #85
	bcc .ncv_go
	lda #4
	bra .ncv_go
.ns_chk_vb:
	cla
	ldx ac_work_lim
	cpx #30
	bcs .ncv_go
	ldx dn
	beq .ncv_go
	ldx slots_cur
	cpx #85
	bcc .ncv_go
	lda #3
.ncv_go:clc
	adc ac_work_lim
	sta <t4
	lda ac_work_lim
	bmi .ncv_ok
	lda LOCKB
	and #$08
	bne .ncv_ok
	lda ac_work_lim
	cmp #30
	bcc .ncv_vb
	lda SPLITN
	cmp #2
	bcs .ncv_no
.ncv_vb:lda FRAMES
	cmp lastrf
	beq .ncv_fok
	sec
	sbc lastrf
	cmp #1
	bne .ncv_no
	lda SPLITN
	cmp #2
	bcc .ncv_no
.ncv_fok:
	lda s2_vb_ok
	beq .ncv_re0
	jsr read_timer_7f
	sec
	sbc s2_vb_tc
	bcs .ncv_rm
	adc timer_per
.ncv_rm:clc
	adc #2
	cmp timer_per
	bcc .ncv_rnw
	sbc timer_per
.ncv_rnw:
	cmp #97
	bcs .ncv_no
	cmp <t4
	rts
.ncv_re0:
	jsr row_elapsed
	cmp #55
	bcc .ncv_ok
.ncv_no:clc
	rts
.ncv_ok:sec
	rts

b2_calc_stg_mv:
	lda #10
	ldx last_dx_neg
	beq .mv_sr
	lda dn
	inc a
	inc a
	bra .mv_sh
.mv_sr:	sec
	sbc dn
.mv_sh:	lsr a
	jmp ac_mvar_ahead

b2_pw59_step:
	tma #3
	pha
	tma #4
	pha
	lda ph59
	pha
.lp:	lda pw_bud
	beq .dn
	lda LOCKB
	and #$08
	bne .ck_cnt
	lda FRAMES
	cmp lastrf
	bne .dn
	jsr row_elapsed
	cmp #88
	bcs .dn
.ck_cnt:jsr b2_cmp_m0_cnt
	bcc .ok_p
.dn_all:lda #$80
	sta pw_done
.dn:	pla
	sta ph59
	jmp pop43_rts
.ok_p:	tii pw_pid_l, $2000 + t4, 2
	jsr fetch_m0_keys
	cmp #$7F
	beq .adv
	lda #7
	sta ph59
.c7:	jsr calc_m0_addr
	jsr build_slot59_raw
	dec ph59
	bne .c7
	dec pw_bud
.adv:	inc pw_pid_l
	bne .lp
	inc pw_pid_h
	bra .lp

b2_refresh_fr_mv:
	lda mvar_cur
	ldx ac_nl_fr_cnt
	ldy ac_bat_bk
	jsr b2_rf_core
	lda #1
	sta ac_fr_mv_ok
	stz ac_fr_ed_cnt
	stz AC_OWN_PART
	tii mvar_cur, ac_fr_mv, 2
	rts

b2_rf_core:
	lsr a
	lsr a
	lsr a
	lsr a
	ora #$78
	sta ac_mv_hi
	sta .rc_r0+2
	inc a
	sta .rc_r1+2
	tya
	tam #4
	cpx #0
	beq .rf_cx
	dex
.rf_lp:
	ldy $8500,x
	lda $8300,x
	and #4
	bne .rc_1
.rc_r0:	lda $7800,y
	bra .rc_w
.rc_1:
.rc_r1:	lda $7900,y
.rc_w:	sta $8600,x
	lda #$FF
	sta $8980,x
	dex
	bpl .rf_lp
.rf_cx:	rts

b2_patch_anim_mv:
	pha
	lda #BK_AC
	tam #3
	ldx $6C88
	bpl .pm_ok
	pla
	clc
	rts
.pm_ok:	pla
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #$73
	sta .pm_lo+2
	sta .pm_hi+2
	tya
	tam #4
	txa
	beq .pm_dn
	dex
.pm_lp:	lda $7200,x
	sta <t2
	lda $7280,x
	sta <t3
	ldy #1
	lda [t2],y
	and #$30
	cmp #$10
	bne .pm_nx
.pm_hi:	lda $7380,x
	sta [t2],y
.pm_lo:	lda $7300,x
	sta [t2]
.pm_nx:	dex
	bpl .pm_lp
.pm_dn:	sec
	rts

b2_apply_pn_bat:
	lda #BK_AC
	tam #3
	lda ac_bat_ok
	cmp #4
	bcc .ap_reb
	lda ac_nl_n0
	cmp ac_bat_m0_n0
	bne .ap_reb
	lda moff_cur
	cmp ac_bat_m0_mo
	bne .ap_reb
	lda mvar_cur
	cmp ac_bat_m0_mv
	beq .ap_hit
	ldx <t6
	bne .ap_clc
	ldy ac_bat_bk
	jsr b2_patch_anim_mv
	bcc .ap_reb
	lda mvar_cur
	sta ac_bat_m0_mv
	stz ac_act_ok
	jsr b2_refresh_fr_mv
	lda #BK_AC
	tam #3
.ap_hit:sec
	rts
.ap_clc:clc
	rts
.ap_reb:lda <t6
	bne .ap_clc
	stz ac_act_ok
	stz AC_OWN_PART
	stz ac_fr_mv_ok
	stz ac_odd_cnt
	lda ac_bat_bk
	sta ac_work_bk
	lda ac_nl_n0
	sta ac_work_n0
	sta ac_bat_m0_n0
	lda #$FF
	sta ac_work_lim
	stz ac_work_row
	jsr b2_nlist_step
	tii ac_work_mv, ac_bat_m0_mv, 2
	lda #4
	sta ac_bat_ok
	rts

b2_pal_sync:
	lda pal2_n
	beq .c3
	clx
	jsr .ps_cp
.c3:	lda pal3_n
	beq .vce
	ldx #32
	jsr .ps_cp
.vce:	lda LOCKB
	and #$08
	beq .do_vce
	lda #1
	sta pal_vce_dirty
	rts
.do_vce:
	stz pal_vce_dirty
	php
	sei
	stz VCE_CTA_H
	lda pal2_n
	beq .v3
	lda #$20
	sta VCE_CTA_L
	tia PALRAM + 64, VCE_DATA_L, 32
.v3:	lda pal3_n
	beq .vd
	lda #$30
	sta VCE_CTA_L
	tia PALRAM + 96, VCE_DATA_L, 32
.vd:	plp
	rts
.ps_cp:	txa
	tay
	lda #16
	sta <t0
.cpl:	lda pal2_lo,x
	sta PALRAM + 64,y
	lda pal2_hi,x
	sta PALRAM + 65,y
	iny
	iny
	inx
	dec <t0
	bne .cpl
	rts

b2_copy_prop:
	lda #$FF
	sta pw_n0
	stz m0_edata_ok
	stz m1_bat_ok
	tma #3
	pha
	tii $2000 + ZP_PROP, cur_propl, 2
	lda cur_mode
	bne .cp_m1

	lda #BK_NPAL
	tam #3
	cly
.lp0:	lda [ZP_PROP],y
	bmi .m0_mid
	tya
	clc
	adc nbase_lo
	pha
	lda nbase_hi
	adc #0
	tax
	bra .s0w
.m0_mid:
	lda m0_wlo
	pha
	ldx #$FF
	lda m0_whi
.s0w:	sta $7400,y
	sta $7480,y
	txa
	sta $7500,y
	sta $7580,y
	pla
	sta $7300,y
	sta $7380,y
	iny
	bpl .lp0
	bra .cp_dn

.cp_m1:	lda #BK_ETAGS
	tam #3
	cly
.lp1:	lda [ZP_PROP],y
	bmi .m1_mid
	tya
	bra .w1
.m1_mid:lda #$FF
.w1:	sta $7D00,y
	sta $7D80,y
	iny
	bpl .lp1
	lda #$FF
	sta m1_n0_cache

.cp_dn:	pla
	tam #3
	rts

b2_stamp_vbat:
	lda #BK_AC
	tam #3
	lda #BK_EDATA1
	tam #4
	clx
	lda AC_VBAT_M3+6
	beq .sb_0
	lda cur_mawr_lo
	cmp AC_VBAT_M3
	bne .sb_1
	lda cur_mawr_hi
	cmp AC_VBAT_M3+1
	beq .sb_0
.sb_1:	ldx #8
.sb_0:	lda #$FF
	sta <t3
	sta <t4
	lda AC_VBAT_M3+6,x
	beq .sb_up
	lda cur_mawr_lo
	cmp AC_VBAT_M3,x
	bne .sb_up
	lda cur_mawr_hi
	cmp AC_VBAT_M3+1,x
	bne .sb_up
	lda moff_cur
	cmp AC_VBAT_M3+4,x
	bne .sb_up
	lda AC_VBAT_RPREV,x
	sta <t3
	lda AC_VBAT_RPREV+1,x
	sta <t4
	lda mvar_cur
	cmp AC_VBAT_M3+3,x
	beq .sb_up
	lda <t3
	ora AC_ANIM_RM_LO
	sta <t3
	lda <t4
	ora AC_ANIM_RM_HI
	sta <t4
.sb_up:	ldy n0_cur
	lda $8000,y
	sta AC_VBAT_RPREV,x
	ora <t3
	sta <t3
	lda $8100,y
	sta AC_VBAT_RPREV+1,x
	ora <t4
	sta <t4
	cly
.sb_cp:	lda cur_mawr_lo,y
	sta AC_VBAT_M3,x
	inx
	iny
	cpy #5
	bcc .sb_cp
	lda ac_nl_gen
	ldy dn
	bne .sb_p
	cla
.sb_p:	sta AC_VBAT_M3+2,x
	tya
	sta AC_VBAT_M3,x
	lda #1
	sta AC_VBAT_M3+1,x
	rts

b2_chk_vbat:
	clx
	jsr .cb_one
	bcs .cb_hit
	ldx #8
.cb_one:lda AC_VBAT_M3+6,x
	beq .vb_no
	cly
.cb_lp:	lda cur_mawr_lo,y
	cmp AC_VBAT_M3,x
	bne .vb_no
	inx
	iny
	cpy #5
	bcc .cb_lp
	lda dn
	beq .vb_d0
	lda AC_VBAT_M3,x
	beq .vb_no
	lda ac_nl_gen
	cmp AC_VBAT_M3+2,x
	bne .vb_no
	sec
.cb_hit:rts
.vb_d0:	cmp AC_VBAT_M3,x
	bne .vb_no
	sec
	rts
.vb_no:	clc
	rts

b2_finish_ownrows:
	lda #BK_AC
	tam #3
	lda ac_np_cnt
	clc
	adc ac_ed_cnt
	sta slots_cur
	jsr b2_chk_vbat
	bcc .fo_full
	stz m1_blast_pg
	rts
.fo_full:
	lda ac_bat_bk
	sta m1_blast_bk
	lda #$D8
	sta m1_blast_pg
	jmp b2_stamp_vbat

b2_stage_st_mid:
	lda ac_st_ok
	cmp #5
	bcc .sm_rst
	ldx moff_cur
	cpx ac_st_mo
	bne .sm_rst
	jsr b2_calc_stg_mv
	cmp ac_st_mv
	beq .sm_rf
	pha
	ldy ac_st_bk
	jsr b2_patch_anim_mv
	pla
	bcc .sm_rst
	sta ac_st_mv
.sm_rf:	lda ac_st_mv
	ldx ac_st_fr_cnt
	ldy ac_st_bk
	jsr b2_rf_core
	lda #BK_AC
	tam #3
	lda #6
	sta ac_st_ok
	rts
.sm_rst:stz ac_st_ok
	stz ac_st_row
	rts

b2_fill_odd_np:
	phy
	lda <t4
	pha
	lda <t5
	pha
	lda #1
	jsr b2_preshift_all
	pla
	sta <t5
	pla
	sta <t4
	ply
	lda #BK_AC
	tam #3
	rts
b2_preshift_all:
	pha
	lda ac_near_bkhi
	cly
	clx
	jsr ac_p0_set_24
	pla
	sta cur_dhi
	stz cur_b4
.psa_l:	ldy cur_b4
	cpy pair_cnt
	bcs .psa_d
	lda #BK_EDATA2
	tam #4
	lda $9E00,y
	sta <c_nL
	lda $9F00,y
	sta <c_nR
	lda cur_dhi
	jsr ac_preshift_pair_a
	inc cur_b4
	bra .psa_l
.psa_d:	rts

b2_jit_tpl:
	.db $AD, 0, $82, $29, 0, $09, 0, $8D, 0, $1A
	.db $AD, 0, $82, $8D, 0, $1A
	.db $AD, 0, $82, $29, 0, $8D, 0, $1A
	.db $9C, 0, $1A
	.db $20, <ac_skip32_p0, >ac_skip32_p0
b2_jit_tia:
	.db $E3, 0, $82, 0, $1A, 0, 0
b2_j_src: .db $40, $50, $4A, $45, $58, $5B, $5E
b2_j_len: .db 10,  8,   6,   5,   3,   3,   7
b2_gen_jit_ed0:
	tma #4
	pha
	lda #BK_EDATA0
	tam #4
	tii b2_jit_tpl, $8240, 30
	tii b2_jit_tia, $825E, 7
	stz .jt+3
	lda #$83
	sta .jt+4
	lda #$20
	sta <t2
	lda #$10
	sta <t3
.sh_lp:	ldy #5
	jsr .em_y
	clx
.by_lp:	stx $8241
	stx $824B
	stx $8251
	txa
	ora <t2
	tay
	lda $8000,y
	sta $8246
	sta <t5
	txa
	and #$0F
	ora <t3
	tay
	lda $8100,y
	beq .m_z
	cmp #$FF
	beq .c2
	sta $8244
	sta $8254
	cly
	lda #$09
	sta $8245
	lda <t5
	bne .emit
	iny
	bra .emit
.c2:	lda #$82
	ldy #$FF
	pha
	txa
	bra .rle
.m_z:	lda #$80
	cly
	pha
	txa
	ora <t2
.rle:	sta $825F
	pla
	sta $8260
	sty <t4
	stx <t0
.c2_l:	inx
	cpx #32
	bcs .c2_d
	txa
	and #$0F
	ora <t3
	tay
	lda $8100,y
	cmp <t4
	beq .c2_l
.c2_d:	txa
	sec
	sbc <t0
	and #$FE
	beq .c2_1
	sta $8263
	clc
	adc <t0
	dec a
	tax
	ldy #6
	bra .emit
.c2_1:	ldx <t0
	lda <t4
	beq .mz_1
	ldy #2
	bra .emit
.mz_1:	ldy #4
	lda <t5
	beq .emit
	lda #$A9
	sta $8245
	dey
.emit:	jsr .em_y
	inx
	cpx #32
	bcs .by_dn
	jmp .by_lp
.by_dn:	lda <t3
	clc
	adc #$20
	sta <t3
	lda <t2
	clc
	adc #$40
	sta <t2
	cmp #$E0
	bcs .sh_dn
	jmp .sh_lp
.sh_dn:	lda #$4C                ; jmp ac_skip32_p0 (advances +192 -> +224 & rts)
	sta $825B
	ldy #5
	jsr .em_y
	pla
	tam #4
	rts
.em_y:	lda b2_j_src,y
	sta .jt+1
	lda b2_j_len,y
	sta .jt+5
	tay
.jt:	tii $8240, $8300, 10
	tya
	clc
	adc .jt+3
	sta .jt+3
	bcc .em_x
	inc .jt+4
.em_x:	rts

b2_run_jit_ed0:
	rts
b2_d0_pre_split2:
	lda SPLITN
	cmp #2
	bcc .d0p_s2
	jmp .d0p_w4
.d0p_s2:lda <t4
	pha
	lda n0_cur
	pha
	lda mvar_cur
	pha
	lda last_dx_neg
	bne .d0p_mv
	lda n0_cur
	cmp #255
	beq .d0p_pop
	inc n0_cur
.d0p_mv:lda #2
	jsr ac_mvar_ahead
	sta mvar_cur
.d0p_lp:lda #1
	sta <t6
	jsr b2_blast_dn0_near
	lda #BK_AC
	tam #3
	lda AC_D0_OK
	cmp #6
	bcs .d0p_pop
	lda FRAMES
	cmp lastrf
	bne .d0p_pop
	lda SPLITN
	cmp #2
	bcc .d0p_lp
.d0p_pop:
	pla
	sta mvar_cur
	pla
	sta n0_cur
	pla
	sta <t4
	lda SPLITN
	cmp #2
	bcs .d0p_w4
	lda #4
	sta <t6
	lda prev_used_pool
	beq .d0p_ok
	lda AC_PN_BASE_ST
	ldx AC_PN_BASE_BAT
	cpx ac_live_pn_b
	bcc .d0p_clb
	cpx ac_live_pn_e
	bcc .d0p_wt
	bra .d0p_sc
.d0p_clb:
	cmp ac_live_pn_b
	bcc .d0p_sc
	lda ac_live_pn_b
.d0p_sc:sec
	sbc AC_PN_BASE_BAT
	bcc .d0p_wt
	cmp ac_vram_pn_ok
	bcc .d0p_wt
	beq .d0p_wt
	cmp <t4
	bcs .d0p_ok
	sta <t4
.d0p_ok:sec
	rts
.d0p_w4:lda #4
	sta <t6
.d0p_wt:clc
	rts

bank2_end:
