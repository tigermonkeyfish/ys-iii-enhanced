
FRAMES     = $2241      ; VBlank counter
SCENE      = $207C      ; current scene ID
AREA       = $2F9C      ; active area block (32 in Forest)
LOCKB      = $2025      ; bit 3: room-change dark span
WINDOW     = $36D6      ; non-zero during menus, Run pause, dialog, or scripted holds
CAMX       = $2D0C      ; camera X (s16)
PASS       = $339F      ; renderer pass counter
PHC        = $37B6      ; cloud/animation pass counter (mvar increments when (PHC+1)&3==0)
BXRV       = $2D08      ; BXR shadow latched at VBlank with PASS
ZERO09     = $2D09      ; zero shadow (0 in non-BYR scenes)
FINEX      = $2D10      ; camera fine X (CAMX & 7)
ALLOCEND   = $40B3      ; VRAM allocator end pages (bank $80 at MPR2, max 48 entries)
FINEADC    = $4CC3      ; bank $80 at MPR2: object draw fine-X operand site ($4CC4 = low byte)
ROWCNT     = $6CCF      ; bank $81 at MPR3: row counter (0 on pass's first row)
OP_MAWRLO  = $6C85      ; bank $81 at MPR3: compositor VRAM write address
OP_MAWRHI  = $6C87
OP_NEARPTR = $6CE6      ; bank $81 at MPR3: near row map pointer
OP_NEARLO  = $6CF2
OP_NEARH0  = $6CF7
OP_NEARHI  = $6CF9
OP_MIDPTR  = $6D0B      ; bank $81 at MPR3: mid variant pointer ($D000/$20/$40/$60)
OP_MIDLO   = $6D11
OP_MIDHI   = $6D18
OP_FARPTR  = $6D2A      ; bank $81 at MPR3: far map pointer ($912A or $9621)
OP_FARLO   = $6D2E
OP_FARHI   = $6D35
HOOKSITE   = $6CD4      ; bank $81 at MPR3 ($8CD4 at MPR4): pass counter site
GAMEBANK   = $81
ROWGAME    = $5FFF      ; disc_boot's rowgame flag
ZPPROP     = $59
ZPMODE     = $55        ; ZP $55: scroll mode ($2C target)
VDCREG     = $F7        ; VDC register select shadow
SATF       = $B1        ; ZP: bit 1 set from sprite request until VBlank latches buffer
SPLITS     = $F3
SPLITN     = $4B4B
IDR        = $1402      ; HuC6280 interrupt disable register (bit 1: IRQ1/VDC disabled)
TIMER      = $0C00
CD_READ    = $E009      ; BIOS cd_read entry

SMAIN      = $F7
SLOAD      = SMAIN - 4

COLDBANK   = $79
COLDSEC    = 12004
COLDSECS   = 4
COLD2BANK  = $7C
COLD2SEC   = 12104

	.ifndef PARTNER_32XY
PARTNER_32XY = 0
	.endif

POOLT      = $740       ; 192 contiguous tiles ($740-$7FF); $740-$771 saved on setup & restored on exit
POOLPG     = $74        ; ALLOCEND >= $74 collides with pool (Scene 43)
POOLPG2    = $64        ; ALLOCEND >= $64 collides with double pool ($640-$6FF + $740-$7FF, Scenes 44 & 45)
NROWBANK   = $70        ; TB_NROW ($8000..$97FF) + SH_SNAP_B1 ($9940..$9D5F at MPR4, $D940..$DD5F at MPR6)
SHBANK     = $72        ; Shift LUT + VRAM backup + far BAT tables
TBANK      = $69        ; Tables bank ($6000-$7FFF at MPR3 during row0/setup)
MAXSLOTS   = 192        ; 6 banks ($6A..$6F) = 1536 tiles >= 8 * 192 = 1536 phase-major tiles (ph 0..7)
SLOT_PLAIN = MAXSLOTS   ; sentinel for L==R

TB_NMAP    = $6000
TB_NWLO    = $7000      ; 128 B: pre-resolved near BAT lo byte
TB_NWHI    = $7080      ; 128 B: pre-resolved near BAT hi byte
TB_MW      = $7100      ; 1584 B: 4 vars * 6 rows * 33 cols * 2 (interleaved BAT lo, hi)
tmp_prop   = $7730
TB_ROW66   = $77B0      ; 66 B ($77B0..$77F1): scratch row / cold tag buffer in unused TBANK tail
tmp_far    = $7800      ; 512 B: copied far map (16 * 32)
pair_l     = $7A00      ; 192 B: left tile index for slot s
pair_r     = $7AC0      ; 192 B: right tile index for slot s (ends $7B80)
TB_UNIF    = $7C00

SH_BASE    = $6000      ; SHL[1..7] at $6000..$66FF, SHR[1..7] at $6700..$6DFF
SH_VSAVE   = $6E00      ; 1600 B: original VRAM tiles $740-$771 ($6E00..$743F)
SH_FW      = $7440
SH_SNAP    = $7940      ; 1056 B: 16 rows * 66 B fast BAT snapshot (at MPR6 $D940..$DD5F)
SH_G4      = $7D60      ; 192 B: cold_setup scratch for 4-col mask (at MPR6 $DD60..$DE1F)
SH_VISPRE  = $7D60      ; 192 B: runtime prebuilt slot visibility (at MPR6 $DD60..$DE1F; aliases SH_G4 after setup)
SH_VISCUR  = $7E20      ; 192 B: runtime active slot visibility (at MPR6 $DE20..$DEDF)
cur_tile   = $7EE0
SH_VRLO    = $7F00      ; 192 B: page-aligned (($740+x)<<4)&$FF table (MPR6 $DF00..$DFBF)
BLK_MASK   = $7800      ; 2048 B (16 * 128): per-(row,n0) 8-group patch mask built by cold_setup in TBANK ($7800..$7FFF)
B6F_FW0    = $94C0      ; 1280 B in bank $6F (MPR4, $94C0..$99BF): unshifted far BAT (10 rows * 64 cols * 2 B) for fph==0
B6F_MW0    = $99C0      ; 1584 B in bank $6F (MPR4, $99C0..$9FEF): unshifted mid BAT (4 vars * 6 rows * 66 B) for mph==0
cur_L      = $7FC0      ; 32 B scratch in SHBANK tail
cur_R      = $7FE0      ; 32 B scratch in SHBANK tail (ends $8000)

OWNBATCLEAN = 1
	.include "stubsyms.inc"

vsel	.macro
	lda #\1
	sta <VDCREG
	sta $0000
	.endm

	.bank 0
	.org $A000

; ---- Entry Jump Table (first 7 entries must be JMP as required by mkdisc.py) ----
	jmp rowent              ; 0 (+$00) row compositor hook
	jmp satbody             ; 1 (+$03) before sprite DMA (IRQ disabled)
	jmp modent              ; 2 (+$06) area load init (A = dgen)
	jmp idlework            ; 3 (+$09) idlework (WaitVBlank)
	jmp norts               ; 4 (+$0C) idlelate
	jmp lateup              ; 5 (+$0F) lateup (WaitVBlank when pass already crossed VBlank)
	jmp leave
	jmp norts               ; 7 (+$15) vacate
	jmp hook                ; 8 (+$18) PASS / BXRV atomic hook

magic:	.db $5A, $A5
eng:	.db 0                   ; 1 when engaged on current eroom
eroom:	.db 0
hooked:	.db 0                   ; 1 when HOOKSITE patched
hsav_ok:.db 0                   ; 1 when hsav/fsav valid
hsav:	.ds 3                   ; original bytes at HOOKSITE
fsav:	.db 0                   ; original operand at FINEADC+1
mwr_cur:.db $5A                 ; current VDC MWR low byte ($50 or $5A)
gap:	.db 0
pm:	.db 0                   ; 0 = untouched / stand-down, 1 = smoothed pass
hv:	.db 0                   ; BXRV (0..7) for current pass
own:	.db 0                   ; 1 when row0 took over all rows of pass
n0:	.db 0                   ; (CAMX + 16) >> 3
dn:	.db 0                   ; (CAMX + 16) & 7
mph:	.db 0                   ; mid target phase (0..7)
fph:	.db 0                   ; far target phase (0..7)
fc0:	.db 0
mvar:	.db 0                   ; mid cloud variant (0..3)
nm:	.db 0                   ; mid slot count
nf:	.db 0                   ; far slot count
ntot:	.db 0                   ; total slots (nm + nf <= 192)
um_cnt:	.db 0                   ; last mid slots uploaded
uf_cnt:	.db 0                   ; last far slots uploaded
lastrf:	.db 0                   ; FRAMES at row0
upl:	.db 0                   ; 1 when idlework/lateup has upload pending
misstop:.db 0
far_r12:.db 0
far_r9:	.db 0
far_r7:	.db 0
tm_per:	.db 116

inval_blk:
b_mval:	.db 0, 0
b_fval:	.db 0, 0
b_nval:	.db 0, 0
buf_mw_ok:.db 0, 0
buf_mw0l:.db 0, 0
buf_mw0h:.db 0, 0
mid_dirty:.db 0
far_dirty:.db 0
mid_bat_pend:.db 0
far_bat_pend:.db 0
ps_f0_pend:.db 0
did_flip:.db 0
s2_ok:	.db 0
s2_tim:	.db 0
s2_rem:	.db 0
mid_cur:.db 0
far_cur:.db 0
far_cur_a0:.db 0
far_cur_a:.db 0
far_cur_b:.db 0
vb_seen:.db 0
snap0_m_ok:.db 0
snap0_mb0:.db 0
snap0_f_ok:.db 0
snap1_m_ok:.db 0
snap1_mb0:.db 0
snap1_f_ok:.db 0
vb_exact_ok:.db 0
prev_cam_ok:.db 0
vis_pm_ok:.db 0
vis_pf_ok:.db 0
vis_cm_ok:.db 0
vis_cf_ok:.db 0
vis_pf_all1:.db 0
vis_cf_all1:.db 0
sp1_m_ok:.db 0
sp1_f_ok:.db 0
INVAL_LEN = * - inval_blk
prev_camx_lo:.db 0
prev_camx_hi:.db 0
cam_dir:.db 0                   ; 0=still, 1=right (+), 2=left (-)
last_move_dir:.db 1             ; 1=right, 2=left (persists across standstill)
next_n0:.db 0
next_fn0:.db 0
next_fc0:.db 0
next_mvar:.db 0
vis_pm_n0:.db 0
vis_pm_mv:.db 0
vis_pf_n0:.db 0
vis_pf_fc:.db 0
vis_cm_n0:.db 0
vis_cm_mv:.db 0
vis_cf_n0:.db 0
vis_cf_fc:.db 0
chk_mn0:.db $FF
chk_mvar:.db $FF
chk_fn0:.db $FF
chk_fc0:.db $FF

vb_tm:	.db 0
vbt_lim:.db 13
allow_s1:.db 0
pause_hud:.db 0
spec_up:.db 0                   ; 1 during speculative dn==0/fph==0 pre-staging (never increments misstop)
last_sh_fc0:.db $FF             ; last cleanly uploaded SH_FW fc0 ($FF = dirty)
snap0_mn0:.db 0
snap0_mvar:.db 0
snap1_mn0:.db 0
snap1_mvar:.db 0
snap0_fn0:.db 0
snap0_fc0:.db 0
snap1_fn0:.db 0
snap1_fc0:.db 0
sent_mph:.db $FF                ; phase currently queued/uploaded in [0..mid_cur)
sent_fph:.db $FF                ; phase currently queued/uploaded in [nm..far_cur)
last_mph:.db $FF                ; last cleanly uploaded mid phase ($FF = dirty)
last_fph:.db $FF                ; last cleanly uploaded far phase ($FF = dirty)

; Double-buffer BAT cache keys (independent of non-zero mph/fph; tracks phase==0 unshifted toggle!)
b_mn0:	.db 0, 0
b_mvar:	.db 0, 0
b_mph0:	.db $FF, $FF
b_fn0:	.db 0, 0
b_fc0:	.db 0, 0
b_fph0:	.db $FF, $FF
b_nn0:	.db 0, 0
bset_m:	.db 0
bset_f:	.db 0
next_mb0:.db 0
next_fb0:.db 0
sv_n0:	.db 0
sv_solid:.db 0
all_near_r0:.db 16
row_mode:.ds 16                 ; 0=all-BG, 1=sparse-near (mostly BG), 2=dense-near (mostly near)

; Setup-captured operands
is_43:	.db 0
use_dp:	.db 0
cur_buf:.db 0
sav64:	.db 0
p_mph:	.db $FF, $FF
p_mkey:	.db $FF, $FF            ; cached (n0<<2)|mvar in Pool 0 / Pool 1 for Sc43 partial vis upload
p_fph:	.db $FF, $FF            ; cached Far phase (0..7) in Pool 0 ($740) / Pool 1 ($640)
p_fn0:	.db $FF, $FF            ; cached Far visibility n0 in Pool 0 / Pool 1
p_fc0:	.db $FF, $FF            ; cached Far visibility fc0 in Pool 0 / Pool 1
p_fdone:.db 0, 0                ; completed Far bands (0..3) in Pool 0 / Pool 1
mw0l:	.db 0
mw0h:	.db 0
nblo:	.db 0
nbhi:	.db 0
nbhi0:	.db 0
mblo:	.db 0
mbhi:	.db 0
fblo:	.db 0
fbhi:	.db 0
fptrl:	.db 0
fptrh:	.db 0

; Scratch variables (t0, t1 required by modsig.inc convention)
t0:	.db 0
t1:	.db 0
t2:	.db 0
t3:	.db 0
t4:	.db 0
t5:	.db 0
t6:	.db 0
t7:	.db 0
v0:	.db 0
v1:	.db 0
m_off0:	.db 0
m_off1:	.db 0
mw2_0:	.db 0
mw2_1:	.db 0
hud_exact_ok:.db 0
hud_exact_tm:.db 0
hud_exact_fr:.db 0
hud_tent:    .db 0
prev_sp:.db 0
savb:	.db 0
byl:	.ds 2
byh:	.ds 2
shown:	.db 0
shown_ok:.db 0
in_ownrows:.db 0
far_s1_t:.db 78
far_s1_tbl:.db 43, 47, 50, 54, 58, 61, 65, 68, 72, 75, 78
pb_rlim:.db $FF
inc_blk:
p0_m_act:.db 0
p0_mb0:	.db 0
p0_mn0:	.db 0
p0_mvar:.db 0
p0_mrow:.db 0
p1_m_act:.db 0
p1_mb0:	.db 0
p1_mn0:	.db 0
p1_mvar:.db 0
p1_mrow:.db 0
mid_b6f:.db 0
p0_f_act:.db 0
p0_fn0:	.db 0
p0_fc0:	.db 0
p0_frow:.db 0
p1_f_act:.db 0
p1_fn0:	.db 0
p1_fc0:	.db 0
p1_frow:.db 0
pdo_m_ok:.ds 2
pdo_mn0:.ds 2
pdo_mvar:.ds 2
pdo_mb0:.ds 2
pdo_mrow:.ds 2
pdo_f_ok:.ds 2
pdo_fn0:.ds 2
pdo_fc0:.ds 2
pdo_fb0:.ds 2
pdo_frow:.ds 2
INC_BLK_LEN = * - inc_blk

	.include "modsig.inc"
sigbanks:	.db SHBANK, COLDBANK, 0
c79_ok:	.db 0
c79_ac_saved:.db 0
ac_chk:	.db 0
ac_ok:	.db 0
ac_tag_blk:
ac_e0_bits: .ds 15
ac_vf_ok:   .db 0
scd_s1_ok:  .db 0
scd_78_ok:  .db 0
scd_odd_ok: .db 0
scd_6e_ok:  .db 0
far_direct_bk:.db 0
mid_r2:     .db 0
mid_r4:     .db 0
AC_TAG_LEN = * - ac_tag_blk
far_direct_lo:.db 0
far_direct_hi:.db 0
ac_cur_slot:.db 0
ws_f0:      .db 0
in_bat_flush:.db 0
prev_pal_nz:.db 0

; Constant bank / offset lookup tables
tbank_list:	.db $6A, $6B, $6C, $6D, $6E, $6F, $71
voff2_lo:	.db 0, <(396), <(792), <(1188)
voff2_hi:	.db 0, >(396), >(792), >(1188)
row66_lo:	.db <(0), <(66), <(132), <(198), <(264), <(330)
row66_hi:	.db >(0), >(66), >(132), >(198), >(264), >(330)
r64_lo:		.db <($000), <($040), <($080), <($0C0), <($100), <($140), <($180), <($1C0), <($200), <($240), <($280), <($2C0), <($300), <($340), <($380), <($3C0)
r64_hi:		.db >($000), >($040), >($080), >($0C0), >($100), >($140), >($180), >($1C0), >($200), >($240), >($280), >($2C0), >($300), >($340), >($380), >($3C0)
snap_lo:	.db <($D940+0*66), <($D940+1*66), <($D940+2*66), <($D940+3*66), <($D940+4*66), <($D940+5*66), <($D940+6*66), <($D940+7*66), <($D940+8*66), <($D940+9*66), <($D940+10*66), <($D940+11*66), <($D940+12*66), <($D940+13*66), <($D940+14*66), <($D940+15*66)
snap_hi:	.db >($D940+0*66), >($D940+1*66), >($D940+2*66), >($D940+3*66), >($D940+4*66), >($D940+5*66), >($D940+6*66), >($D940+7*66), >($D940+8*66), >($D940+9*66), >($D940+10*66), >($D940+11*66), >($D940+12*66), >($D940+13*66), >($D940+14*66), >($D940+15*66)
bmsk_lo:	.db <(BLK_MASK+0*128), <(BLK_MASK+1*128), <(BLK_MASK+2*128), <(BLK_MASK+3*128), <(BLK_MASK+4*128), <(BLK_MASK+5*128), <(BLK_MASK+6*128), <(BLK_MASK+7*128), <(BLK_MASK+8*128), <(BLK_MASK+9*128), <(BLK_MASK+10*128), <(BLK_MASK+11*128), <(BLK_MASK+12*128), <(BLK_MASK+13*128), <(BLK_MASK+14*128), <(BLK_MASK+15*128)
bmsk_hi:	.db >(BLK_MASK+0*128), >(BLK_MASK+1*128), >(BLK_MASK+2*128), >(BLK_MASK+3*128), >(BLK_MASK+4*128), >(BLK_MASK+5*128), >(BLK_MASK+6*128), >(BLK_MASK+7*128), >(BLK_MASK+8*128), >(BLK_MASK+9*128), >(BLK_MASK+10*128), >(BLK_MASK+11*128), >(BLK_MASK+12*128), >(BLK_MASK+13*128), >(BLK_MASK+14*128), >(BLK_MASK+15*128)

ph_glo:		.ds 8
ph_ghi:		.ds 8                   ; phase base index hi (ph = 0..7)

norts:	rts

; ---- VDC MWR Helpers (always preserve <VDCREG under php/sei) ----
mwr50:	lda #$50
	cmp mwr_cur
	bne set_mwr
	rts
mwr5a:	lda #$5A
	cmp mwr_cur
	bne set_mwr
	rts
mwr5a_force:
	lda #$5A
set_mwr:
	sta mwr_cur
	php
	sei
	st0 #9
	sta $0002
	st2 #$00
	lda <VDCREG
	sta $0000
	plp
	rts

; ---- Area Load Init (entry 2, A = dgen) ----
modent:	ldx #upl - eng
.mz:	stz eng,x
	dex
	bpl .mz
	stz savb
	stz sav64
	stz shown_ok
	stz c79_ac_saved
	stz sdone
	stz prev_pal_nz
	jsr mwr5a_force
ensure_c79:
	pha                     ; preserve A = dgen across ensure_c7c
	jsr ensure_c7c          ; guarantee Bank 2 ($7C) is resident first
	pla
	jsr sigkeep             ; A = dgen; carry clear -> SHBANK & COLDBANK intact
	bcc .c79_ret
	stz c79_ok
	stz sdone
	tma #4
	pha
	lda #COLDBANK
	tam #4
	lda #$1B                ; c7c_ensure_c79 in Bank 2 ($7C)
	jsr call_7c
	pla
	tam #4
.c79_ret:rts
c79_rdy_b0:
	inc c79_ok
	jsr $8000               ; cold_build_shlut into SHBANK ($72)
	jmp sigsave
load_c79_cd:
	lda #COLDBANK
	ldx #<COLDSEC
	ldy #>COLDSEC
	jsr load_cd_bank
	bne .lc_x
	jmp chk_c79_sig         ; returns Z=1 iff "I32A" valid
.lc_x:	rts
ensure_c7c:
	tma #6
	pha
	lda #COLD2BANK
	tam #6
	ldx #3
.s7c:	lda $C01E,x
	cmp c7c_want,x
	bne .s7c_e
	dex
	bpl .s7c
.s7c_e:	pla
	tam #6
	txa
	bmi .s7c_x              ; X=$FF -> all 4 bytes matched!
	lda #COLD2BANK
	ldx #<COLD2SEC
	ldy #>COLD2SEC
	jmp load_cd_bank
.s7c_x:	rts

chk_c79_sig:
	ldx #3
.c79s:	lda $8039,x
	cmp c79_want,x
	bne .c79x
	dex
	bpl .c79s
	inx                     ; X=$FF -> 0, sets Z=1 (1 B vs lda #0 2 B!)
.c79x:	rts
c79_want: .db "I32A"

load_cd_bank:
	sta .lcb_b+1
	stx .lcb_l+1
	sty .lcb_h+1
	tma #3
	pha
	ldx #7
.svz:	lda <$F8,x
	pha
	dex
	bpl .svz
.lcb_b:	lda #COLDBANK
	tam #3
	stz <$FC
.lcb_h:	lda #>COLDSEC
	sta <$FD
.lcb_l:	lda #<COLDSEC
	sta <$FE
	lda #1
	sta <$FF
	lda #COLDSECS
	sta <$F8
	stz <$FA
	lda #$60
	sta <$FB
	jsr CD_READ
	tay
	clx
.rsz:	pla
	sta <$F8,x
	inx
	cpx #8
	bcc .rsz
	pla
	tam #3
	tya
	rts

call_7c:
	sta .c7cj+1
	tma #6
	pha
	lda #COLD2BANK
	tam #6
.c7cj:	jsr $C000
	pla
	tam #6
	rts
c7c_want: .db "ILB3"

leave:	lda eng
	beq .nf
	jsr disengage_leave
	bra .lv_end
.nf:	jsr exit_vdc
	stz own
.lv_end:stz gap
	jmp sigsave

hook:	phy
	php
	sei
	lda pm
	beq .off
	lda hv
	sta BXRV
	bra .cnt
.off:	stz BXRV
.cnt:	inc PASS
	plp
	ply
	rts

; ---- Fine-X Object Suppression (patch/restore FINEADC+1 dynamically) ----
sprop:	lda hsav_ok
	beq sp_x
	lda FINEADC+2
	cmp #>FINEX
	bne sp_x
	lda FINEX
	cmp hv
	bne sp_rest
	lda ZERO09
	bne sp_rest
	lda #<ZERO09
	sta FINEADC+1
	rts

sprest:	lda hsav_ok
	beq sp_x
	lda FINEADC+2
	cmp #>FINEX
	bne sp_x
sp_rest:lda fsav
	sta FINEADC+1
sp_x:	rts

hookin:	lda HOOKSITE
	cmp #$20
	bne .chk
	lda HOOKSITE+1
	cmp #<STUB_MHOOK
	bne .no
	lda HOOKSITE+2
	cmp #>STUB_MHOOK
	bne .no
	lda #1
	sta hooked
	clc
	rts
.chk:	lda HOOKSITE+1
	cmp #<PASS
	bne .no
	lda HOOKSITE+2
	cmp #>PASS
	bne .no
	tii HOOKSITE, hsav, 3
	lda FINEADC+1
	cmp #<FINEX
	bne .no
	sta fsav
	lda FINEADC+2
	cmp #>FINEX
	bne .no
	lda #1
	sta hsav_ok
	sta hooked
	lda #$20
	sta HOOKSITE
	lda #<STUB_MHOOK
	sta HOOKSITE+1
	lda #>STUB_MHOOK
	sta HOOKSITE+2
	clc
	rts
.no:	sec
	rts

unhook:	lda hsav_ok
	beq .done
	tma #4
	pha
	lda #GAMEBANK
	tam #4
	lda $8CD4
	cmp #$20
	bne .r
	lda $8CD5
	cmp #<STUB_MHOOK
	bne .r
	lda $8CD6
	cmp #>STUB_MHOOK
	bne .r
	tii hsav, $8CD4, 3
.r:	pla
	tam #4
	stz hooked
.done:	rts

allocchk:
	jsr ac_detect
	lda #POOLPG
	ldx ac_ok
	beq .ac_lim
	lda #POOLPG2
.ac_lim:sta .ac_cmp+1
	clx
.l:	lda ALLOCEND,x
	beq .ok
.ac_cmp:cmp #POOLPG
	bcs .no
	inx
	cpx #48
	bne .l
.ok:	clc
	rts
.no:	sec
	rts

; ---- Invalidate BAT & upload caches ----
inval_caches:
	ldx #INVAL_LEN - 1
.z:	stz inval_blk,x
	dex
	bpl .z
	ldx #INC_BLK_LEN - 1
.zi:	stz inc_blk,x
	dex
	bpl .zi
	lda #$FF
	sta last_mph
	sta last_fph
	sta last_sh_fc0
	sta sent_mph
	sta sent_fph
	sta chk_mn0
	sta chk_fn0
	sta p_mph
	sta p_mph+1
	sta p_fph
	sta p_fph+1
	stz shown_ok
	stz hud_exact_ok
	stz hud_tent
	rts

byrsave:
	lda $4AE0
	and #1
	sta shown
	inc shown_ok
	lda savb
	bne .bs_x
	inc savb
	tii $4AF6, byl, 4
.bs_x:	rts

byrback:
	stz shown_ok
	lda savb
	beq .bb_x
	stz savb
	tii byl, $4AF6, 4
.bb_x:	rts

exit_vdc:
	jsr mwr5a_force
	jsr sprest
	jsr byrback
	stz BXRV
	stz pm
	stz upl
	rts

ac_inval_tags:
	ldx #AC_TAG_LEN - 1
.am:	stz ac_tag_blk,x
	dex
	bpl .am
	rts

ac_detect:
	lda ac_chk
	bne .ad_dn
	inc ac_chk
	stz ac_ok
	lda $1AFF
	cmp #$51
	bne .ad_dn
	lda #$5A
	sta $1A02
	cmp $1A02
	bne .ad_dn
	lda #$A5
	sta $1A02
	cmp $1A02
	bne .ad_dn
	inc ac_ok
.ad_dn:	rts

standdown_full:
	jsr standdown
rest_v64_if_sav:
	lda sav64
	beq .sf_r
	lda #$03
	jmp call_7c
.sf_r:	rts

standdown:
	lda pm
	ora savb
	ora shown_ok
	bne .sd_go
	lda mwr_cur
	cmp #$5A
	beq .sd_r
.sd_go:	jsr wait_split2
	jsr exit_vdc
	jmp inval_caches
.sd_r:	rts

; ---- Full Disengage (restore VRAM $640-$6FF & $740-$771, zero $772-$7FF, clean BAT, unhook) ----
disengage_leave:
	jsr wait_split2
	jsr exit_vdc
	stz own
	jsr unhook
	jsr rest_v64_if_sav
	lda #$36                ; cold_restore_vram + clean_bat in $79
	jsr call_79
	stz eng
	stz eroom
	stz prev_pal_nz
	jsr ac_inval_tags
	jmp inval_caches

wait_split2:
	php
	pla
	bit #$04
	bne .ws_ok
	lda FRAMES
	sta ws_f0
.ws_lp:	lda SPLITN
	cmp #2
	beq .ws_ok
	lda FRAMES
	sec
	sbc ws_f0
	cmp #2
	bcc .ws_lp
.ws_ok:	rts

disengage_row:
	jsr disengage_leave
	php
	sei
	st0 #0
	lda OP_MAWRLO
	sta $0002
	lda OP_MAWRHI
	sta $0003
	vsel 2
	plp
	rts

istarget:
	lda <ZPMODE
	cmp #$2C
	bne .no
	lda SCENE
	cmp #43
	bcc .no
	beq .yes
	cmp #46
	bcs .no
	jsr ac_detect
	lda ac_ok
	beq .no
.yes:	clc
	rts
.no:	sec
	rts

; ---- Row Compositor Entry (entry 0) ----
rowent:	lda ROWCNT
	beq .r0
	lda own
	beq .ret_sec
	clc
	rts
.ret_sec:
	sec
	rts

.r0:	stz own
	lda #1
	sta ROWGAME
	lda FRAMES
	sta lastrf
	stz upl

	jsr istarget
	bcs .non_target

	tsx
	lda LOCKB
	bit #$08
	beq .lit_or_idle

	lda eng
	beq .not_eng_dark
	cpx #SLOAD
	bne .chk_armed
	jsr disengage_row
.arm_gap_sec:
	lda #1
	sta gap
	stz pm
	stz STUB_T0OK
	sec
	rts

.not_eng_dark:
	cpx #SLOAD
	beq .arm_gap_sec
.wait_main_dark:
	lda gap
	beq .idle_sec
	bra .do_setup

.lit_or_idle:
	lda eng
	bne .chk_armed
	lda gap
	bne .do_setup
	jsr allocchk
	bcs .idle_sec
	lda WINDOW
	bne .idle_sec
	bra .do_setup

.do_setup:
	stz gap
	jsr allocchk
	bcs .idle_sec
	jsr setup_wrap
	bcs .idle_sec
.chk_armed:
	lda WINDOW
	bne .do_standdown
	jsr allocchk
	bcs .do_standdown
	jsr hookin
	bcs .do_standdown
	jmp active_pass

.do_standdown:
	jsr standdown_full
	stz STUB_T0OK
	sec
	rts

.non_target:
	stz gap
	lda eng
	beq .idle_sec
	tsx
	jsr chk_fade_hold
	bcc .nt_hold
	jsr disengage_row
	jsr mwr5a
	jsr sprest
.idle_sec:
	stz pm
	.if PARTNER_32XY
	lda STUB_CURBLK
	cmp #32
	bne .nt_ret
	lda SCENE
	cmp #46
	bcc .nt_ret
	cmp #48
	bcs .nt_ret
	stz ROWGAME
	lda #PARTNER_32XY
	sta STUB_CURMOD
	pla
	pla
	jmp STUB_ROWM
.nt_ret:
	.endif
	stz STUB_T0OK
	sec
.nt_hold:
	rts

chk_fade_hold:
	cpx #SLOAD
	beq .cfh_no
	tst #$08, LOCKB
	beq .cfh_no
	lda WINDOW
	bne .cfh_no
	ldx #95
	cla
.cfh_p:	ora $3C00,x
	dex
	bpl .cfh_p
	ldy prev_pal_nz
	sta prev_pal_nz
	bne .cfh_yes
	tya
	beq .cfh_no
.cfh_yes:
	lda #$80
	sta pm
	sta own
	stz ROWGAME
	stz upl
	stz STUB_T0OK
	jsr sprop
	clc
	rts
.cfh_no:stz prev_pal_nz
	sec
	rts

; ---- Compute dn, n0, mph, fph, fc0 from current CAMX (used by active_pass and prewarm) ----
calc_cam:
	lda CAMX
	clc
	adc #16
	sta t0                  ; v_lo
	lda CAMX+1
	adc #0
	sta t1                  ; v_hi
	bpl .vpos
	stz t0
	stz t1
.vpos:	lda t0
	and #7
	sta dn
	sta hv

	lda t1
	asl a
	asl a
	asl a
	asl a
	asl a
	sta t2
	lda t0
	lsr a
	lsr a
	lsr a
	ora t2
	sta n0

	; mph = (8 - dn) & 7
	lda #8
	sec
	sbc dn
	and #7
	sta mph

	lda is_43
	beq .far05
	lda mph
	sta fph
	stz fc0
	rts
.far05:
	lda dn
	sta t5
	jsr calc_far05_v
	sta fc0
	stx fph
	rts

; Compute far05 (fc0 in A, fph in X) from t1:t0 = v (>= 0) and t5 = v & 7. Clobbers t2, t3, t4.
calc_far05_v:
	lda t1
	lsr a
	sta t3
	lda t0
	ror a
	sec
	sbc t5
	sta t2
	lda t3
	sbc #0
	sta t3
	lda t2
	and #7
	tax
	lda t2
	lsr a
	lsr a
	lsr a
	sta t4
	lda t3
	asl a
	asl a
	asl a
	asl a
	asl a
	ora t4
	and #31
	cpx #0
	bne .cf05_nz
	clc
	adc #31
	and #31
.cf05_nz:
	rts

active_pass:
	lda FRAMES
	sta lastrf
	lda #1
	sta pm
	; Track camera step direction for idle bat_snap prebuild
	lda prev_cam_ok
	beq .cam_init
	lda CAMX
	sec
	sbc prev_camx_lo
	tay
	lda CAMX+1
	sbc prev_camx_hi
	bne .cam_nz
	tya
	beq .cam_st
.cam_nz:
	bmi .cam_lf
	lda #1
	sta last_move_dir
	bra .cam_sv
.cam_lf:
	lda #2
	sta last_move_dir
	bra .cam_sv
.cam_st:
	lda cam_dir
	beq .cam_sv
	cla
	bra .cam_sv
.cam_init:
	inc prev_cam_ok
	cla
.cam_sv:
	sta cam_dir
	lda CAMX
	sta prev_camx_lo
	lda CAMX+1
	sta prev_camx_hi
	; Keep STUB_T0OK = 1 so waitfix dispatches late passes to lateup (entry 5)
	jsr mwr50
	lda use_dp
	beq .ap_s64ok
	lda sav64
	bne .ap_s64ok
	cla
	jsr call_7c
.ap_s64ok:
	jsr calc_cam

	jsr calc_mvar
	jsr sprop

	lda OP_MAWRLO
	and #$7F
	sta buf_mw0l
	ora #$80
	sta buf_mw0l+1
	stz buf_mw0h
	lda #4
	sta buf_mw0h+1
	lda #1
	sta buf_mw_ok
	sta buf_mw_ok+1

	stz did_flip
	lda shown_ok
	bne .sh_ok
	inc did_flip
	jsr byrsave
.sh_ok:	jsr pick_cur_buf
	jsr ownrows

	lda #1
	sta own
	stz ROWGAME

	; Double-pool (use_dp != 0): defer off-screen Pool[cur_buf] upload to idlework/lateup AFTER satbody arms SATF=1!
	lda use_dp
	beq .ap_s43
	stz mid_dirty
	stz far_dirty
	stz mid_bat_pend
	stz far_bat_pend
	stz ps_f0_pend
	lda did_flip
	sta upl
	clc
	rts

.ap_s43:
	lda nm
	beq .mid_clr
	lda bset_m
	bne .mid_clr
	lda mph
	cmp sent_mph
	bne .mid_rst
	lda n0
	cmp chk_mn0
	bne .mid_rst
	lda mvar
	cmp chk_mvar
	beq .mid_chk
.mid_rst:
	lda mph
	sta sent_mph
	lda n0
	sta chk_mn0
	lda mvar
	sta chk_mvar
	stz mid_cur
.mid_chk:
	lda mid_cur
	cmp nm
	bcc .mid_need
.mid_clr:
	stz mid_dirty
	stz um_cnt
	bra .chk_fup
.mid_need:
	lda #1
	sta mid_dirty

.chk_fup:
	stz ps_f0_pend
	lda nf
	beq .far_clr
	lda all_near_r0
	cmp #7
	bcc .far_clr
	lda fph
	cmp sent_fph
	bne .far_rst
	lda n0
	cmp chk_fn0
	bne .far_rst
	lda fc0
	cmp chk_fc0
	beq .far_chk
.far_rst:
	lda fph
	sta sent_fph
	lda n0
	sta chk_fn0
	lda fc0
	sta chk_fc0
	jsr reset_far_curs
.far_chk:
	jsr chk_far_rem
	bcc .far_need
.far_clr:
	stz far_dirty
	bra .f_done_up
.far_need:
	lda #1
	sta far_dirty

.f_done_up:
	lda mid_dirty
	ora far_dirty
	ora mid_bat_pend
	ora far_bat_pend
	ora ps_f0_pend
	sta upl
	clc
	rts

reset_far_curs:
	lda far_r9
	sta far_cur_a
	lda far_r7
	sta far_cur_a0
	lda far_r12
	sta far_cur_b
	lda nm
	sta far_cur
	rts

chk_far_rem:
	lda far_cur_a
	cmp far_r7
	bcc .cfr_r
	lda far_cur_a0
	cmp ntot
	bcc .cfr_r
	lda far_cur_b
	cmp far_r9
	bcc .cfr_r
	lda far_cur
	cmp far_r12
.cfr_r:	rts

; ---- Own-Rows Compositor (cached per buffer across (n0, fc0, mvar)) ----
set_vmawr:
	php
	sei
	st0 #0
	lda v0
	sta $0002
	clc
	adc #$40
	sta v0
	lda v1
	sta $0003
	adc #0
	sta v1
	vsel 2
	plp
	rts

tia66_t2t3:
	lda t7
	beq tia66_mf
	lda #$6F
	tam #4
	jsr tia66_raw
	lda #COLDBANK
	tam #4
	rts
tia66_mf:
	lda use_dp
	beq tia66_raw
	lda cur_buf
	beq tia66_raw
	lda #COLD2BANK
	tam #4
	jsr c7c_tia66_p1 - $4000
	lda #COLDBANK
	tam #4
	rts
tia66_raw:
	lda t2
	sta .t66a+1
	clc
	adc #32
	sta .t66b+1
	lda t3
	sta .t66a+2
	adc #0
	sta .t66b+2
	lda t2
	clc
	adc #64
	sta .t66c+1
	lda t3
	adc #0
	sta .t66c+2
.t66a:	tia $8000, $0002, 32
.t66b:	tia $8020, $0002, 32
.t66c:	tia $8040, $0002, 2
	rts

; Execute 66-byte TII (<= 32 B/chunk) from (t66_a+1/+2) to (t66_a+3/+4)
tii66_do:
	lda t66_a+1
	clc
	adc #32
	sta t66_b+1
	lda t66_a+2
	adc #0
	sta t66_b+2
	lda t66_b+1
	adc #32
	sta t66_c+1
	lda t66_b+2
	adc #0
	sta t66_c+2
	lda t66_a+3
	clc
	adc #32
	sta t66_b+3
	lda t66_a+4
	adc #0
	sta t66_b+4
	lda t66_b+3
	adc #32
	sta t66_c+3
	lda t66_b+4
	adc #0
	sta t66_c+4
t66_a:	tii $8000, $D940, 32
t66_b:	tii $8020, $D960, 32
t66_c:	tii $8040, $D980, 2
	rts


; Keep shown when BAT & paired pool already match; flip shown ^= 1 whenever anything changes.
pick_cur_buf:
	lda use_dp
	beq .pcb_43
	lda #$15                ; c7c_pick_buf_44 in Bank 2 ($7C)
	jmp call_7c
.pcb_43:jmp pcb_43_tail

ownrows:
	inc in_ownrows

	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	jsr map_346

	jsr maybe_draw_mid
	jsr maybe_draw_far
	jsr maybe_half_b
	jsr $8009               ; cold_sync_vis (sync SH_VISCUR from SH_VISPRE or SH_SNAP)

	stz in_ownrows
	jmp rest_346

set_nrow_t0t1:
	txa
	asl a
	ora #$80
	sta t1
	lda n0
	asl a
	sta t0
	bcc .nr_ok
	inc t1
.nr_ok:	rts

tia66_near:
	ldx t4
	jsr set_nrow_t0t1
	lda t0
	sta t2
	lda t1
	sta t3
	lda #NROWBANK
	tam #4
	jsr tia66_raw
	lda #COLDBANK
	tam #4
	rts

tia66_snap:
	ldx t4
	lda far_direct_bk
	beq .ts_std
	tam #6
	lda snap_lo,x
	clc
	adc far_direct_lo
	sta t2
	lda snap_hi,x
	adc far_direct_hi
	sta t3
	jsr tia66_mf
	lda #SHBANK
	tam #6
	rts
.ts_std:
	lda snap_lo,x
	sta t2
	jsr snap_hi_t7
	sta t3
	beq .ts_0
	lda #$6F
	tam #6
	jsr tia66_raw
	lda #SHBANK
	tam #6
	rts
.ts_0:	jmp tia66_mf

snap_hi_t7:
	lda snap_hi,x
	ldy t7
	beq .sh_r
	php
	sec
	sbc #$0E
	plp
	ldy t7
.sh_r:	rts

build_snap_bg_then_near:
	lda t2
	sta t66_a+1
	lda t3
	bpl .bn_t3
	ldy t7
	beq .bn_t3
	ora #$40
.bn_t3:	sta t66_a+2
	ldx t4
	lda snap_lo,x
	sta t66_a+3
	sta .sn_w0+1
	sta .sn_w02+1
	sta .sn_w03+1
	sta .sn_w04+1
	clc
	adc #1
	sta .sn_w1+1
	sta .sn_w12+1
	sta .sn_w13+1
	sta .sn_w14+1
	jsr snap_hi_t7
	sta t66_a+4
	sta .sn_w0+2
	sta .sn_w02+2
	sta .sn_w03+2
	sta .sn_w04+2
	adc #0
	sta .sn_w1+2
	sta .sn_w12+2
	sta .sn_w13+2
	sta .sn_w14+2
	lda t7
	beq .bn_m6
	lda #$6F
	tam #6
	bra .bn_tii
.bn_m6:	lda mid_b6f
	beq .bn_tii
	lda #$6F
	tam #4
.bn_tii:jsr tii66_do
	lda #COLDBANK
	tam #4
	ldx t4
	lda bmsk_lo,x
	sta .bm1+1
	lda bmsk_hi,x
	sta .bm1+2
	txa
	clc
	adc #>TB_NMAP
	sta .bn_c32+2
	lda n0
	clc
	adc #32
	tay
	lda n0
	cmp #224
	bcs .bn_full
	lsr a
	tax
.bm1:	lda BLK_MASK,x
	bne .bn_has
.bn_c32:lda $6000,y
	bmi .sn_d0              ; col 32 ALSO transparent -> 0 Near cells in row!
	cla
	bra .bn_has
.sn_d0:	lda #SHBANK
	tam #6
	rts
.bn_full:
	lda #$FF
.bn_has:pha
	ldx t4
	jsr set_nrow_t0t1
	lda #NROWBANK
	tam #4
	lda t0
	sta .sn_lo+1
	sta .sn_lo2+1
	sta .sn_lo3+1
	sta .sn_lo4+1
	clc
	adc #1
	sta .sn_hi+1
	sta .sn_hi2+1
	sta .sn_hi3+1
	sta .sn_hi4+1
	lda t1
	sta .sn_lo+2
	sta .sn_lo2+2
	sta .sn_lo3+2
	sta .sn_lo4+2
	adc #0
	sta .sn_hi+2
	sta .sn_hi2+2
	sta .sn_hi3+2
	sta .sn_hi4+2
	ldx #64
	bra .g1_w3
.sn_a32:pla
	beq .sn_done
.bm1_g:	clx
.g1:	lsr a
	bcc .g1_sk
	pha
.g1_4:
.sn_hi:	lda $8001,x
	beq .g1_n1
.sn_w1:	sta $D941,x
.sn_lo:	lda $8000,x
.sn_w0:	sta $D940,x
.g1_n1:	inx
	inx
.sn_hi2:lda $8001,x
	beq .g1_n2
.sn_w12:sta $D941,x
.sn_lo2:lda $8000,x
.sn_w02:sta $D940,x
.g1_n2:	inx
	inx
.sn_hi3:lda $8001,x
	beq .g1_n3
.sn_w13:sta $D941,x
.sn_lo3:lda $8000,x
.sn_w03:sta $D940,x
.g1_n3:	inx
	inx
.g1_w3:
.sn_hi4:lda $8001,x
	beq .g1_nx
.sn_w14:sta $D941,x
.sn_lo4:lda $8000,x
.sn_w04:sta $D940,x
.g1_nx:	inx
	inx
	cpx #66
	beq .sn_a32
	pla
	beq .sn_done
	cpx #64
	bne .g1
	bra .sn_done
.g1_sk:	beq .sn_done
	pha
	txa
	clc
	adc #8
	tax
	pla
	cpx #64
	bne .g1
.sn_done:
	lda #COLDBANK
	tam #4
	lda #SHBANK
	tam #6
	rts

build_snap_near_then_bg:
	ldx t4
	jsr set_nrow_t0t1
	lda #NROWBANK
	tam #4
	lda t7
	beq .sb_pt
	lda #$6F
	tam #6
.sb_pt:	lda t0
	sta t66_a+1
	lda t1
	sta t66_a+2
	lda snap_lo,x
	sta t66_a+3
	sta .sb_w0+1
	sta .sb_w02+1
	sta .sb_w03+1
	sta .sb_w04+1
	clc
	adc #1
	sta .sb_w1+1
	sta .sb_hi+1
	sta .sb_w12+1
	sta .sb_hi2+1
	sta .sb_w13+1
	sta .sb_hi3+1
	sta .sb_w14+1
	sta .sb_hi4+1
	jsr snap_hi_t7
	sta t66_a+4
	sta .sb_w0+2
	sta .sb_w02+2
	sta .sb_w03+2
	sta .sb_w04+2
	adc #0
	sta .sb_w1+2
	sta .sb_hi+2
	sta .sb_w12+2
	sta .sb_hi2+2
	sta .sb_w13+2
	sta .sb_hi3+2
	sta .sb_w14+2
	sta .sb_hi4+2
	jsr tii66_do
	ldx t4
	lda bmsk_lo,x
	sta .bm2+1
	lda bmsk_hi,x
	sta .bm2+2
	txa
	clc
	adc #>TB_NMAP
	sta .sb_c32+2
	lda n0
	clc
	adc #32
	tay
	lda n0
	cmp #224
	bcs .sb_full
	lsr a
	tax
.bm2:	lda BLK_MASK,x
	bne .sb_has
.sb_c32:lda $6000,y
	bmi .sb_d32
	jmp .sb_done
.sb_d32:cla
	bra .sb_has
.sb_full:
	lda #$FF
.sb_has:pha
	lda t7
	bne .sb_k4
	lda mid_b6f
	beq .sb_k4
	lda #$6F
	tam #4
.sb_k4:	lda t2
	sta .sb_b0+1
	sta .sb_b02+1
	sta .sb_b03+1
	sta .sb_b04+1
	clc
	adc #1
	sta .sb_b1+1
	sta .sb_b12+1
	sta .sb_b13+1
	sta .sb_b14+1
	lda t3
	bpl .sb_t3
	ldy t7
	beq .sb_t3
	ora #$40
.sb_t3:	sta .sb_b0+2
	sta .sb_b02+2
	sta .sb_b03+2
	sta .sb_b04+2
	adc #0
	sta .sb_b1+2
	sta .sb_b12+2
	sta .sb_b13+2
	sta .sb_b14+2
	ldx #64
	bra .g2_w3
.sb_a32:pla
	beq .sb_done
.bm2_g:	clx
.g2:	lsr a
	bcc .g2_sk
	pha
.g2_4:
.sb_hi:	lda $D941,x
	bne .g2_n1
.sb_b1:	lda $8001,x
.sb_w1:	sta $D941,x
.sb_b0:	lda $8000,x
.sb_w0:	sta $D940,x
.g2_n1:	inx
	inx
.sb_hi2:lda $D941,x
	bne .g2_n2
.sb_b12:lda $8001,x
.sb_w12:sta $D941,x
.sb_b02:lda $8000,x
.sb_w02:sta $D940,x
.g2_n2:	inx
	inx
.sb_hi3:lda $D941,x
	bne .g2_n3
.sb_b13:lda $8001,x
.sb_w13:sta $D941,x
.sb_b03:lda $8000,x
.sb_w03:sta $D940,x
.g2_n3:	inx
	inx
.g2_w3:
.sb_hi4:lda $D941,x
	bne .g2_nx
.sb_b14:lda $8001,x
.sb_w14:sta $D941,x
.sb_b04:lda $8000,x
.sb_w04:sta $D940,x
.g2_nx:	inx
	inx
	cpx #66
	beq .sb_a32
	pla
	beq .sb_done
	cpx #64
	bne .g2
	bra .sb_done
.sb_sk:
.g2_sk:	beq .sb_done
	pha
	txa
	clc
	adc #8
	tax
	pla
	cpx #64
	bne .g2
.sb_done:
	lda #COLDBANK
	tam #4
	lda #SHBANK
	tam #6
	rts

; Draw mid rows 0..5 only when buffer cur_buf is stale for (n0, mvar, bset_m).
; When cur_buf is live on screen (did_flip == 0 and LOCKB.3 == 0), defer the 6-row BAT write
; to doupload_rem after Mid rows 0..5 finish scanning out (t >= 43)!
maybe_draw_mid:
	stz mid_bat_pend
	ldx cur_buf
	lda b_mval,x
	beq .need
	lda b_mn0,x
	cmp n0
	bne .need
	lda b_mvar,x
	cmp mvar
	bne .need
	lda b_mph0,x
	cmp bset_m
	bne .need
	rts
.need:	lda did_flip
	bne draw_mid_now
	tst #$08, LOCKB
	bne draw_mid_now
	inc mid_bat_pend
	rts

; Requires MPR3=TBANK, MPR4=COLDBANK, MPR6=SHBANK. Writes Mid rows 0..5 into cur_buf and marks b_mval.
prep_snap_mid:
	stz t7
	lda bset_m
	sta mid_b6f
prep_snap_mid_t7:
	lda n0
	sta t0
	lda mvar
	sta t1
	jmp $800C               ; cold_snap_mid: t7=0 -> SNAP0_MID (other/flip), t7=1 -> SNAP1_MID (shown/imm)!

draw_mid_now:
	jsr prep_snap_mid
	stz t7
draw_mid_tia:
	stz mid_bat_pend
	ldx cur_buf
	lda #1
	sta b_mval,x
	lda n0
	sta b_mn0,x
	lda mvar
	sta b_mvar,x
	lda bset_m
	sta b_mph0,x

	ldx cur_buf
	cly
	lda t7
	bne .m_st0
	lda pdo_m_ok,x
	beq .m_st0
	lda pdo_mn0,x
	cmp n0
	bne .m_st0
	lda pdo_mvar,x
	cmp mvar
	bne .m_st0
	lda pdo_mb0,x
	cmp bset_m
	bne .m_st0
	ldy pdo_mrow,x
.m_st0:	stz pdo_m_ok,x
	jsr set_v01_row_y
	ldx mvar
	lda bset_m
	bne .dm_mw0
	lda #<TB_MW
	ldy #>TB_MW
	bra .dm_mwa
.dm_mw0:lda #<B6F_MW0
	ldy #>B6F_MW0
.dm_mwa:clc
	adc voff2_lo,x
	sta mw2_0
	tya
	adc voff2_hi,x
	sta mw2_1
	lda t4
	cmp #6
	bcs .m_dn0
.m_snap:
	jsr set_vmawr
	ldx t4
	lda row_mode,x
	beq .ms_bg0
	jsr tia66_snap
	bra .ms_nx
.ms_bg0:lda mw2_0
	clc
	adc row66_lo,x
	sta t2
	lda mw2_1
	adc row66_hi,x
	sta t3
	lda bset_m
	bne .ms_b6f
	jsr tia66_mf
	bra .ms_nx
.ms_b6f:lda #$6F
	tam #4
	jsr tia66_raw
	lda #COLDBANK
	tam #4
.ms_nx:	inc t4
	lda t4
	cmp #6
	bne .m_snap
.m_dn0:	rts

; Draw far rows 6..(all_near_r0-1) only when buffer cur_buf is stale for (n0, fc0, bset_f).
maybe_draw_far:
	stz far_bat_pend
	lda all_near_r0
	cmp #7
	bcs .f_ok
	rts
.f_ok:	ldx cur_buf
	lda b_fval,x
	beq .need
	lda b_fn0,x
	cmp n0
	bne .need
	lda b_fc0,x
	cmp fc0
	bne .need
	lda b_fph0,x
	cmp bset_f
	bne .need
	rts
.need:	lda did_flip
	bne draw_far_now
	tst #$08, LOCKB
	bne draw_far_now
	inc far_bat_pend
	rts

prep_snap_far:
	lda n0
	sta t0
	lda fc0
	sta t1
	lda bset_f
	sta t7
	jmp $800F               ; cold_prep_snap_far: direct SCD hit or cold_snap_far!

draw_far_now:
.dfn_norm:
	jsr prep_snap_far
draw_far_tia:
	stz far_bat_pend
	ldx cur_buf
	lda #1
	sta b_fval,x
	lda n0
	sta b_fn0,x
	lda fc0
	sta b_fc0,x
	lda bset_f
	sta b_fph0,x
	ldy #6
	lda pdo_f_ok,x
	beq .f_st0
	lda pdo_fn0,x
	cmp n0
	bne .f_st0
	lda pdo_fc0,x
	cmp fc0
	bne .f_st0
	lda pdo_fb0,x
	cmp bset_f
	bne .f_st0
	ldy pdo_frow,x
.f_st0:	stz pdo_f_ok,x
	lda all_near_r0
draw_far_rows:
	sta .dfr_lim+1
	jsr set_v01_row_y
	lda bset_f
	sta t7
	tya
	cmp .dfr_lim+1
	bcs .f_dn0
.f_snap:
	jsr set_vmawr
	ldx t4
	lda row_mode,x
	beq .fs_bg0
	jsr tia66_snap
	bra .fs_nx
.fs_bg0:jsr load_far_t2t3
	jsr tia66_t2t3
.fs_nx:	inc t4
	lda t4
.dfr_lim:
	cmp #16
	bne .f_snap
.f_dn0:	stz far_direct_bk
	rts

set_v01_row_y:
	sty t4
	lda mw0l
	clc
	adc r64_lo,y
	sta v0
	lda mw0h
	adc r64_hi,y
	sta v1
	rts

load_far_t2t3:
	lda fc0
	asl a
	sta t2
	txa
	sec
	sbc #6
	lsr a
	sta t1
	cla
	ror a
	ora t2
	sta t0
	lda t7
	bne .lf_w0
	lda #<(SH_FW + $6000)
	ldx #>(SH_FW + $6000)
	bra .lf_go
.lf_w0:	lda #<B6F_FW0
	ldx #>B6F_FW0
.lf_go:	clc
	adc t0
	sta t2
	txa
	adc t1
	sta t3
	rts

maybe_half_b:
	lda all_near_r0
	cmp #16
	bcs hb_skip
	ldx cur_buf
	lda b_nval,x
	beq .hb_need
	lda b_nn0,x
	cmp n0
	beq hb_skip
.hb_need:
	lda #1
	sta b_nval,x
	lda n0
	sta b_nn0,x

	ldy all_near_r0
	jsr set_v01_row_y
.hb_row:
	jsr set_vmawr
	jsr tia66_near
	inc t4
	lda t4
	cmp #16
	bne .hb_row
hb_skip:
	rts

; ---- Sprite Table Body (entry 1, interrupts disabled on entry, BEFORE DVSSR / smb1 <$B1) ----
; Never waits or uploads here so satstub latches SAT/buffer before VBlank!
satbody:
	lda WINDOW
	beq .no_win
	jsr standdown
	stz STUB_T0OK
	rts
.no_win:
	jsr sprest
	lda eng
	beq .done_off
	lda pm
	bne .done_on
.done_off:
	jsr mwr5a
	stz STUB_T0OK
	rts
.done_on:
	lda savb
	beq .sb_r
	phy
	lda PASS
	and #1
	tax
	ldy shown
	lda byl,y
	sta $4AF6,x
	lda byh,y
	sta $4AF8,x
	ply
.sb_r:	rts

; ---- Idlework (entry 3, WaitVBlank when t0 == FRAMES, interrupts ON, $B1.1 == 1) ----
idlework:
	lda WINDOW
	beq .iw_ok
	lda pm
	ora sav64
	beq .iw_r0
	jmp standdown_full
.iw_ok:	lda eng
	beq .iw_r0
	lda pm
	beq .iw_r0
	bmi .iw_r0
	lda FRAMES
	cmp lastrf
	beq .iw_t0_ok
	bbs1 <SATF, .iw_t0_ok
	lda lastrf
	sta STUB_T0OK - 7       ; VBlank latched pass during waitfix entry: exit .wl without extra-frame spin
.iw_t0_ok:
	lda use_dp
	beq iw_vbt
	lda #$0C                ; c7c_idle_44 in Bank 2 ($7C)
	jmp call_7c
.iw_r0:	rts
iw_vbt:
	lda hud_exact_ok
	bne .iw_h1
	stz vbt_lim
	lda SPLITN
	cmp #2
	bne .iw_wh
	jsr sync_vb_exact
.iw_wh:	lda FRAMES
	sta lastrf
	jsr wait_hud_or_vb
	bcc .iw_h1
	rts
.iw_h1:	lda #13
	sta vbt_lim
iw_go:
	jsr prebuild_predict
	lda upl
	beq .iw_sync
	stz upl
	jsr doupload_rem
	lda FRAMES
	cmp lastrf
	bne .iw_ret
.iw_sync:
	jsr wait_s1_or_s2
	lda FRAMES
	cmp lastrf
	bne .iw_ret
	lda SPLITN
	cmp #2
	beq .iw_s2
	cmp #1
	bne .iw_sync_vb
	jsr prebuild_snap_s1
	stz vbt_lim
	jsr wait_hud_or_vb
	bcs .iw_ret
	lda FRAMES
	cmp lastrf
	bne .iw_ret
.iw_s2:	jsr prebuild_snap
	jsr prebuild_alt_s2
.iw_sync_vb:
.iw_ret:
	rts

wait_s1_or_s2:
	lda SPLITN
	bne ws_dn
.ws_lp:	lda SPLITN
	bne .ws_edg
	jsr wait_poll_chk
	bcs ws_dn
	lda FRAMES
	cmp lastrf
	beq .ws_lp
	rts
.ws_edg:
	cmp #1
	bne ws_dn
cap_s1_edge:
	lda hud_exact_ok
	beq .ws_cap
	lda hud_tent
	beq ws_dn
.ws_cap:
	phy
	jsr rdtim
	cly
	cmp #2
	bcc .ws_shd
	cmp #111
	bcc .ws_sub
.ws_shd:
	lda hud_exact_ok
	bne .ws_dny
	jsr rdtim
	ldy #1
.ws_sub:
	sec
	sbc #56
	bcs .ws_ok
	adc #116
.ws_ok:	sta hud_exact_tm
	lda FRAMES
	dec a
	jsr cap_hud_set_fr
.ws_dny:ply
ws_dn:	rts

cap_s1_if_prev0:
	lda prev_sp
	bne ws_dn
	inc prev_sp
	bra cap_s1_edge

pb_chk_frames_vb:
	lda SPLITN
	beq .pcfv_no
	lda FRAMES
	cmp lastrf
	bne .pcfv_no
	jsr calc_since_vb
	bcs .pcfv_no
	sta pcfv_tmp
	lda SPLITN
	beq .pcfv_no
	lda FRAMES
	cmp lastrf
	bne .pcfv_no
	lda pcfv_tmp
	clc
	rts
.pcfv_no:
	sec
	rts
pcfv_tmp:    .db 0

prebuild_snap:
	jsr pb_chk_frames_vb
	bcc .pb_t0
	rts
.pb_t0:	cmp #114
	bcc .pb_t1
	rts
.pb_t1:	jmp pb_run_mpr

prebuild_predict:
	tma #4
	pha
	lda #COLDBANK
	tam #4
	jsr $802D               ; cold_predict in Bank 1
	pla
	tam #4
	rts
pb_v0:	.db 0
pb_v1:	.db 0
pb_k:	.db 0
pb_st_n0:.db 0
pb_st_dn:.db 0
imm_n0:	.db 0
imm_mvar:.db 0
imm_mb0:.db 0
imm_fc0:.db 0
imm_fb0:.db 0
imm_mph:.db 0
imm_fph:.db 0
pb_run_mpr:
	lda pb_vlim
	ldx use_dp
	bne .pbr_s
	lda #113
.pbr_s:	ldx pb_do_pdo
	stz pb_is_s1
pb_mpr_go:
	sta pb_rlim
	stx pb_defer_ac
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	jsr map_346
	lda use_dp
	ora is_43
	bne .pb_no_im
	jsr $8024               ; Priority 1 (44/45 single-pool only): cold_imm_step
.pb_no_im:
	jsr $8006               ; Priority 2: cold_prebuild (incremental per-row for next_n0 != n0)
	stz pb_defer_ac
	lda pb_do_pdo
	beq .pb_done
	jsr $8018               ; cold_pre_draw_other (incremental per-row into hidden buffer shown^1!)
	jsr $8021
	lda pb_is_s1
	beq .pb_s2t
	jsr $8012               ; S1: cold_prebuild_alt
.pb_s2t:lda use_dp
	bne .pb_done
	lda is_43
	beq .pb_sbp
	jsr $8024               ; Sc43 single-pool: cold_imm_step AFTER next_n0+PDO!
	bra .pb_done
.pb_sbp:lda pb_is_s1
	bne .pb_s30
	lda #104
	sta pb_rlim
.pb_s30:jsr $8030               ; 44/45 single-pool: cold_s1_bp
.pb_done:
rest_346:
	pla
	tam #6
	pla
	tam #4
	pla
	tam #3
	rts
pb_defer_ac:.db 0
pb_is_s1:.db 0
pb_do_pdo:.db 1
pb_vlim:.db 113
pb_fclim:.db 110

prebuild_alt_s2:
	lda WINDOW
	bne .r
	lda SPLITN
	cmp #2
	bne .r
	jsr pb_chk_frames_vb
	bcs .r
	cmp #113
	bcs .r
	lda #112
	sta pb_fclim
	jsr prebuild_alt_run
	lda #110
	sta pb_fclim
.r:	rts
prebuild_alt_run:
	lda #$21                ; cold_sync_ac_snap
	jsr call_79
	lda #$12                ; cold_prebuild_alt
call_79:
	sta .c79j+1
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	jsr map_346
.c79j:	jsr $8000
	jmp rest_346

prebuild_snap_s1:
	lda #74
prebuild_snap_s1_lim:
	sta t5
	lda WINDOW
	bne .pbs1_ret
	lda FRAMES
	cmp lastrf
	bne .pbs1_ret
	lda SPLITN
	cmp #1
	bne .pbs1_ret
	jsr pb_chk_frames_vb
	bcs .pbs1_ret
	cmp t5
	bcs .pbs1_ret
	lda t5
	sta pb_s1_rlim
	sta pb_pdo_lim
	sta pb_vlim
	sec
	sbc #3
	sta pb_fclim
	jsr prebuild_snap_s1_go
	lda #1
	sta pb_do_pdo
	lda #114
	sta pb_pdo_lim
	lda #113
	sta pb_vlim
	lda #110
	sta pb_fclim
.pbs1_ret:
	rts
pb_s1_rlim:.db 69
pb_pdo_lim:.db 114

prebuild_snap_s1_go:
	lda pb_s1_rlim
	ldx #1
	stx pb_is_s1
	jmp pb_mpr_go

pdo_chk:
	lda WINDOW
	bne .pc_no
	lda did_flip
	beq .pc_go
	lda SPLITN
	cmp #2
	bne .pc_no
.pc_go:	jsr pb_chk_frames_vb
	bcs .pc_no
	cmp pb_pdo_lim
	bcs .pc_no
	clc
	rts
.pc_no:
pb_chk_no:
	sec
	rts

pb_chk_vlim_f:
	ldx use_dp
	bne pb_chk_vlim_0
	lda imm_n0
	cmp n0
	beq pb_chk_vlim_9
	bra pb_chk_a32
pb_chk_vlim_m:
	ldx use_dp
	bne pb_chk_vlim_0
	ldx nm
	cpx #56
	bcc pb_chk_vlim_0
	lda imm_n0
	cmp n0
	beq pb_chk_no
pb_chk_a32:
	lda #32
	bra pb_chk_add
pb_chk_vlim_9:
	lda #9
	bra pb_chk_add
pb_chk_vlim_0:
	cla
pb_chk_add:
	sta csv_add
	jsr pb_chk_frames_vb
	bcs pb_chk_no
	clc
	adc csv_add
	bcs pb_chk_no
	cmp pb_vlim
	bcs pb_chk_no
	clc
	rts
csv_add:.db 0

rdtim:
	lda TIMER
	and #$7F
	cmp #116
	bcc .rt_ok
	cla
.rt_ok:	rts

; Wait for VBlank (FRAMES != lastrf).
sync_vb_exact:
	lda FRAMES
	cmp lastrf
	bne .sv_ret
.sv_wait:
	lda WINDOW
	bne .sv_ret
	tst #$02, IDR
	bne .sv_ret
	lda FRAMES
	cmp lastrf
	beq .sv_wait
.sv_ret:
	rts

cap_hud_vb:
	phy
	stz s2_ok
	jsr rdtim
	cly
	cmp #2
	bcc .ch_shd
	cmp #111
	bcc .ch_set
.ch_shd:
	ldx hud_exact_ok
	bne cap_hud_r
	iny
.ch_set:
	sta hud_exact_tm
	lda FRAMES
	jsr cap_hud_set_fr
cap_hud_r:
	ply
	rts
cap_hud_set_fr:
	sta hud_exact_fr
	lda #22
	sta hud_step44
	lda #1
	sta hud_exact_ok
	sta vb_exact_ok
	sty hud_tent
	rts
hud_step44:.db 22

; ---- Lateup (entry 5, WaitVBlank when t0 != FRAMES: VBlank already crossed since row0) ----
lateup:
	lda WINDOW
	beq .lu_ok
	lda pm
	ora sav64
	beq .lu_r0
	jmp standdown_full
.lu_ok:	lda eng
	beq .lu_r0
	lda pm
	bne .lu_go
.lu_r0:	rts
.lu_go:	lda use_dp
	beq .lu_43
	lda #$0F                ; c7c_late_44 in Bank 2 ($7C)
	jmp call_7c
.lu_43:	bbr1 <SATF, .lu_latched
	lda FRAMES
	sta lastrf
	jsr iw_vbt
	jmp sync_vb_exact
.lu_latched:
	jsr calc_since_vb
	bcs .lu_clr
	ldx csv_sp
	bne .lu_s1
	cmp #12
	bcc .lu_md_go
.lu_s1:	cpx #2
	beq .lu_clr
	cmp #40
	bcs .lu_clr
	ldx mid_bat_pend
	bne .lu_fo
	cmp #30
	bcs .lu_fo
	ldx mid_dirty
	beq .lu_md_go
	ldx mid_r2
	cmp #23
	bcc .lu_mc
	ldx mid_r4
.lu_mc:	cpx mid_cur
	bcc .lu_m2
	stx mid_cur
.lu_m2:	jsr .lu_md_go
	lda #$FF
	sta last_mph
	rts
.lu_fo:	inc lu_fast
.lu_md_go:
	lda #13
	sta vbt_lim
.lu_du:	jsr doupload_rem
.lu_clr:stz lu_fast
	stz mid_bat_pend
	stz far_bat_pend
	stz ps_f0_pend
	stz upl
.lu_ret:
	rts
lu_fast:.db 0

calc_since_vb:
	lda hud_exact_ok
	bne .csv_sp0
	sec
	rts
.csv_sp0:
	lda FRAMES
	sta csv_fr
	lda SPLITN
	sta csv_sp
	jsr rdtim
	sta csv_now
	lda SPLITN
	cmp csv_sp
	bne .csv_sp0
	lda FRAMES
	cmp csv_fr
	bne .csv_sp0
	sec
	sbc hud_exact_fr
.csv_adv:
	cmp #28
	bcc .csv_df_ok
	pha
	lda hud_exact_tm
	dec hud_step44
	bne .csv_s6
	pha
	lda #44
	sta hud_step44
	pla
	sec
	sbc #7
	bra .csv_sc
.csv_s6:sec
	sbc #6
.csv_sc:bcs .csv_ra
	adc #116
.csv_ra:sta hud_exact_tm
	lda hud_exact_fr
	clc
	adc #7
	sta hud_exact_fr
	pla
	sec
	sbc #7
	bra .csv_adv
.csv_df_ok:
	sta csv_df
	lda csv_sp
	cmp #2
	beq .csv_k
	lda csv_df
	beq .csv_s1_76
	dec a
	sta csv_df
.csv_k:	phx
	ldx csv_df
	lda hud_exact_tm
	sec
	sbc drift_tbl,x
	bcs .csv_hr
	adc #116
.csv_hr:plx
	sec
	sbc csv_now
	bcs .csv_dt
	adc #116
.csv_dt:sta csv_tmp
	lda csv_sp
	cmp #2
	beq .csv_s2
	cmp #1
	bne .csv_s0
	lda csv_tmp
	cmp #40
	bcc .csv_s1_76
	sec
	sbc #40
	clc
	rts
.csv_s1_76:
	lda #76
	clc
	rts
.csv_s0:lda csv_tmp
	sec
	sbc #40
	bmi .csv_s0z
	cmp #28
	bcc .csv_ok
.csv_s0z:
	cla
	clc
	rts
.csv_s2:lda csv_tmp
	cmp #48
	bcc .csv_s2a
	cla
.csv_s2a:
	clc
	adc #77
.csv_ok:clc
	rts
csv_tmp:.db 0
csv_df:	.db 0
csv_fr:	.db 0
csv_sp:	.db 0
csv_now:.db 0
drift_tbl:
	.db 0, 0, 1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 10, 11, 12, 12
	.db 13, 14, 15, 16, 17, 18, 18, 19, 20, 21, 22, 23, 24, 24, 25, 26
	.db 27, 28, 29, 30, 30, 31, 32, 33, 34, 35, 36, 36, 37, 38, 39, 40
	.db 41, 42, 42, 43, 44, 45, 46, 47, 48, 48, 49, 50, 51, 52, 53, 54

wait_mid_safe:
	lda #43
wait_band_safe:
	sta w_min_t
	stz allow_s1
	stz pb_s1_did
	lda SPLITN
	sta prev_sp
.wm_loop:
	lda SPLITN
	cmp #2
	bne .wm_n2
	bra wait_ret2
.wm_n2:	cmp #1
	beq .wm_s1
	sta prev_sp
	jsr wait_s0_chk
	bcs .wm_ab
	beq .wm_ok
.wm_poll:
	jsr wait_poll_chk
	bcs .wm_ab
	bra .wm_loop
.wbs_ok:
.wm_ok:	clc
	rts
.wm_s1:	jsr cap_s1_if_prev0
	lda FRAMES
	cmp lastrf
	beq .wm_s1_cur
	ldx spec_up
	bne .wm_ab
	lda up_is_far
	bne .wm_fnl
	lda mid_bat_pend
	bne .wm_ab
	lda mid_cur
	cmp mid_r2
	bcc .wm_ab
	ldx #26
	cmp mid_r4
	bcc .wm_mlim
	ldx #33
.wm_mlim:
	stx far_nxt_lim
.wm_fnl:
	jsr calc_since_vb
	bcs .wm_ab
	cmp far_nxt_lim
	bcc .wm_ok
.wm_ab:	sec
	rts
.wm_s1_cur:
	jsr calc_since_vb
	bcs .wm_poll
	cmp w_min_t
	bcc .wm_poll
	cmp #71
	bcs .wm_poll
	bra wait_s1_go
w_min_t:.db 43
pb_s1_did:.db 0

wait_ret2:
	lda prev_sp
	cmp #1
	bne .wr2_ok
	jsr cap_hud_vb
.wr2_ok:clc
	rts

wait_s0_chk:
	lda vbt_lim
	bne .ws0_v
	lda FRAMES
	cmp lastrf
	bne .ws0_ab
	bra .ws0_pl
.ws0_v:	bbs6 <SPLITS, .ws0_pl
	lda FRAMES
	cmp lastrf
	beq .ws0_pl
	ldx spec_up
	bne .ws0_ab
	jsr calc_since_vb
	bcs .ws0_pl
	cmp #112
	bcs .ws0_ok
	ldx up_is_far
	beq .ws0_nu
	ldx SCENE
	cpx #45
	bne .ws0_ok
	ldx in_bat_flush
	bne .ws0_ok
	ldx far_nxt_lim
	cpx #42
	bcs .ws0_ok
	pha
	jsr chk_fdiff2
	pla
	bcs .ws0_10
	cmp #15
	bcc .ws0_ok
	bra .ws0_pl
.ws0_10:cmp #11
	bcc .ws0_ok
	bra .ws0_ab
.ws0_nu:
	cmp #14
	bcs .ws0_pl
.ws0_ok:clc
	lda #0                  ; MUST set Z=1 for callers (beq .wm_ok / bne .wf_pl); cla leaves Z unchanged!
	rts
.ws0_pl:clc
	lda #1
	rts
.ws0_ab:sec
	rts

wait_poll_chk:
	tst #$02, IDR
	bne .wpc_ab
	lda WINDOW
	bne .wpc_ab
	clc
	rts
.wpc_ab:sec
	rts

wait_s1_go:
	stz vb_seen
	inc allow_s1
	clc
	rts

s1_idle_pb_lim:
	sta t5
	inc pb_s1_did
	lda in_bat_flush
	bne .sip_r
	lda t5
	sec
	sbc #2
	sta t4
	jsr calc_since_vb
	bcs .sip_r
	cmp t4
	bcs .sip_r
	lda pb_s1_rlim
	pha
	lda t5
	sta pb_s1_rlim
	lda mid_bat_pend
	ora far_bat_pend
	beq .sip_pb
	lda pb_s1_rlim
	sta pb_rlim
	lda #$30
	jsr call_79
.sip_pb:lda pb_s1_rlim
	jsr prebuild_snap_s1_lim
.sip_ok:stz t7
	pla
	sta pb_s1_rlim
.sip_r:	rts

wait_hud_or_vb:
	lda SPLITN
	sta prev_sp
.wh_lp:	lda SPLITN
	cmp #2
	bne .wh_n2
	jmp wait_ret2
.wh_n2:	sta prev_sp
	cmp #1
	beq .wh_poll
	jsr wait_s0_chk
	bcs .wh_ab
	beq .wh_ok
.wh_poll:
	jsr wait_poll_chk
	bcs .wh_ab
	bra .wh_lp
.wh_ok:	clc
	rts
.wh_ab:	sec
	rts

wait_far_safe:
	stz allow_s1
	stz pb_s1_did
	lda SPLITN
	sta prev_sp
.wf_lp:	lda SPLITN
	cmp #2
	bne .wf_n2
	jmp wait_ret2
.wf_n2:	cmp #1
	bne .wf_s0p
	jsr cap_s1_if_prev0
	lda FRAMES
	cmp lastrf
	beq .wf_s1c
	ldx spec_up
	bne .wf_ab
	lda up_is_far
	beq .wf_ab
	jsr calc_since_vb
	bcs .wf_ab
	cmp far_nxt_lim
	bcc .wf_ok
.wf_ab:	sec
	rts
.wf_s1c:lda far_s1_t
	cmp #77
	bcs .wf_pl
	jsr calc_since_vb
	bcs .wf_pl
	cmp far_s1_t
	bcc .wf_pl
	jmp wait_s1_go
.wf_s0p:sta prev_sp
	jsr wait_s0_chk
	bcs .wf_ab
	bne .wf_pl
.wf_ok:	clc
	rts
.wf_pl:	jsr wait_poll_chk
	bcs .wf_ab
	bra .wf_lp

; ---- Upload MID [mid_cur..nm) and FAR [far_cur..ntot) ----
doupload_rem:
	tma #6
	pha
	lda #SHBANK
	tam #6
	tma #4
	pha
	lda <VDCREG
	pha
	stz t7
	stz vb_seen
	stz pause_hud
	stz up_is_far
	stz s2_ok
	stz uf_cnt
	jsr s1_pre43_cpu
.chk_md:
	lda lu_fast
	bne .do_far
	lda mid_dirty
	beq .chk_mbp
	ldx nm
	beq .clr_m
	lda #26
	sta far_nxt_lim
	jsr wait_mid_safe
	bcs .mid_ab
.m_try:
	lda sent_mph
	sta t0
	lda mid_cur
	sta v0
	ldx nm
	stx v1
	jsr doupload_range
	lda v0
	sta mid_cur
	lda t4
	sta um_cnt
	bcc .clr_m
	lda pause_hud
	beq .mid_ab
	stz pause_hud
	stz allow_s1
	jsr wait_hud_or_vb
	bcs .mid_ab
	bra .m_try
.mid_ab:lda FRAMES
	cmp lastrf
	beq .m_dn
	lda vbt_lim
	beq .m_dn
	jsr wait_poll_chk
	bcc .do_far
.m_dn:	jmp .done
.clr_m:	stz mid_dirty
	lda sent_mph
	sta last_mph
.chk_mbp:
	lda mid_bat_pend
	beq .do_far
	jsr do_mid_bp
	bcs .mid_ab
	jsr s1_pre43_cpu

.do_far:
	inc up_is_far
	lda far_bat_pend
	beq .chk_fd
	lda far_dirty
	bne .chk_fd
.df_fb:	jsr flush_far_bat_pend
	bcc .chk_fd
	jmp .done
.chk_fd:
	lda far_dirty
	bne .df_go
	lda ps_f0_pend
	beq .go_pf
	lda FRAMES
	cmp lastrf
	bne .go_pf
	lda SPLITN
	beq .go_pf
.pf0_go:jsr ps_f0_setup
	bcs .go_pf
	lda #106
	sta spec_lim
	inc spec_up
	bra .df_nz
.go_pf:	jmp .post_far
.df_go:	lda nm
	cmp ntot
	bne .df_nz
	jmp .clr_f
.df_nz:	stz uf_cnt
	stz allow_s1
	; ---- Far Band A0: [far_r9 .. far_r7) (s43: rows 6..7+shared, >=56 / <41; s44/45: rows 6..9, >=56 / <42!) ----
	lda far_cur_a
	cmp far_r7
	bcs .df_ba1
	lda #41
	sta far_nxt_lim
	lda #56
	jsr wait_band_safe
	bcs .df_ab1
	lda #2
	ldx far_r7
	jsr far_band_run
	bcs .df_ab1
.df_ba1:
	; ---- Far Band A1: [far_r7 .. ntot) (s43: rows 8..9 exclusive, >=56 / <48; empty in s44/45!) ----
	lda far_cur_a0
	cmp ntot
	bcs .df_bb
	lda #48
	sta far_nxt_lim
	lda #56
	jsr wait_band_safe
	bcs .df_ab1
	lda #1
	ldx ntot
	jsr far_band_run
	bcs .df_ab1
	bra .df_bb
.df_ab1:lda spec_up
	bne .sp_pf
	bra .done
.sp_pf:	stz spec_up
	bra .post_far
.df_bb:
	lda far_cur_b
	cmp far_r9
	bcs .df_bc
	lda #57
	sta far_nxt_lim
	lda SPLITN
	cmp #2
	beq .fb_try
	lda #64
	jsr wait_band_safe
	bcs .df_ab1
.fb_try:lda #3
	ldx far_r9
	jsr far_band_run
	bcs .df_ab1
.df_bc:
	lda far_cur
	cmp far_r12
	bcs .chk_cf
	lda #68
	sta far_nxt_lim
	jsr wait_far_safe
	bcs .df_ab1
	cla
	ldx far_r12
	jsr far_band_run
	bcs .df_ab1
.chk_cf:jsr chk_far_rem
	bcc .df_ab1
.clr_f:	stz far_dirty
	stz ps_f0_pend
	stz spec_up
	lda sent_fph
	sta last_fph
	lda chk_fc0
	sta last_sh_fc0
	lda far_bat_pend
	beq .post_far
	jsr flush_far_bat_pend
.post_far:
	lda mid_bat_pend
	beq .done
	jsr do_mid_bp
.done:
	lda #113
	sta spec_lim
	stz spec_up
du_done_r:php
	sei
	pla
	tay
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	pla
	tam #6
	tya
	pha
	plp
	stz up_is_far
	rts
up_is_far:.db 0
far_nxt_lim:.db 39
fb_idx:	.db 0
fb_end:	.db 0

far_band_run:
	sta fb_idx
	stx fb_end
.fb_lp:	ldx fb_idx
	lda far_cur,x
	sta v0
	lda fb_end
	sta v1
	lda sent_fph
	sta t0
	jsr doupload_range
	php
	ldx fb_idx
	lda v0
	sta far_cur,x
	lda uf_cnt
	clc
	adc t4
	sta uf_cnt
	plp
	bcc .fb_ok
	lda pause_hud
	beq .fb_ab
	stz pause_hud
	stz allow_s1
	jsr wait_hud_or_vb
	bcs .fb_ab
	bra .fb_lp
.fb_ab:	sec
.fb_ok:	rts

map_346:
	lda #TBANK
	tam #3
	lda #COLDBANK
	tam #4
	lda #SHBANK
	tam #6
	rts

clr_vf_all1:
	ldx v1
	stz vis_pf_all1,x
	rts

do_mid_bp:
	tma #3
	pha
	jsr map_346
	cla
	ldx did_flip
	bne .fmp_t7
	inc a
.fmp_t7:sta t7                  ; did_flip!=0 -> cur_buf off-screen (t7=0: snap0_m + pdo_m_ok!), else t7=1
	lda bset_m
	sta mid_b6f
	jsr prep_snap_mid_t7
	lda far_dirty
	beq .fmb_ck
	lda FRAMES
	cmp lastrf
	bne .fmb_ret
.fmb_ck:lda did_flip
	beq .fmb_wt
	jsr bat_wait_offscr
	bcs .fmb_ab
	bra .fmb_go
.fmb_wt:inc in_bat_flush
	jsr wait_mid_or_s2
	stz in_bat_flush
	bcs .fmb_ab
.fmb_go:jsr draw_mid_tia
.fmb_ret:bra f_clc
.fmb_ab:jmp ffb_chk

bat_wait_offscr:
	lda SPLITN
	cmp #1
	bne .bwo_ok
	jsr calc_since_vb
	bcs .bwo_hu
	cmp #71
	bcc .bwo_ok
.bwo_hu:jmp wait_hud_or_vb
.bwo_ok:clc
	rts

flush_far_bat_pend:
	tma #3
	pha
	jsr map_346
	lda #40
	sta far_nxt_lim
	inc in_bat_flush
	jsr prep_snap_far
	lda did_flip
	beq .ffb_wt
	jsr bat_wait_offscr
	bra .ffb_chk_c
.ffb_wt:jsr wait_far_or_s2
.ffb_chk_c:
	stz in_bat_flush
	bcs ffb_ab
.ffb_go:
	jsr draw_far_tia
f_clc:	pla
	tam #3
	stz t7
	clc
	rts
wait_mid_or_s2:
	jsr wait_mid_safe
	bra bat_s1_or_s2
wait_far_or_s2:
	jsr wait_far_safe
bat_s1_or_s2:
	bcc .bos_ok
	lda WINDOW
	bne .bos_no
	tst #$02, IDR
	bne .bos_no
	lda FRAMES
	cmp lastrf
	beq .bos_no
	ldx vbt_lim
	stz vbt_lim
	jsr wait_hud_or_vb
	stx vbt_lim
	rts
.bos_ok:clc
	rts
.bos_no:sec
	rts
ffb_ab:	stz far_direct_bk
ffb_chk:
	lda WINDOW
	bne f_sec
	tst #$02, IDR
	bne f_sec
	inc misstop
f_sec:	pla
	tam #3
	stz t7
	sec
	rts

ps_f0_setup:
	lda #$2A                ; cold_ps_f0_prep (returns C=0 if speculative Far bands remain)
	jsr call_79
	stz t7
	rts

s1_pre43_cpu:
	lda WINDOW
	bne .s43_r
	lda FRAMES
	cmp lastrf
	bne .s43_r
	jsr wait_s1_or_s2
	lda SPLITN
	cmp #1
	bne .s43_r
	stz pb_s1_did
	lda #52
	ldx mid_dirty
	bne .s43_41
	ldx mid_bat_pend
	beq .s43_go
.s43_41:lda #41
.s43_go:jmp s1_idle_pb_lim
.s43_r:	rts

spec_lim:.db 113

; Upload visible sequential slots [v0 .. v1-1] at phase t0 (0..7) -> VRAM $740+v0.
; Skips non-visible (SH_VISCUR==0) slots with zero SH_SENTPH overhead!
doupload_range_prewarm:
	lda #1
	sta t6                  ; prewarm mode (64-tile chunks, no raster guard)
	bra dr_entry
doupload_range:
	stz t6
dr_entry:
	stz t4
	ldx t0
	lda ph_glo,x
	sta t1
	lda ph_ghi,x
	sta t2
.find_next:
	ldx v0
	cpx v1
	bcs .done_early
	lda up_is_far
	bne .fn_far
	lda nm
	cmp #56
	bcc .contig
	bra .fn_lp
.fn_far:lda vis_cf_all1
	beq .fn_lp
.contig:ldx v1
	bra .end_run
.fn_lp:	lda SH_VISCUR + $6000,x
	bne .got_s0
	inx
	cpx v1
	bcc .fn_lp
	stx v0
.done_early:
	clc
	rts
.got_s0:
	stx v0
.got_start:
	inx
	cpx v1
	bcs .end_run
	lda SH_VISCUR + $6000,x
	bne .got_start
	inx
	cpx v1
	bcs .end_r1
	lda SH_VISCUR + $6000,x
	bne .got_start
.end_r1:dex
.end_run:
	stx .run_end
.has_w:
	; Set VRAM MAWR = $740 + v0 before each chunk (immune to VBlank/RCR IRQ moving MAWR)
	ldx v0
	ldy SH_VRLO + $6000,x
	txa
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #$74
	php
	sei
	st0 #0
	sty $0002
	sta $0003
	vsel 2
	plp

.chunk:
	lda t6
	cmp #1
	bne .chk_w
	jmp .mx64
.chk_w:	lda WINDOW
	beq .w_ok
	jmp .ab_win
.w_ok:	lda SPLITN
	cmp #2
	bne .wn_n2
	jmp .mx16
.wn_n2:	cmp #1
	beq .is_s1
	jmp .in_s0
.is_s1:
	lda FRAMES
	cmp lastrf
	bne .s1_nxt
	lda vb_seen
	bne .s1_nxt
	lda allow_s1
	beq .gm5
	bra .s1_fok
.s1_nxt:
	lda vbt_lim
	beq .gm6
	lda up_is_far
	bne .s1_fok0
	lda v0
	cmp mid_r2
	bcc .gm6
	ldx #26
	cmp mid_r4
	bcc .s1_mlim
	ldx #33
.s1_mlim:
	stx far_nxt_lim
.s1_fok0:
	lda spec_up
	bne .s1_ab
	jsr calc_since_vb
	bcs .gm6
	cmp far_nxt_lim
	bcs .gm1
	sec
	sbc far_nxt_lim
	cmp #256 - 2
	bcs .s1_2
	cmp #256 - 3
	bcs .s1_4
	cmp #256 - 5
	bcs .s1_8
	cmp #256 - 9
	bcs .s1_16
	cmp #256 - 16
	bcs .s1_32
	jmp .mx64
.s1_2:	jmp .mx2_b
.gm1:	lda up_is_far
	beq .gm5
	jmp .ab_win
.gm6:
.gm5:	jmp .ab_mis
.s1_fok:
	jsr calc_since_vb
	bcs .go_ph
	ldx spec_up
	beq .s1_hud_cap
	ldx far_dirty
	bne .s1_cap
.s1_hud_cap:
	cmp #60
	bcc .s1_64
	cmp #68
	bcc .s1_32
	cmp #72
	bcc .s1_16
	cmp #74
	bcc .s1_8
	cmp #75
	bcc .s1_4
	bra .go_ph
.s1_64:	jmp .mx64
.s1_cap:
	; Speculative Mid while Far is dirty: stop cleanly before t=56 so Far Band A starts right at t=58!
	cmp #56
	bcs .s1_ab
	sec
	sbc #56                 ; negative remaining ticks (-t_rem)
	cmp #256 - 2
	bcs .s1_4
	cmp #256 - 5
	bcs .s1_8
	cmp #256 - 10
	bcs .s1_16
	bra .s1_32
.s1_ab:	jmp .ab_win
.s1_32:	jmp .mx32_b
.s1_16:	jmp .mx16_b
.s1_8:	jmp .mx16_d
.s1_4:	jmp .mx4_b
.go_ph:	lda #1
	sta pause_hud
	sec
	rts
.in_s0:	lda vbt_lim
	beq .gm7
	bbr6 <SPLITS, .sp_m0ok
	lda SPLITN
	cmp #1
	bne .gm8
	jmp .is_s1
.gm8:
.gm7:	jmp .ab_mis
.sp_m0ok:
	ldx spec_up
	beq .sp_ns
	jmp .ab_win
.sp_ns:	jsr calc_since_vb
	bcs .sp_fb
	cmp #112
	bcs .sp_s08
	cmp #15
	bcc .sp_s0ok
.sp_nol:ldx up_is_far
	bne .sp_w_s1
	lda v0
	cmp mid_r2
	bcs .sp_w_s1
	jmp .ab_mis
.sp_w_s1:
	jsr wait_poll_chk
	bcs .s1_ab
	lda SPLITN
	beq .sp_w_s1
	cmp #1
	bne .s1_ab
	jsr cap_s1_edge
	jmp .is_s1
.sp_s0ok:
	pha
	lda #1
	sta vb_seen
	pla
	cmp #5
	bcc .sp_s32
	cmp #9
	bcc .sp_s16
	cmp #12
	bcc .sp_s08
.sp_mx4:jmp .mx4_b
.sp_s32:jmp .mx32_b
.sp_s16:jmp .mx16_b
.sp_s08:
	jmp .mx16_d
.sp_fb:	lda vb_seen
	bne .chk_vb
	jsr rdtim
	sta vb_tm
	lda #1
	sta vb_seen
	bra .sp_mx4
.chk_vb:
	jsr rdtim
	sta t5
	lda vb_tm
	sec
	sbc t5
	bcs .vb_ok
	adc #116
.vb_ok:	cmp vbt_lim
	bcc .sp_mx4
	jmp .ab_mis
.mx16:	lda FRAMES
	cmp lastrf
	bne .mx_ab
	lda s2_ok
	beq .s2_seed
	jsr rdtim
	sta t5
	lda s2_tim
	sec
	sbc t5
	bcs .s2_dp
	adc #116
.s2_dp:	ldx t5
	stx s2_tim
	clc
	adc s2_rem
	sta s2_rem
	cmp #114
	bcc .mx16_s1
.s2_seed:
	jsr calc_since_vb
	bcs .mx16_r
	cmp #77
	bcs .s2_g
	jmp .mx_ab
.mx16_r:bra .mx16_d
.s2_g:	sta s2_rem
	pha
	jsr rdtim
	sta s2_tim
	lda #1
	sta s2_ok
	pla
.mx16_s1:
	ldx spec_up
	beq .mx16_n
	cmp spec_lim
	bcs .go_abw
	cmp #94
	bcc .mx64
	cmp #100
	bcc .mx32_b
	cmp #104
	bcc .mx16_b
	bra .mx4_b
.mx16_n:
	cmp #86
	bcc .mx112
	cmp #98
	bcc .mx64
	cmp #108
	bcc .mx32_b
	cmp #112
	bcc .mx16_b
	cmp #114
	bcc .mx16_d
	cmp #116
	bcc .mx4_b
.mx_ab:	ldx spec_up
	bne .go_abw
	lda vbt_lim
	bne .wv_go
	jmp .ab_mis
.go_abw:jmp .ab_win
.wv_go:
	stz s2_ok
.mx16_wv:
	jsr wait_poll_chk
	bcs .go_abw
.mx16_w3:
	lda SPLITN
	cmp #2
	beq .mx16_wv
	jmp .has_w
.mx32_b:lda #32
	bra .got_mx
.mx16_b:lda #16
	bra .got_mx
.mx16_d:lda #8
	bra .got_mx
.mx4_b:	lda #4
	bra .got_mx
.mx2_b:	lda #2
	bra .got_mx
.mx112:	lda #112
	bra .got_mx
.mx64:	lda #64
.got_mx:sta .maxc

	; Map ROM bank for global tile idx = (t2:t1) + v0
	lda v0
	clc
	adc t1
	sta t3                  ; idx_lo
	lda t2
	adc #0
	tay
	lda tbank_list,y
	cmp t7
	beq .bk_ok
	sta t7
	tam #4
.bk_ok:
	; Clamp chunk t5 = min(.run_end - v0, .maxc, 256 - t3)
	lda .run_end
	sec
	sbc v0
	cmp .maxc
	bcc .r_ok
	lda .maxc
.r_ok:	sta t5
	lda t3
	beq .c_ok               ; t3 == 0 -> 256 slots left in bank (>= 64)
	cla
	sec
	sbc t3
	cmp t5
	bcs .c_ok
	sta t5
.c_ok:
	; Stream t5 tiles in 8-tile page-aligned TIA 32 bursts (~213 cyc/tile) + 1-tile head/tail
	lda t3
	lsr a
	lsr a
	lsr a
	ora #$80
	sta .ts1+2
	lda t3
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .ts1+1
	ldx t5
.t_lp:	lda .ts1+1
	beq .t_p0
	cmp #$80
	bne .t_1
	cpx #4
	bcc .t_1
	lda #4
	bra .t_go4
.t_p0:	cpx #8
	bcc .t_1
	lda #8
.t_go4:	sta .t_sub+1
	ldy .ts1+2
	sty .tb4+2
	sty .tb5+2
	sty .tb6+2
	sty .tb7+2
	cmp #4
	beq .tb4
	sty .tb0+2
	sty .tb1+2
	sty .tb2+2
	sty .tb3+2
.tb0:	tia $8000, $0002, 32
.tb1:	tia $8020, $0002, 32
.tb2:	tia $8040, $0002, 32
.tb3:	tia $8060, $0002, 32
.tb4:	tia $8080, $0002, 32
.tb5:	tia $80A0, $0002, 32
.tb6:	tia $80C0, $0002, 32
.tb7:	tia $80E0, $0002, 32
	inc .ts1+2
	stz .ts1+1
	txa
	sec
.t_sub:	sbc #8
	beq .tia_dn
	tax
	bra .t_lp
.t_1:
.ts1:	tia $8000, $0002, 32
	dex
	beq .tia_dn
	lda .ts1+1
	clc
	adc #32
	sta .ts1+1
	bcc .t_1
	inc .ts1+2
	jmp .t_lp
.tia_dn:
	lda v0
	clc
	adc t5
	sta v0
	tax
	lda t4
	clc
	adc t5
	sta t4
	cpx v1
	bcs .done_ok
	cpx .run_end
	bcc .jmp_ck
	jmp .find_next
.jmp_ck:jmp .has_w
.done_ok:
	clc
	rts

.ab_mis:
	lda spec_up
	bne .ab_win
	inc misstop
.ab_win:
	sec
	rts
.maxc:	.db 16
.run_end:.db 0

; Return effective direction (1=right, 2=left) in A: cam_dir if moving, else 1 at CAMX<=0, else last_move_dir.
ps_eff_dir:
	lda cam_dir
	bne .ed_r
	lda CAMX+1
	bmi .ed_1
	ora CAMX
	beq .ed_1
	lda last_move_dir
	bne .ed_r
.ed_1:	lda #1
.ed_r:	rts

setup_wrap:
	lda sdgen
	jsr ensure_c79
	lda c79_ok
	bne .c79_ready
.sw_err:sec
	rts
.c79_ready:
	tma #4
	pha
	lda #COLDBANK
	tam #4
	jsr $8033
	pla
	tam #4

	jsr hookin
	bcs .sw_err
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha

	lda #TBANK
	tam #3
	cly
.cp_pr:	lda [ZPPROP],y
	sta tmp_prop,y
	iny
	bpl .cp_pr

	lda fptrl
	sta .frd+1
	lda fptrh
	sta .frd+2
	lda #>tmp_far
	sta .fwr+2
	ldx #2                  ; 2 pages = 512 bytes
	cly
.fcp_p:
.frd:	lda $8000,y
.fwr:	sta tmp_far,y
	iny
	bne .fcp_p
	inc .frd+2
	inc .fwr+2
	dex
	bne .fcp_p

	lda #COLDBANK
	tam #4
	jsr $8003               ; cold_setup (builds TBANK, SHBANK, baked banks $6A..$6F, and BLK_MASK)

	pla
	tam #6
	pla
	tam #4
	pla
	tam #3

	lda #1
	sta eng
	sta prev_pal_nz
	lda use_dp
	beq .sw_pw
	cla                     ; c7c_save_v64
	jsr call_7c
.sw_pw:
	jsr prewarm_vram
	jsr calc_mvar
	lda #$15
	jsr call_79
	clc
	rts

calc_mvar:
	lda OP_MIDPTR
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	and #3
	sta mvar
	rts

prewarm_vram:
	jsr mwr50
	jsr calc_cam
	lda use_dp
	beq .pw_s43
	stz cur_buf
	inc vis_cf_all1
	lda #$12                ; c7c_init_p1_bats (pre-remap TB_MW & SH_FW for BAT 1 in $7C)
	jsr call_7c
	lda #$06                ; c7c_upload_pool
	jsr call_7c
	stz vis_cf_all1
	rts
.pw_s43:
	tma #6
	pha
	lda #SHBANK
	tam #6
	tma #4
	pha
	lda <VDCREG
	pha
	stz t7
	ldx ntot
	bne .pwv_go
	jmp .pw_done
.pwv_go:lda #1
.pwv:	sta SH_VISCUR + $6000 - 1,x
	dex
	bne .pwv
	ldx nm
	beq .pw_far
	lda mph
	sta t0
	sta sent_mph
	lda n0
	sta chk_mn0
	lda mvar
	sta chk_mvar
	stz v0
	stx v1
	jsr doupload_range_prewarm
	lda v0
	sta mid_cur
	lda t4
	sta um_cnt
	lda t0
	sta last_mph
.pw_far:
	lda nm
	cmp ntot
	beq .pw_done
	sta v0
	lda ntot
	sta v1
	lda fph
	sta t0
	sta sent_fph
	lda n0
	sta chk_fn0
	lda fc0
	sta chk_fc0
	jsr doupload_range_prewarm
	lda far_r7
	sta far_cur_a
	lda ntot
	sta far_cur_a0
	lda far_r9
	sta far_cur_b
	lda far_r12
	sta far_cur
	lda t4
	sta uf_cnt
	lda t0
	sta last_fph
	lda fc0
	sta last_sh_fc0
.pw_done:
	jmp du_done_r

bake_write_tile:
	tii v0, .bwt+3, 2
	lda tbank_list,y
	tam #4
.bwt:	tii cur_tile, $8000, 32
	lda #COLDBANK
	tam #4
	rts

; Write t5 (lo), A (hi) into bank $6F at (m_off1:m_off0), restore MPR4=COLDBANK.
cold_write_b6f:
	pha
	lda m_off0
	sta .cw0+1
	ora #1
	sta .cw1+1
	lda m_off1
	sta .cw0+2
	sta .cw1+2
	lda #$6F
	tam #4
	lda t5
.cw0:	sta $8800
	pla
.cw1:	sta $8801
	lda #COLDBANK
	tam #4
	rts

chk_fdiff2:
	lda last_fph
	bmi .cfd_no
	lda sent_fph
	sec
	sbc last_fph
	sec
	sbc #2
	and #7
	cmp #5
	bcc .cfd_ok
.cfd_no:sec
	rts
.cfd_ok:clc
	rts

try_card_ef:
	lda #$60
	bra call_7c_m4
try_card_m43:
	lda #$63
	bra call_7c_m4
try_card_v43:
	lda #$66
	bra call_7c_m4
pcb_43_tail:
	lda #$6C
	bra call_7c_m4
sync_sp1_mid:
	lda use_dp
	beq ssm_r
	lda #$69
call_7c_m4:
	sta .c7m4+1
	tma #4
	pha
	lda #COLD2BANK
	tam #4
.c7m4:	jsr $9C60
	php
	pla
	tay
	pla
	tam #4
	phy
	plp
ssm_r:	rts
te_chk_e:
	adc #31                 ; C=0 guaranteed at .te_even (from lsr a + bcc .te_even)
te_chk_o:
	ldy is_43
	bne .tco_z
	and #31
	cmp t1
	rts
.tco_z:	lda t1                  ; Z=1 iff t1 == 0
	rts

bake_ef_snap:
	lda #$0F
bake_c79_sh:
	sta .bcsj+1
	lda #SHBANK
	tam #6
.bcsj:	jsr $800F
	lda #COLD2BANK
	tam #6
	rts

bake_ef_wr:
	lda t7
	bne .bef_1
	lda #SHBANK
	tam #6
	jsr ac_wr_dacc
	bra .bef_r
.bef_1:	lda #$6F
	tam #6
	jsr ac_wr_cccc
.bef_r:	lda #COLD2BANK
	tam #6
	rts

; Check if Pool X matches current (mph, n0, mvar). Returns Z=1 on hit. Preserves X.
m_cur_hit:
	jsr m_cur_ld
; Entry: X = pool (0/1), A = target_mph, Y = target_key. Returns Z=1 on hit. Preserves X.
m_hit_go:
	cmp p_mph,x
	bne .mh_r
	lda is_43
	beq .mh_r
	tya
	cmp p_mkey,x
.mh_r:	rts

; Store Pool X current (mph, n0, mvar). Preserves X.
m_cur_set:
	jsr m_cur_ld
; Entry: X = pool (0/1), A = target_mph, Y = target_key. Preserves X.
m_set_go:
	sta p_mph,x
	tya
	sta p_mkey,x
	rts

m_cur_ld:
	lda n0
	asl a
	asl a
	ora mvar
	tay
	lda mph
	rts

	.if (* > $C000)
	.fail "Bank 0 ($7E) overflow"
	.endif

	.bank 1
	.org $8000

	jmp cold_build_shlut
	jmp cold_setup
	jmp cold_prebuild
	jmp cold_sync_vis
	jmp cold_snap_mid
	jmp cold_prep_snap_far
	jmp cold_prebuild_alt
	jmp cold_prewarm_n0
	jmp cold_pre_draw_other
	jmp scan_vis_mid
	jmp scan_vis_far
	jmp cold_sync_ac_snap
	jmp cold_imm_step
	jmp cold_inval_fv
	jmp cold_ps_f0_prep
	jmp cold_predict
	jmp cold_s1_bp
	jmp cold_cap_ops
	jmp cold_restore_vram
c79_sig:.db "I32A"

svf_chk_all1:
	lda nf
	cmp #112
	bne .sa_no
	clx
	cly
.sa_lp:	lda vf_buf,x
	cmp #$FF
	beq .sa_nx
	eor #$FF
.sa_b:	lsr a
	bcc .sa_z
	iny
.sa_z:	bne .sa_b
	cpy #3
	bcs .sa_no
.sa_nx:	inx
	cpx #14
	bcc .sa_lp
	lda #1
	ldx v1
	bne .sa_c1
	sta vis_pf_all1
	clc
	rts
.sa_c1:	sta vis_cf_all1
	clc
	rts
.sa_no:	ldx v1
	bne .sa_c0
	stz vis_pf_all1
	sec
	rts
.sa_c0:	stz vis_cf_all1
	sec
	rts

cold_cap_ops:
	lda #116
	sta tm_per
	jsr inval_caches
	jsr ac_inval_tags
	lda SCENE
	sta eroom
	cmp #43
	cla
	bne .cc_n43
	lda #1
.cc_n43:sta is_43
	lda ac_ok
	sta use_dp
	lda OP_NEARLO
	sta nblo
	lda OP_NEARHI
	sta nbhi
	lda OP_NEARH0
	sta nbhi0
	lda OP_MIDLO
	sta mblo
	lda OP_MIDHI
	sta mbhi
	lda OP_FARLO
	sta fblo
	lda OP_FARHI
	sta fbhi
	lda OP_FARPTR
	sta fptrl
	lda OP_FARPTR+1
	ldx is_43
	bne .cc_fok
	cmp #$94
	bne .cc_fok
	lda #$96
.cc_fok:sta fptrh
	rts

; Scan 33 BAT words/row into SH_VISPRE (v1=0) or SH_VISCUR (v1!=0)
scan_vis_mid:
	lda nm
	bne svm_ok
	rts
svm_ok:	cmp #56
	bcs svm_big
	jsr sv_set_dst
	clx
	lda #1
svm_f1:	sta $DD60,x
	inx
	cpx nm
	bne svm_f1
	rts
svm_big:
	jsr try_card_v43
	bcc svm_hit
	stz t5
	lda nm
	sta t6
	stz sv_snap_ok
	lda snap0_m_ok
	beq svm_go
	lda snap0_mb0
	bne svm_go
	lda snap0_mn0
	cmp sv_n0
	bne svm_go
	lda snap0_mvar
	cmp v0
	bne svm_go
	inc sv_snap_ok
svm_go:	stz t4
	lda #6
	sta sv_rend
	ldx v0
	lda #<TB_MW
	clc
	adc voff2_lo,x
	sta mw2_0
	lda #>TB_MW
	adc voff2_hi,x
	sta mw2_1
	lda #$17
	sta sv_th + 1
	sta svf_th + 1
	cla
	jmp sv_common
svm_hit:rts

sync_vis_miss_far:
	lda nf
	cmp #56
	bcs .svf_full
	lda #1
	sta vis_cf_all1
	ldx nm
.svf_m1:sta SH_VISCUR + $6000,x
	inx
	cpx ntot
	bcc .svf_m1
	rts
.svf_full:
	lda n0
	sta sv_n0
	lda fc0
	sta v0
	lda #1
	sta v1
scan_vis_far:
	lda all_near_r0
	cmp #7
	bcs .svf_r0
	rts
.svf_r0:lda nf
	bne .svf_ok
	rts
.svf_ok:jsr clr_vf_all1
	ldx use_dp
	beq svf_ac_chk
	cmp #56
	bcs svf_ac_chk
	jsr sv_set_dst
	ldx nm
	lda #1
svf_f1:	sta $DD60,x
	inx
	cpx ntot
	bne svf_f1
	rts

svf_ac_chk:
	lda is_43
	bne svf_scan
	lda ac_ok
	beq svf_scan
	lda ac_vf_ok
	beq svf_scan
	lda nf
	cmp #129
	bcs svf_scan
	lda sv_n0
	cmp #225
	bcs svf_scan
	dec a
	lsr a
	and #31
	cmp v0
	bne svf_scan
	lda sv_n0
	jsr ac_prep_vf_p0
	tai $1A00, vf_buf, 16
	jsr svf_chk_all1
	bcc uv_dn
	jsr sv_set_dst
	ldx nm
	lda #1
uv_z:	sta $DD60,x
	inx
	cpx ntot
	bcc uv_z
	cly
	ldx nm
uv_b:	cpx ntot
	bcs uv_dn
	lda vf_buf,y
	cmp #$FF
	beq uv_s8
	eor #$FF
	sta t2
	lda #8
	sta t3
	cla
uv_1:	lsr t2
	bcc uv_nx
uv_w:	sta $DD60,x
uv_nx:	inx
	cpx ntot
	bcs uv_dn
	dec t3
	bne uv_1
	bra uv_ny
uv_s8:	txa
	clc
	adc #8
	tax
uv_ny:	iny
	cpy #16
	bcc uv_b
uv_dn:	rts

svf_scan:
	jsr clr_vf_all1
	lda nm
	sta t5
	lda ntot
	sta t6
	stz sv_snap_ok
	lda snap0_f_ok
	beq .svf_go
	lda snap0_fn0
	cmp sv_n0
	bne .svf_go
	lda snap0_fc0
	cmp v0
	bne .svf_go
	inc sv_snap_ok
.svf_go:lda #6
	sta t4
	lda all_near_r0
	sta sv_rend
	lda #$27
	sta sv_th + 1
	sta svf_th + 1
	lda #1

sv_common:
	sta sv_bgkind
	jsr sv_set_dst
.sv_scan:
	ldx t5
	cla
sv_z:	sta $DD60,x
	inx
	cpx t6
	bne sv_z

sv_row:	ldx t4
	lda row_mode,x
	sta sv_solid
	beq sv_bg
	lda sv_snap_ok
	beq .sv_tb
	lda snap_lo,x
	sta t2
	lda snap_hi,x
	sta t3
	stz sv_solid
	bra sv_ptr
.sv_tb:	txa
	clc
	adc #>TB_NMAP
	sta sv_nm + 2
sv_bg:	lda sv_bgkind
	bne sv_fw
	lda mw2_0
	clc
	adc row66_lo,x
	sta t2
	lda mw2_1
	adc row66_hi,x
	sta t3
	bra sv_ptr
sv_fw:	stz t7
	lda fc0
	pha
	lda v0
	sta fc0
	jsr load_far_t2t3
	pla
	sta fc0
sv_ptr:	lda t2
	sta sv_lo + 1
	sta svf_lo + 1
	clc
	adc #1
	sta sv_hi + 1
	sta svf_hi + 1
	lda t3
	sta sv_lo + 2
	sta svf_lo + 2
	adc #0
	sta sv_hi + 2
	sta svf_hi + 2

	ldy #64
	lda sv_solid
	beq svf_c
sv_c:	tya
	lsr a
	clc
	adc sv_n0
	tax
sv_nm:	lda $6000,x
	bpl sv_nx
sv_hi:	lda $D941,y
sv_th:	cmp #$27
	bne sv_nx
sv_lo:	ldx $D940,y
	cpx #$40
	bcc sv_nx
	lda #1
sv_w:	sta $DD20,x
sv_nx:	dey
	dey
	bpl sv_c
	bra sv_rnx

svf_c:
svf_hi:	lda $D941,y
svf_th:	cmp #$27
	bne svf_nx
svf_lo:	ldx $D940,y
	cpx #$40
	bcc svf_nx
	lda #1
svf_w:	sta $DD20,x
svf_nx:	dey
	dey
	bpl svf_c
sv_rnx:	inc t4
	lda t4
	cmp sv_rend
	beq sv_done
	jmp sv_row
sv_done:
cold_inval_fv:
	rts

sv_rend:.db 6
sv_bgkind:.db 0
sv_snap_ok:.db 0
vf_buf:	.ds 16

sv_set_dst:
	lda v1
	bne .sd_c
	lda #<(SH_VISPRE + $6000)
	ldy #>(SH_VISPRE + $6000)
	bra .sd_s
.sd_c:	lda #<(SH_VISCUR + $6000)
	ldy #>(SH_VISCUR + $6000)
.sd_s:	sta svm_f1 + 1
	sty svm_f1 + 2
	sta svf_f1 + 1
	sty svf_f1 + 2
	sta sv_z + 1
	sty sv_z + 2
	sta uv_z + 1
	sty uv_z + 2
	sta uv_w + 1
	sty uv_w + 2
	sec
	sbc #$40
	sta sv_w + 1
	sta svf_w + 1
	tya
	sbc #0
	sta sv_w + 2
	sta svf_w + 2
	rts

sync_vis_miss_mid:
	ldx nm
	cpx #56
	bcs .svm_full
	lda #1
.svm_1:	sta SH_VISCUR + $6000 - 1,x
	dex
	bne .svm_1
	rts
.svm_full:
	lda n0
	sta sv_n0
	lda mvar
	sta v0
	lda #1
	sta v1
	jmp scan_vis_mid

cold_build_shlut:
	tma #6
	pha
	lda #SHBANK
	tam #6
	ldx #1
.p:	stx t0
	txa
	dec a
	clc
	adc #$C0                ; $C0..$C6 -> SHL[p]
	sta .sl+2
	clc
	adc #7                  ; $C7..$CD -> SHR[p]
	sta .sr+2
	cly
.b:	tya
	ldx t0
.l1:	asl a
	dex
	bne .l1
.sl:	sta $C000,y
	lda #8
	sec
	sbc t0
	tax
	tya
.l2:	lsr a
	dex
	bne .l2
.sr:	sta $C700,y
	iny
	bne .b
	ldx t0
	inx
	cpx #8
	bne .p
	clx
.vrl:	txa
	asl a
	asl a
	asl a
	asl a
	sta SH_VRLO + $6000,x
	inx
	cpx #MAXSLOTS
	bne .vrl
	pla
	tam #6
	rts

cold_setup:
	jsr cold_build_shlut
	lda #$C0
	sta .nrd+2
	lda #>TB_NMAP
	sta .nwr+2
	lda #16
	sta v0
	cly
.npg:
.nrd:	lda $C000,y
	and #$7F
	tax
	lda tmp_prop,x
	bpl .nopq
	lda #$80
	bra .nw
.nopq:	txa
.nw:
.nwr:	sta TB_NMAP,y
	iny
	bne .npg
	inc .nrd+2
	inc .nwr+2
	dec v0
	bne .npg

	; Step 2b: Scan rows 15..6 for trailing 100% opaque-near rows & classify row_dense
	lda #16
	sta all_near_r0
	ldx #15
.an_r:	txa
	clc
	adc #>TB_NMAP
	sta .an_rd+2
	cly
.an_c:
.an_rd:	lda TB_NMAP,y
	bmi .an_done
	iny
	bne .an_c
	stx all_near_r0
	dex
	cpx #6
	bcs .an_r
.an_done:
	lda all_near_r0
	sec
	sbc #6
	tax
	lda far_s1_tbl,x
	sta far_s1_t
	clx
.rc_loop:
	txa
	clc
	adc #>TB_NMAP
	sta .rc_rd+2
	stz t0
	stz t1
	cly
.rc_col:
.rc_rd:	lda TB_NMAP,y
	bmi .rc_nx
	lda #1
	sta t0
	tya
	lsr a
	bcs .rc_nx
	inc t1
.rc_nx:	iny
	bne .rc_col
	lda t0
	beq .rc_tr
	lda t1
	cmp #64
	bcs .rc_nr
	lda #1
	bra .rc_st
.rc_nr:	lda #2
	bra .rc_st
.rc_tr:	cla
.rc_st:	sta row_mode,x
	inx
	cpx #16
	bne .rc_loop

	cly
.nw_l:	tya
	clc
	adc nblo
	sta TB_NWLO,y
	lda nbhi
	adc nbhi0
	sta TB_NWHI,y
	iny
	bpl .nw_l

	tma #6
	pha
	lda #NROWBANK
	tam #6
	lda #<$C000
	sta .nb_wl+1
	lda #>$C000
	sta .nb_wl+2
	lda #<$C001
	sta .nb_wh+1
	lda #>$C001
	sta .nb_wh+2
	stz v0
.nb_row:
	lda v0
	clc
	adc #>TB_NMAP
	sta .nb_rd+2
	cly
.nb_col:
.nb_rd:	lda TB_NMAP,y
	bmi .nb_tr
	tax
	lda TB_NWLO,x
	pha
	lda TB_NWHI,x
	bra .nb_st
.nb_tr:	cla
	pha
.nb_st:
.nb_wh:	sta $C001
	pla
.nb_wl:	sta $C000
	lda .nb_wl+1
	clc
	adc #2
	sta .nb_wl+1
	bcc .nb_n1
	inc .nb_wl+2
.nb_n1:	ora #1
	sta .nb_wh+1
	lda .nb_wl+2
	sta .nb_wh+2
	iny
	bne .nb_col
	inc v0
	lda v0
	cmp #16
	bne .nb_row
	pla
	tam #6

	; Step 4: Discover mid (L, R) pairs in row order r = 0..5 (outer) * v = 0..3 (inner), recording mid_r2 & mid_r4!
	clx
	jsr scan_unif
	stz nm
	stz ntot
	stz v1                  ; r = 0..5 (outer so [mid_r2..nm) never appears in rows 0..1!)
.mr_loop:
	lda v1
	cmp #2
	bne .mr_n2
	lda nm
	sta mid_r2
.mr_n2:	cmp #4
	bne .mr_n4
	lda nm
	sta mid_r4
.mr_n4:	stz v0                  ; v = 0..3 (inner)
.mv_loop:
	ldx v0
	lda voff2_lo,x
	sta mw2_0
	lda voff2_hi,x
	sta mw2_1
	lda #$D0
	clc
	adc v1
	sta .m_rd0+2
	sta .m_rd1+2
	lda v0
	asl a
	asl a
	asl a
	asl a
	asl a
	sta t6

	ldx v1
	lda row66_lo,x
	clc
	adc mw2_0
	sta t0
	lda row66_hi,x
	adc mw2_1
	sta t1

	lda #<TB_MW
	clc
	adc t0
	sta .m_wlo+1
	ora #1
	sta .m_whi+1
	lda #>TB_MW
	adc t1
	sta .m_wlo+2
	sta .m_whi+2

	cly
.mc_loop:
	tya
	and #31
	clc
	adc t6
	tax
.m_rd1:	lda $D000,x             ; R = mv[r, y&31]
	sta t3
	tya
	dec a
	and #31
	clc
	adc t6
	tax
.m_rd0:	lda $D000,x             ; L = mv[r, (y-1)&31]
	sta t2
	cmp t3
	bne .m_pair
	lda t3
	beq .m_raw
	bmi .m_pair
	phx
	tax
	lda TB_UNIF,x
	plx
	cmp #0
	beq .m_pair
	lda t3
.m_raw:
	clc
	adc mblo
	sta t4
	lda mbhi
	adc #$10
	bra .m_w
.m_pair:
	jsr find_or_add_mid
	clc
	adc #<POOLT
	sta t4
	lda #>POOLT
	adc #$10
.m_w:	pha
	tya
	asl a
	tax
	lda t4
.m_wlo:	sta TB_MW,x
	pla
.m_whi:	sta TB_MW + 1,x
	txa
	clc
	adc t0
	sta t4
	lda t1
	adc #0
	pha
	lda t4
	clc
	adc #<B6F_MW0
	sta m_off0
	pla
	adc #>B6F_MW0
	sta m_off1
	lda t3
	clc
	adc mblo
	sta t5
	lda mbhi
	adc #$10
	jsr cold_write_b6f
	iny
	cpy #33
	beq .mc_end
	jmp .mc_loop
.mc_end:

	inc v0
	lda v0
	cmp #4
	beq .mv_nx
	jmp .mv_loop
.mv_nx:
	inc v1
	lda v1
	cmp #6
	beq .mv_end
	jmp .mr_loop
.mv_end:

	; Step 5: Discover far (L, R) pairs bottom-up (rows 15..6) -> SH_FW, recording far_r12, far_r9 & far_r7!
	ldx #2
	jsr scan_unif
	lda #SHBANK
	tam #3                  ; MPR3 = SHBANK (SH_FW)
	lda #TBANK
	tam #6
	stz nf
	lda nm
	sta far_r12
	sta far_r9
	sta far_r7
	sta far_search_lo
	lda all_near_r0
	cmp #7
	bcs .fr_start
	jmp .fr_end
.fr_start:
	ldx #15
	lda use_dp
	bne .fr_sv1
	ldx #6
.fr_sv1:
	stx v1
.fr_loop:
	lda v1
	cmp all_near_r0
	bcc .fr_do
	jmp .fc_end
.fr_do:
	lda v1
	stz t5
	asl a
	asl a
	asl a
	asl a
	rol t5
	asl a
	rol t5
	clc
	adc #<(tmp_far + $6000)
	sta .f_rd0+1
	sta .f_rd1+1
	lda #>(tmp_far + $6000)
	adc t5
	sta .f_rd0+2
	sta .f_rd1+2

	ldx v1
	lda far128_lo - 6,x
	sta mw2_0
	clc
	adc #<SH_FW
	sta .f_wlo+1
	ora #1
	sta .f_whi+1
	lda far128_hi - 6,x
	sta mw2_1
	adc #>SH_FW
	sta .f_wlo+2
	sta .f_whi+2

	cly
.fc_loop:
	tya
	and #31
	tax
.f_rd1:	lda $D800,x             ; R = far[r, y&31]
	sta t3
	tya
	dec a
	and #31
	tax
.f_rd0:	lda $D800,x             ; L = far[r, (y-1)&31]
	sta t2
	cmp t3
	bne .f_pair
	lda t3
	beq .f_raw
	bmi .f_pair
	phx
	tax
	lda TB_UNIF + $6000,x
	plx
	cmp #0
	beq .f_pair
	lda t3
.f_raw:
	clc
	adc fblo
	sta t4
	lda fbhi
	adc #$20
	sta t5
	bra .f_ww
.f_pair:
	jsr find_or_add_far
	clc
	adc #<POOLT
	sta t4
	lda #>POOLT
	adc #$20
	sta t5
.f_ww:	tya
	asl a
	tax
	lda t4
.f_wlo:	sta SH_FW,x
	lda t5
.f_whi:	sta SH_FW + 1,x
	txa
	clc
	adc mw2_0
	sta t4
	lda mw2_1
	adc #0
	pha
	lda t4
	clc
	adc #<B6F_FW0
	sta m_off0
	pla
	adc #>B6F_FW0
	sta m_off1
	lda t3
	clc
	adc fblo
	sta t5
	lda fbhi
	adc #$20
	jsr cold_write_b6f
	iny
	cpy #64
	beq .fc_end
	jmp .fc_loop
.fc_end:
	lda use_dp
	bne .fc_dp
	lda v1
	cmp #8
	bcs .fc_u0
	lda ntot
	sta far_r7
.fc_u0:	inc v1
	lda v1
	cmp all_near_r0
	bcc .jmp_frl
	bra .fr_end
.fc_dp:	ldx #12
	ldy #10
	lda is_43
	beq .chk_r12
	ldx #10
	ldy #8
.chk_r12:
	cpx v1
	bne .chk_r10
	lda ntot
	sta far_r12
	sta far_search_lo
.chk_r10:
	cpy v1
	bne .nx_fr
	lda ntot
	sta far_r9
	sta far_search_lo
.nx_fr:	dec v1
	lda v1
	cmp #6
	bcc .fr_44e
.jmp_frl:
	jmp .fr_loop
.fr_44e:lda ntot
	sta far_r7
.fr_end:

	php
	sei
	st0 #1
	st1 #$00
	st2 #$74
	vsel 2
	plp
	lda #<SH_VSAVE
	sta .sv_tai+3
	lda #>SH_VSAVE
	sta .sv_tai+4
	ldy #50
.sv_lp:
.sv_tai:tai $0002, SH_VSAVE, 32
	lda .sv_tai+3
	clc
	adc #32
	sta .sv_tai+3
	bcc .sv_nx
	inc .sv_tai+4
.sv_nx:	dey
	bne .sv_lp

	stz ph_glo
	lda #6
	sta ph_ghi
	stz ph_glo + 1
	stz ph_ghi + 1
	ldy #2
.ph_tbl_l:
	lda ph_glo - 1,y
	clc
	adc ntot
	sta ph_glo,y
	lda ph_ghi - 1,y
	adc #0
	sta ph_ghi,y
	iny
	cpy #8
	bne .ph_tbl_l

	lda use_dp
	beq .sl_st
	lda #$09
	jsr call_7c
.sl_st:	clx                     ; slot s = 0..ntot-1
.sl_loop:
	cpx ntot
	bne .sl_go
	jmp .bake_done
.sl_go:
	stx t7                  ; preserve slot index s
	cly
	cpx nm
	bcc .rd_add
	ldy #2
.rd_add:
	lda pair_l + $6000,x
	clc
	adc mblo,y
	sta t0
	lda mbhi,y
	adc #0
	sta t1
	lda pair_r + $6000,x
	clc
	adc mblo,y
	sta t2
	lda mbhi,y
	adc #0
	sta t3

.rd_tiles:
	jsr read_vram_tile_L
	jsr read_vram_tile_R

	lda use_dp
	beq .bk0_43
	tia cur_R, $1A00, 32
	bra .no_m0_bk
.bk0_43:tii cur_R, cur_tile, 32
	lda t7
	and #7
	tax
	lda mul32_tbl,x
	sta v0
	lda t7
	lsr a
	lsr a
	lsr a
	ora #$80
	sta v1
	ldy #6
	jsr bake_write_tile
.no_m0_bk:

	lda #1
	sta t6
.ph_loop:
	ldy t6
	lda ph_glo,y
	clc
	adc t7
	sta t3                  ; idx_lo
	lda ph_ghi,y
	adc #0
	tay                     ; target bank index in tbank_list
	lda t3
	and #7
	tax
	lda mul32_tbl,x
	sta v0
	lda t3
	lsr a
	lsr a
	lsr a
	ora #$80
	sta v1

	lda t6
.ph_sh:
	dec a
	clc
	adc #>SH_BASE           ; $60..$66 -> SHL[p]
	sta .bshl+2
	clc
	adc #7                  ; $67..$6D -> SHR[p]
	sta .bshr+2
	phy
	ldy #31
.by_loop:
	ldx cur_L,y
.bshl:	lda $6000,x
	ldx cur_R,y
.bshr:	ora $6700,x
	sta cur_tile,y
	dey
	bpl .by_loop
	ply
.ph_write:
	jsr bake_write_tile     ; writes cur_tile to tbank_list[Y]:(v1:v0), restores MPR4=COLDBANK

	inc t6
	lda t6
	cmp #8
	bne .ph_loop
.sl_nx:
	ldx t7
	inx
	jmp .sl_loop
.bake_done:
build_blk_mask:
	lda #TBANK
	tam #3
	lda #SHBANK
	tam #6
	stz v0
.bm_row:
	ldx v0
	lda row_mode,x
	bne .bm_act
	jmp .bm_nxt_r
.bm_act:
	sta t5                  ; 1=bg_then_near (solid <$80), 2=near_then_bg (hole >=$80)
	lda v0
	clc
	adc #>TB_NMAP
	sta .bm_t0+2
	sta .bm_t1+2
	sta .bm_t2+2
	sta .bm_t3+2
	sta .bm_t4+2
	cly
.bm_g4:	lda t5
	cmp #1
	bne .bm_m2
.bm_t0:	lda TB_NMAP,y
	bpl .bm_hit
.bm_t1:	lda TB_NMAP+1,y
	bpl .bm_hit
.bm_t2:	lda TB_NMAP+2,y
	bpl .bm_hit
.bm_t3:	lda TB_NMAP+3,y
	bpl .bm_hit
.bm_t4:	lda TB_NMAP+4,y
	bpl .bm_hit
.bm_z:	cla
	bra .bm_sg
.bm_m2:
	lda .bm_t0+2
	sta .bm_u0+2
	sta .bm_u1+2
	sta .bm_u2+2
	sta .bm_u3+2
	sta .bm_u4+2
.bm_u0:	lda TB_NMAP,y
	bmi .bm_hit
.bm_u1:	lda TB_NMAP+1,y
	bmi .bm_hit
.bm_u2:	lda TB_NMAP+2,y
	bmi .bm_hit
.bm_u3:	lda TB_NMAP+3,y
	bmi .bm_hit
.bm_u4:	lda TB_NMAP+4,y
	bpl .bm_z
.bm_hit:lda #1
.bm_sg:	sta SH_G4+$6000,y
	iny
	cpy #252
	bne .bm_g4

	ldx v0
	lda bmsk_lo,x
	sta .bm_st+1
	lda bmsk_hi,x
	sta .bm_st+2
	clx
	cly
.bm_p:	stz v1
	lda SH_G4+$6000+0,y
	lsr a
	ror v1
	lda SH_G4+$6000+4,y
	lsr a
	ror v1
	lda SH_G4+$6000+8,y
	lsr a
	ror v1
	lda SH_G4+$6000+12,y
	lsr a
	ror v1
	lda SH_G4+$6000+16,y
	lsr a
	ror v1
	lda SH_G4+$6000+20,y
	lsr a
	ror v1
	lda SH_G4+$6000+24,y
	lsr a
	ror v1
	lda SH_G4+$6000+28,y
	lsr a
	ror v1
	lda v1
.bm_st:	sta BLK_MASK,x
	iny
	iny
	inx
	cpx #112
	bne .bm_p
.bm_nxt_r:
	inc v0
	lda v0
	cmp #16
	beq .bm_done
	jmp .bm_row
.bm_done:
	rts

; ---- Cold Setup Helpers (MPR3=TBANK for mid, MPR6=TBANK for far) ----
find_or_add_mid:
	clx
.l:	cpx nm
	beq .add
	lda pair_l,x
	cmp t2
	bne .nx
	lda pair_r,x
	cmp t3
	beq .hit
.nx:	inx
	bra .l
.add:	lda nm
	cmp #MAXSLOTS
	bcc .ok
	dex
	txa
	rts
.ok:	tax
	lda t2
	sta pair_l,x
	lda t3
	sta pair_r,x
	inc nm
	inc ntot
.hit:	txa
	rts

find_or_add_far:
	ldx far_search_lo
.l:	cpx ntot
	beq .add
	lda pair_l + $6000,x
	cmp t2
	bne .nx
	lda pair_r + $6000,x
	cmp t3
	beq .hit
.nx:	inx
	bra .l
.add:	lda ntot
	cmp #182                ; max 182 slots so 7*182 <= 1274 <= 1280 ($6A..$6E; $6F 100% free for FW0/MW0)!
	bcc .ok
	ldx nm
.fb:	cpx far_search_lo
	bcs .fb_end
	lda pair_l + $6000,x
	cmp t2
	bne .fbn
	lda pair_r + $6000,x
	cmp t3
	beq .hit
.fbn:	inx
	bra .fb
.fb_end:ldx ntot
	dex
	txa
	rts
.ok:	tax
	lda t2
	sta pair_l + $6000,x
	lda t3
	sta pair_r + $6000,x
	inc nf
	inc ntot
.hit:	txa
	rts
far_search_lo:.db 0

set_vmarr:
	sta t5
	txa
	asl a
	asl a
	asl a
	asl a
	sta .vl+1
	txa
	lsr a
	lsr a
	lsr a
	lsr a
	sta .vh+1
	lda t5
	asl a
	asl a
	asl a
	asl a
	ora .vh+1
	sta .vh+1
	php
	sei
	st0 #1
.vl:	lda #0
	sta $0002
.vh:	lda #0
	sta $0003
	vsel 2
	plp
	rts

read_vram_tile_L:
	ldx t0
	lda t1
	jsr set_vmarr
	tai $0002, cur_L, 32
	rts

read_vram_tile_R:
	ldx t2
	lda t3
	jsr set_vmarr
	tai $0002, cur_R, 32
	rts

cold_imm_step:
	jsr cold_prebuild_imm
	jsr cold_prebuild_imm_far
	; When standing still (cam_dir==0) at mph==0 / fph==0, ALSO keep snap0_m & snap0_f warm for first step!
	lda cam_dir
	bne cis_r
	lda nm
	beq .cis_sf
	lda mph
	bne .cis_sf
	stz mid_b6f
	jsr cold_imm_mid_go
.cis_sf:jsr chk_far_vis_ok
	bcs cis_r
	lda fph
	bne cis_r
	lda n0
	sta t0
	lda fc0
	sta t1
	stz t7
cis_fg:	jsr try_direct_far
	stz far_direct_bk
	bcc cis_r
	jmp cold_inc_far
cis_r:	rts

; Carry clear iff all_near_r0 >= 7 && nf != 0.
chk_far_vis_ok:
	lda all_near_r0
	cmp #7
	bcc .cfv_no
	lda nf
	bne .cfv_ok
	sec
.cfv_no:rts
.cfv_ok:clc
	rts

cold_prebuild_imm_far:
	lda shown_ok
	beq .cpif_r
	jsr chk_far_vis_ok
	bcs .cpif_r
	lda imm_n0
	cmp n0
	bne .cpif_r
	ldx shown
	lda b_fval,x
	beq .cpif_do
	lda b_fn0,x
	cmp imm_n0
	bne .cpif_do
	lda b_fc0,x
	cmp imm_fc0
	bne .cpif_do
	lda b_fph0,x
	cmp imm_fb0
	beq .cpif_r
.cpif_do:
	lda imm_n0
	sta t0
	lda imm_fc0
	sta t1
	lda imm_fb0
	sta t7
	bra cis_fg
.cpif_r:rts

cold_prebuild:
	lda use_dp
	bne .cpb_go
	lda next_n0
	cmp n0
	beq .cpb_r0
.cpb_go:
	jsr cold_prebuild_mid
	jmp cold_prebuild_far
.cpb_r0:rts

cold_prebuild_imm:
	lda shown_ok
	beq .cpi_r0
	lda nm
	beq .cpi_r0
	lda imm_n0
	cmp n0
	bne .cpi_r0
	ldx shown
	lda b_mval,x
	beq .cpi_im
	lda b_mn0,x
	cmp imm_n0
	bne .cpi_im
	lda b_mvar,x
	cmp imm_mvar
	bne .cpi_im
	lda b_mph0,x
	cmp imm_mb0
	bne .cpi_im
	lda imm_mb0
	beq cold_scan_imm_m0
.cpi_r0:rts
.cpi_im:
	lda imm_mb0
	sta mid_b6f
	jsr cold_imm_mid_go
	lda imm_mb0
	bne .cpi_r0
	bra cold_scan_imm_m0

cold_imm_mid_go:
	lda n0
	sta t0
	lda imm_mvar
	sta t1
	lda #1
	sta t7
	jmp cold_inc_mid
cold_scan_imm_m0:
	lda snap1_m_ok
	beq .cpi_r
	lda snap1_mb0
	bne .cpi_r
	lda snap1_mn0
	cmp n0
	bne .cpi_r
	lda snap1_mvar
	cmp imm_mvar
	bne .cpi_r
	lda n0
	sta t0
	lda imm_mvar
	sta t1
	stz t7
	bra cold_vis_pm_chk
.cpi_r:	rts

; Check/update vis_pm cache for (t0=n0, t1=mvar). t7==0 -> pb_chk_vlim_9, else pb_chk_vlim_m.
cold_vis_pm_chk:
	lda vis_pm_ok
	beq .vpm_sv
	lda vis_pm_n0
	cmp t0
	bne .vpm_sv
	lda vis_pm_mv
	cmp t1
	beq .vpm_r
.vpm_sv:lda t7
	bne .vpm_cm
	jsr pb_chk_vlim_9
	bra .vpm_go
.vpm_cm:jsr pb_chk_vlim_m
.vpm_go:bcs .vpm_r
	lda t0
	sta sv_n0
	lda t1
	sta v0
	stz v1
	jsr scan_vis_mid
	lda #1
	sta vis_pm_ok
	lda t0
	sta vis_pm_n0
	lda t1
	sta vis_pm_mv
.vpm_r:	rts

scan_unif:
	tma #6
	pha
	lda mblo,x
	sta .su_bl+1
	lda mbhi,x
	sta .su_bh+1
	lda #TBANK
	tam #6
	ldx #127
.su_lp:	txa
	clc
.su_bl:	adc #0
	sta .su_sl+1
.su_bh:	lda #0
	adc #0
	ldy #4
.su_s4:	asl .su_sl+1
	rol a
	dey
	bne .su_s4
	php
	sei
	ldy #$01
	sty <VDCREG
	sty $0000
.su_sl:	ldy #0
	sty $0002
	sta $0003
	ldy #$02
	sty <VDCREG
	sty $0000
	tai $0002, TB_UNIF + $6080, 32
	plp
	ldy #31
.su_ck:	lda TB_UNIF + $6080,y
	beq .su_ok
	inc a
	bne .su_no
.su_ok:	dey
	bpl .su_ck
	lda #1
	bra .su_st
.su_no:	cla
.su_st:	sta TB_UNIF + $6000,x
	dex
	bpl .su_lp
	pla
	tam #6
	rts

cold_prebuild_mid:
	lda nm
	bne .cpm_nmok
	rts
.cpm_nmok:
	lda shown_ok
	beq .cpm_bld
	lda shown
	eor #1
	tax
	lda b_mval,x
	beq .cpm_bld
	lda b_mn0,x
	cmp next_n0
	bne .cpm_bld
	lda b_mvar,x
	cmp next_mvar
	bne .cpm_bld
	lda b_mph0,x
	cmp next_mb0
	bne .cpm_bld
	lda next_mb0
	beq .cpm_n0
	jmp .cpm_b1w            ; once other is ready & shown finished dn=2, warm SNAP1_M(next_n0, dn2_mvar) + vis_pm!
.cpm_n0:
	lda vis_pm_ok
	beq .cpm_bld
	lda vis_pm_n0
	cmp next_n0
	bne .cpm_bld
	lda vis_pm_mv
	cmp next_mvar
	bne .cpm_bld
.cpm_r0:rts
.cpm_bld:
	lda next_n0
	sta t0
	lda next_mvar
	sta t1
	stz t7
	lda next_mb0
	sta mid_b6f
	jsr cold_inc_mid
	lda next_mb0
	bne .cpm_r0
	lda snap0_m_ok
	beq .cpm_r0
	lda snap0_mb0
	bne .cpm_r0
	lda snap0_mn0
	cmp next_n0
	bne .cpm_r0
	lda snap0_mvar
	cmp next_mvar
	bne .cpm_r0
.cpm_ckv:
	lda next_n0
	sta t0
	lda next_mvar
	sta t1
	lda #1
	sta t7
	jmp cold_vis_pm_chk
.cpm_b1w:
	ldx shown
	lda b_mval,x
	beq .cpm_r1
	lda b_mn0,x
	cmp n0
	bne .cpm_r1
	lda b_mvar,x
	cmp mvar
	bne .cpm_r1
	lda b_mph0,x
	bne .cpm_r1
	lda next_n0
	sta t0
	lda dn2_mvar
	sta t1
	lda #1
	sta t7
	stz mid_b6f
	jsr cold_inc_mid
	lda snap1_m_ok
	beq .cpm_r1
	lda snap1_mb0
	bne .cpm_r1
	lda snap1_mn0
	cmp next_n0
	bne .cpm_r1
	lda snap1_mvar
	cmp dn2_mvar
	bne .cpm_r1
	lda next_n0
	sta t0
	lda dn2_mvar
	sta t1
	stz t7
	jmp cold_vis_pm_chk
.cpm_r1:rts

cold_prebuild_far:
	jsr chk_far_vis_ok
	bcc .cpf_nfok
	rts
.cpf_nfok:
	lda shown_ok
	beq .cpf_bld
	lda shown
	eor #1
	tax
	lda b_fval,x
	beq .cpf_bld
	lda b_fn0,x
	cmp next_fn0
	bne .cpf_bld
	lda b_fc0,x
	cmp next_fc0
	bne .cpf_bld
	lda b_fph0,x
	cmp next_fb0
	bne .cpf_bld
	lda next_fb0
	bne .cpf_r0
	lda vis_pf_ok
	beq .cpf_bld
	lda vis_pf_n0
	cmp next_fn0
	bne .cpf_bld
	lda vis_pf_fc
	cmp next_fc0
	bne .cpf_bld
.cpf_r0:rts
.cpf_bld:
	lda next_fn0
	sta t0
	lda next_fc0
	sta t1
	lda next_fb0
	sta t7
	jsr try_direct_far
	stz far_direct_bk
	bcc .cpf_dok
	jsr cold_inc_far
	lda next_fb0
	bne .cpf_ret
.cpf_ck0:
	lda snap0_f_ok
	beq .cpf_ret
	lda snap0_fn0
	cmp next_fn0
	bne .cpf_ret
	lda snap0_fc0
	cmp next_fc0
	bne .cpf_ret
	bra .cpf_vck
.cpf_dok:
	lda next_fb0
	bne .cpf_ret
.cpf_vck:
	lda vis_pf_ok
	beq .cpf_sv
	lda vis_pf_n0
	cmp next_fn0
	bne .cpf_sv
	lda vis_pf_fc
	cmp next_fc0
	beq .cpf_ret
.cpf_sv:
	jsr pb_chk_vlim_f
	bcs .cpf_ret
cpf_sv_go = *
	lda next_fn0
	sta sv_n0
	lda next_fc0
	sta v0
	stz v1
	jsr scan_vis_far
	lda #1
	sta vis_pf_ok
	lda next_fn0
	sta vis_pf_n0
	lda next_fc0
	sta vis_pf_fc
.cpf_ret:
	rts

cold_prebuild_alt:
	; NEVER touch SH_SNAP until BOTH shown (imm) AND hidden buffer other (next_n0) are 100% pre-drawn!
	lda shown_ok
	bne .cpa_g1
	rts
.cpa_g1:lda ps_f0_pend
	bne .cpa_no
.cpa_st0:
	lda shown
	eor #1
	tax
	lda nm
	beq .cpa_cf
	lda b_mval,x
	beq .cpa_no
	lda b_mn0,x
	cmp next_n0
	bne .cpa_no
	lda b_mvar,x
	cmp next_mvar
	bne .cpa_no
	lda b_mph0,x
	cmp next_mb0
	bne .cpa_no
.cpa_cf:lda all_near_r0
	cmp #7
	bcc .cpa_cn
	lda b_fval,x
	beq .cpa_no
	lda b_fn0,x
	cmp next_fn0
	bne .cpa_no
	lda b_fc0,x
	cmp next_fc0
	bne .cpa_no
	lda b_fph0,x
	cmp next_fb0
	bne .cpa_no
.cpa_cn:lda all_near_r0
	cmp #16
	bcs .cpa_ok0
	lda b_nval,x
	beq .cpa_no
	lda b_nn0,x
	cmp next_n0
	bne .cpa_no
.cpa_ok0:
	lda pdo_m_ok
	ora pdo_m_ok+1
	ora pdo_f_ok
	ora pdo_f_ok+1
	bne .cpa_no
	jmp .alt_chk43
.cpa_no:
.alt_ret:
	rts
.alt_chk43:
	lda nm
	beq .a43_sk
	lda mph
	beq .a43_sk
	lda next_mb0
	beq .a43_sk
	lda cam_dir
	cmp #2
	beq .a43_sk
	lda imm_n0
	cmp n0
	bne .a43_ok             ; at dn==6, next frame flips to next_n0 -> shown never reads SH_SNAP Mid again!
	lda imm_mb0
	bne .a43_ok
	ldx shown
	lda b_mval,x
	beq .a43_sk
	lda b_mn0,x
	cmp imm_n0
	bne .a43_sk
	lda b_mvar,x
	cmp imm_mvar
	bne .a43_sk
	lda b_mph0,x
	cmp imm_mb0
	beq .a43_ok
.a43_sk:jmp .alt_ac_ck
.a43_ok:lda next_n0
	sta t0
	lda dn2_mvar
	sta t1
	lda #1
	sta t7
	stz mid_b6f
	jsr cold_inc_mid
	lda snap1_m_ok
	beq .alt_ac_ck
	lda snap1_mb0
	bne .alt_ac_ck
	lda snap1_mn0
	cmp next_n0
	bne .alt_ac_ck
	lda snap1_mvar
	cmp dn2_mvar
	bne .alt_ac_ck
	lda nm
	cmp #56
	bcc .alt_ac_ck          ; nm < 56 uses 0.4-tick fast-fill!
	lda vis_pm_ok
	beq .a43_v
	lda vis_pm_n0
	cmp next_n0
	bne .a43_v
	lda vis_pm_mv
	cmp dn2_mvar
	beq .alt_ac_ck
.a43_v:	lda imm_n0
	cmp n0
	beq .alt_ac_ck
	lda next_n0
	sta t0
	lda dn2_mvar
	sta t1
	stz t7
	jsr cold_vis_pm_chk
.alt_ac_ck:
	lda is_43
	beq .alt_r00
.a43_43:lda vis_pf_ok
	beq .a43_fv
	lda vis_pf_n0
	cmp next_fn0
	bne .a43_fv
	lda vis_pf_fc
	cmp next_fc0
	beq .alt_r00
.a43_fv:jsr pb_chk_vlim_9
	bcs .alt_r00
	jmp cpf_sv_go
.alt_r00:
	rts

pw_set_t0t1:
	lda pw_k
	asl a
	sta t0
	lda pw_k
	clc
	adc #31
	and #31
	sta t1
	rts

pw_k:		.db 0
pw_cnt:		.db 0

cold_prewarm_n0:
	stz ac_cur_slot
	lda SCENE
	cmp #45
	bne .pw_sl0
	inc ac_cur_slot
.pw_sl0:lda n0
	cmp #8
	bcc .dir_r
	lda #2
	bra .dir_s
.dir_r:	lda #1
.dir_s:	sta last_move_dir
	lda ac_ok
	beq .pw_ge
	lda all_near_r0
	cmp #7
	bcc .pw_ge
	lda nf
	beq .pw_ge
	lda is_43
	beq .pw_go0
	jsr ac_build_tag
	jmp .pw_ef_bake
.pw_ge:	jmp .pw_ent
.pw_go0:
	jsr ac_build_tag
	jsr ac_prep_tag_p0
	tai $1A00, cur_L + $6000, 32
	ldx #31
.pw_tc:	lda cur_tile + $6000,x
	cmp cur_L + $6000,x
	bne .pw_ms
	dex
	bpl .pw_tc
	lda #$FF
	ldx #14
.pw_hs:	sta ac_e0_bits,x
	dex
	bpl .pw_hs
	lda #1
	sta ac_vf_ok
	stz scd_s1_ok
	stz scd_78_ok
	stz scd_odd_ok
	stz scd_6e_ok
	jmp .pw_ef_bake
.pw_ms:
	jsr ac_prep_tag_p0
	stz $1A00
	stz ac_vf_ok
	lda nf
	cmp #56
	bcc .vf_all_dn
	cmp #129
	bcs .vf_all_dn
	stz snap0_f_ok
	stz pw_k
.vf_lp:	lda pw_k
	sta sv_n0
	dec a
	lsr a
	and #31
	sta v0
	stz v1
	jsr svf_scan
	lda pw_k
	jsr ac_prep_vf_p0
	ldx nm
	ldy #16
.pk_b:	stz t2
	lda #8
	sta t3
.pk_1:	clc
	cpx ntot
	bcs .pk_r
	lda SH_VISPRE + $6000,x
	inx
	lsr a
.pk_r:	ror t2
	dec t3
	bne .pk_1
	lda t2
	sta $1A00
	dey
	bne .pk_b
	inc pw_k
	lda pw_k
	cmp #225
	bcc .vf_lp
	inc ac_vf_ok
.vf_all_dn:

	stz scd_78_ok
	stz scd_s1_ok
	stz scd_odd_ok
	stz scd_6e_ok
	stz pw_k
.eb_lp:	stz snap0_f_ok
	stz snap1_f_ok
	stz p0_f_act
	stz p1_f_act
	jsr pw_set_t0t1
	stz t7
	jsr cold_snap_far
	inc pw_k
	lda pw_k
	cmp #120
	bcc .eb_lp

	jsr ac_build_tag
	jsr ac_prep_tag_p0
	tia cur_tile + $6000, $1A00, 32

.pw_ef_bake:
	lda #$18
	jsr call_7c
.pw_ent:
	lda nm
	beq .pw_ef
	stz mid_b6f
	lda n0
	sta t0
	lda mvar
	sta t1
	stz t7
	jsr cold_snap_mid
	stz mid_b6f
	lda n0
	sta t0
	lda mvar
	sta t1
	lda #1
	sta t7
	jsr cold_snap_mid
	jsr sync_vis_miss_mid
	lda #1
	sta vis_cm_ok
	sta vis_pm_ok
	lda n0
	sta vis_cm_n0
	sta vis_pm_n0
	lda mvar
	sta vis_cm_mv
	sta vis_pm_mv
	clx
.pw_cpm:lda SH_VISCUR + $6000,x
	sta SH_VISPRE + $6000,x
	inx
	cpx nm
	bcc .pw_cpm

.pw_ef:	lda all_near_r0
	cmp #7
	bcc .pw_rt
	lda nf
	beq .pw_rt
	lda n0
	sta t0
	lda fc0
	sta t1
	stz t7
	jsr cold_snap_far
	lda is_43
	bne .pw_f1e
	lda n0
	bit #1
	bne .pw_evf
.pw_f1e:lda n0
	sta t0
	lda fc0
	sta t1
	lda #1
	sta t7
	jsr cold_snap_far
.pw_evf:jsr sync_vis_miss_far
	lda #1
	sta vis_cf_ok
	sta vis_pf_ok
	lda n0
	sta vis_cf_n0
	sta vis_pf_n0
	lda fc0
	sta vis_cf_fc
	sta vis_pf_fc
	ldx nm
.pw_cpf:lda SH_VISCUR + $6000,x
	sta SH_VISPRE + $6000,x
	inx
	cpx ntot
	bcc .pw_cpf
.pw_rt:	rts

ac_e0_test_k:
	lda t6
	and #7
	tax
	lda t6
	lsr a
	lsr a
	lsr a
	tay
	lda ac_e0_bits,y
	and bit8_tbl,x
	rts

ac_e0_set_k:
	lda t6
	and #7
	tax
	lda t6
	lsr a
	lsr a
	lsr a
	tay
	lda ac_e0_bits,y
	ora bit8_tbl,x
	sta ac_e0_bits,y
	rts

slot_e0_mid:	.db $00, $45
slot_e0_hi:	.db $04, $05
slot_vf_lo:	.db $60, $60
slot_vf_mid:	.db $35, $7A
slot_vf_hi:	.db $05, $06
slot_tag_mid:	.db $44, $89

ac_prep_e0_p0:
	phy
	stz ae_hi
	lda t6
	asl a
	asl a                   ; (4*k)&FF, C=(4*k)>>8
	sta ae_lo
	rol ae_hi
	clc
	lda ae_lo
	adc t6
	sta ae_lo
	lda ae_hi
	adc #0
	sta ae_hi               ; 5*k (<= 595)
	asl ae_lo
	rol ae_hi
	asl ae_lo
	rol ae_hi               ; 20*k (<= 2380)
	lda t6
	lsr a
	pha
	cla
	ror a
	adc ae_lo
	sta $1A02               ; (k*660)&$FF
	pla
	adc ae_hi
	sta ae_hi
	cla
	rol a
	sta ae_bk
	lda t6
	asl a                   ; 2*k (<= 238, C=0)
	adc ae_hi
	sta ae_hi
	bcc .ae_nc
	inc ae_bk
.ae_nc:	ldy ac_cur_slot
	clc
	lda ae_hi
	adc slot_e0_mid,y
	sta $1A03
	lda ae_bk
	adc slot_e0_hi,y
	ply
ac_prep_p0_hi:
	sta $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	rts
ae_lo:	.db 0
ae_hi:	.db 0
ae_bk:	.db 0

ac_prep_vf_p0:
	pha
	lsr a
	lsr a
	lsr a
	lsr a
	sta vf_mid
	pla
	asl a
	asl a
	asl a
	asl a
	ldy ac_cur_slot
	clc
	adc slot_vf_lo,y
	sta $1A02
	lda vf_mid
	adc slot_vf_mid,y
	sta $1A03
	lda slot_vf_hi,y
	adc #0
	bra ac_prep_p0_hi
vf_mid:	.db 0

ac_prep_tag_p0:
	ldy ac_cur_slot
	lda #$60
	sta $1A02
	lda slot_tag_mid,y
	sta $1A03
	lda slot_vf_hi,y
	bra ac_prep_p0_hi

ac_build_tag:
	ldx #4
.bt_m:	lda .bt_sig,x
	sta cur_tile + $6000,x
	dex
	bpl .bt_m
	lda SCENE
	sta cur_tile + $6000 + 5
	tii nm, cur_tile + $6000 + 6, 3
	lda all_near_r0
	sta cur_tile + $6000 + 9
	tii row_mode, cur_tile + $6000 + 10, 13
	tii nblo, cur_tile + $6000 + 23, 9
	rts
.bt_sig:.db "YS3F4"

; Synchronous Mid snapshot entry (resumes any partial rows and completes all 6 rows).
cold_snap_mid:
	lda #$FF
	sta pb_rlim
; Per-row resumable Mid snapshot builder (t0=n0, t1=mvar, t7=bset, bounded by pb_rlim if != $FF).
cold_inc_mid:
	lda t7
	bne .cim_1
	lda snap0_m_ok
	beq .cim_bld
	lda snap0_mb0
	cmp mid_b6f
	bne .cim_bld
	lda snap0_mn0
	cmp t0
	bne .cim_bld
	lda snap0_mvar
	cmp t1
	bne .cim_bld
	stz mid_b6f
	rts
.cim_1:	lda snap1_m_ok
	beq .cim_bld
	lda snap1_mb0
	cmp mid_b6f
	bne .cim_bld
	lda snap1_mn0
	cmp t0
	bne .cim_bld
	lda snap1_mvar
	cmp t1
	bne .cim_bld
	stz mid_b6f
	rts

.cim_bld:
	lda is_43
	beq .cim_cpu
	jsr try_card_m43
	bcs .cim_cpu
	rts
.cim_cpu:
	lda t7
	bne .cim_p1
	lda p0_m_act
	beq .cim_i0
	lda p0_mb0
	cmp mid_b6f
	bne .cim_i0
	lda p0_mn0
	cmp t0
	bne .cim_i0
	lda p0_mvar
	cmp t1
	bne .cim_i0
	ldy p0_mrow
	bra .cim_go
.cim_i0:stz snap0_m_ok
	stz sp1_m_ok
	lda #1
	sta p0_m_act
	lda mid_b6f
	sta p0_mb0
	tii t0, p0_mn0, 2
	stz p0_mrow
	cly
	bra .cim_go
.cim_p1:
	lda p1_m_act
	beq .cim_i1
	lda p1_mb0
	cmp mid_b6f
	bne .cim_i1
	lda p1_mn0
	cmp t0
	bne .cim_i1
	lda p1_mvar
	cmp t1
	bne .cim_i1
	ldy p1_mrow
	bra .cim_go
.cim_i1:stz snap1_m_ok
	lda #1
	sta p1_m_act
	lda mid_b6f
	sta p1_mb0
	tii t0, p1_mn0, 2
	stz p1_mrow
	cly
.cim_go:
	sty t4
	lda n0
	pha
	lda t0
	sta n0
	ldx t1
	lda mid_b6f
	bne .cim_mw0
	lda #<TB_MW
	ldy #>TB_MW
	bra .cim_mwa
.cim_mw0:
	lda #<B6F_MW0
	ldy #>B6F_MW0
.cim_mwa:
	clc
	adc voff2_lo,x
	sta mw2_0
	tya
	adc voff2_hi,x
	sta mw2_1

.cim_lp:
	lda t4
	cmp #6
	bcs .cim_done
	lda pb_rlim
	cmp #$FF
	beq .cim_do
	jsr pb_chk_frames_vb
	bcs .cim_pause
	cmp pb_rlim
	bcs .cim_pause
.cim_do:
	ldx t4
	lda row_mode,x
	beq .cim_nx
	lda mw2_0
	clc
	adc row66_lo,x
	sta t2
	lda mw2_1
	adc row66_hi,x
	sta t3
	jsr compose_snap_t4
.cim_nx:inc t4
	bra .cim_lp

.cim_pause:
	stz mid_b6f
	lda t4
	ldx t7
	bne .cim_s1
	sta p0_mrow
	bra .cim_pr
.cim_s1:sta p1_mrow
.cim_pr:pla
	sta n0
	rts

.cim_done:
	stz mid_b6f
	pla
	sta n0
	lda t7
	bne .cim_d1
	stz p0_m_act
	lda p0_mb0
	sta snap0_mb0
	lda p0_mn0
	sta t0
	sta snap0_mn0
	lda p0_mvar
	sta t1
	sta snap0_mvar
	lda #1
	sta snap0_m_ok
	jmp sync_sp1_mid
.cim_d1:
	stz p1_m_act
	lda p1_mb0
	sta snap1_mb0
	lda p1_mn0
	sta t0
	sta snap1_mn0
	lda p1_mvar
	sta t1
	sta snap1_mvar
	lda #1
	sta snap1_m_ok
	rts

cif_use78:.db 0
cold_prep_snap_far:
	ldx is_43
	beq .cps_go
	stz t1
.cps_go:jsr try_direct_far
	bcs cold_snap_far
	rts

; Synchronous Far snapshot entry (resumes any partial rows and completes rows 6..all_near_r0-1).
cold_snap_far:
	lda #$FF
	sta pb_rlim
; Per-row resumable Far snapshot builder (t0=n0, t1=fc0, t7=bset, bounded by pb_rlim if != $FF).
cold_inc_far:
	lda t7
	bne .cif_1
	lda snap0_f_ok
	beq .cif_ac
	lda snap0_fn0
	cmp t0
	bne .cif_ac
	lda snap0_fc0
	cmp t1
	bne .cif_ac
	jmp cif_wr
.cif_1:	lda snap1_f_ok
	beq .cif_ac
	lda snap1_fn0
	cmp t0
	bne .cif_ac
	lda snap1_fc0
	cmp t1
	bne .cif_ac
	rts
.cif_gb0:
	jmp .cif_bld
.cif_ac:
	lda ac_ok
	beq .cif_gb0
	jsr try_card_ef
	bcc .cif_hit_ef
	lda is_43
	bne .cif_gb0
	lda t7
	bne .cif_gb0
	bra .cif_t0
.cif_hit_ef:
	rts

.cif_t0:
	lda t0
	cmp #240
	bcs .cif_gb0
	lsr a
	sta t6
	jsr ac_e0_test_k
	beq .cif_gb
	lda t0
	bit #1
	bne .cif_go_odd
	lda t6
	clc
	adc #31
	and #31
	cmp t1
	bne .cif_gb
	lda pb_rlim
	cmp #$FF
	beq .cif_he0
	jsr pb_chk_frames_vb
	bcs .cif_abr0
	cmp pb_rlim
	bcs .cif_abr0
	cmp #112
	bcs .cif_abr0
.cif_he0:
	jsr ac_prep_e0_p0
	jsr ac_rd_dacc
	stz p0_f_act
	lda #1
	sta snap0_f_ok
	lda t0
	sta snap0_fn0
	lda t1
	sta snap0_fc0
.cif_abr0:
	rts
.cif_go_odd:
	jmp .cif_odd0
.cif_gb:jmp .cif_bld

.cif_odd0:
	lda t6
	and #31
	cmp t1
	bne .cif_gb
	lda pb_rlim
	cmp #$FF
	beq .cif_ho0
	jsr pb_chk_frames_vb
	bcs .cif_abr0
	cmp pb_rlim
	bcs .cif_abr0
	cmp #111
	bcs .cif_abr0
.cif_ho0:
	lda $DACA
	pha
	lda $DACB
	pha
	jsr ac_prep_e0_p0
	jsr ac_rd_daca
	pla
	sta $DACB
	pla
	sta $DACA
.cif_ors:
	lda t0
	clc
	adc #32
	sta t6
	lda t1
	asl a
	sta t5
	ldx #6
.od_lp:	cpx all_near_r0
	bcs .od_dn
	lda row_mode,x
	beq .od_nx
	lda snap_lo,x
	clc
	adc #64
	sta .od_wl + 1
	ora #1
	sta .od_wh + 1
	jsr snap_hi_t7
	adc #0
	sta .od_wl + 2
	sta .od_wh + 2
	txa
	clc
	adc #>TB_NMAP
	sta .od_nm + 2
	ldy t6
.od_nm:	lda $6600,y
	bmi .od_bg
	tay
	lda TB_NWLO,y
	pha
	lda TB_NWHI,y
	bra .od_wr
.od_bg:	lda far128_lo - 6,x
	clc
	adc t5
	adc #<(SH_FW + $6000)
	sta .od_fl + 1
	ora #1
	sta .od_fh + 1
	lda far128_hi - 6,x
	adc #>(SH_FW + $6000)
	sta .od_fl + 2
	sta .od_fh + 2
.od_fl:	lda $D440
	pha
.od_fh:	lda $D441
.od_wr:
.od_wh:	sta $DB0D
	pla
.od_wl:	sta $DB0C
.od_nx:	inx
	bra .od_lp
.od_dn:	stz p0_f_act
	lda #1
	sta snap0_f_ok
	lda t0
	sta snap0_fn0
	lda t1
	sta snap0_fc0
	rts

.cif_bld:
	lda t7
	bne .cif_p1
	lda p0_f_act
	beq .cif_i0
	lda p0_fn0
	cmp t0
	bne .cif_i0
	lda p0_fc0
	cmp t1
	bne .cif_i0
	ldy p0_frow
	bra .cif_go
.cif_i0:stz snap0_f_ok
	stz sp1_f_ok
	lda #1
	sta p0_f_act
	lda t0
	sta p0_fn0
	lda t1
	sta p0_fc0
	ldy #6
	sty p0_frow
	bra .cif_go
.cif_p1:
	lda p1_f_act
	beq .cif_i1
	lda p1_fn0
	cmp t0
	bne .cif_i1
	lda p1_fc0
	cmp t1
	bne .cif_i1
	ldy p1_frow
	bra .cif_go
.cif_i1:stz snap1_f_ok
	lda #1
	sta p1_f_act
	lda t0
	sta p1_fn0
	lda t1
	sta p1_fc0
	ldy #6
	sty p1_frow
.cif_go:
	sty t4
	lda n0
	pha
	lda fc0
	pha
	lda t0
	sta n0
	lda t1
	sta fc0

.cif_lp:
	lda t4
	cmp all_near_r0
	bcs .cif_done
	lda pb_rlim
	cmp #$FF
	beq .cif_do
	jsr pb_chk_frames_vb
	bcs .cif_pause
	cmp pb_rlim
	bcs .cif_pause
.cif_do:
	ldx t4
	lda row_mode,x
	beq .cif_nx
	jsr load_far_t2t3
	jsr compose_snap_t4
.cif_nx:inc t4
	bra .cif_lp

.cif_pause:
	lda t4
	ldx t7
	bne .cif_s1
	sta p0_frow
	bra .cif_pr
.cif_s1:sta p1_frow
.cif_pr:pla
	sta fc0
	pla
	sta n0
	rts

.cif_done:
	pla
	sta fc0
	pla
	sta n0
	lda t7
	bne .cif_d1
	stz p0_f_act
	lda p0_fn0
	sta t0
	sta snap0_fn0
	lda p0_fc0
	sta t1
	sta snap0_fc0
	lda #1
	sta snap0_f_ok
	bra cif_wr
.cif_d1:
	stz p1_f_act
	lda p1_fn0
	sta t0
	sta snap1_fn0
	lda p1_fc0
	sta t1
	sta snap1_fc0
	lda #1
	sta snap1_f_ok
	rts
cif_wr:
	lda t7
	bne .skw0
	lda pb_defer_ac
	bne .skw0
	lda is_43
	bne .skw0
	lda ac_ok
	beq .skw0
	lda in_ownrows
	bne .skw0
	lda t0
	cmp #240
	bcs .skw0
	bit #1
	beq .evok
.skw0:	rts
.evok:	lsr a
	sta t6
	clc
	adc #31
	and #31
	cmp t1
	bne .skw
	jsr ac_e0_test_k
	bne .skw
.wgo:	lda pb_rlim
	cmp #$FF
	beq .wdo
	jsr pb_chk_frames_vb
	bcs .skw
	cmp pb_fclim
	bcs .skw
.wdo:	jsr ac_prep_e0_p0
	jsr ac_wr_dacc
	jsr ac_e0_set_k
.skw:	rts

; Per-row resumable BAT pre-draw into other = shown ^ 1 when next_n0 != n0!
cold_pre_draw_other:
	lda shown_ok
	bne .pdo_s0
	rts
.pdo_s0:lda use_dp
	bne .pdo_s0b
	lda next_n0
	cmp n0
	bne .pdo_s0b
	rts
.pdo_s0b:
	jsr pdo_chk
	bcc .pdo_s1
	rts
.pdo_s1:
	lda <VDCREG
	pha
	lda n0
	pha
	lda fc0
	pha
	lda cur_buf
	pha
	lda shown
	eor #1
	tax
	stx pdo_buf
	stx cur_buf
	lda buf_mw_ok,x
	bne .pdo_ob_ok
	jmp .pdo_exit
.pdo_ob_ok:

	; ---- 1) Mid rows 0..5 ----
	lda nm
	bne .pdo_m0
	jmp .pdo_far
.pdo_m0:ldx pdo_buf
	lda b_mval,x
	beq .pdo_ms
	lda b_mn0,x
	cmp next_n0
	bne .pdo_ms
	lda b_mvar,x
	cmp next_mvar
	bne .pdo_ms
	lda b_mph0,x
	cmp next_mb0
	bne .pdo_ms
	jmp .pdo_far
.pdo_ms:; Ensure SNAP0_MID for (next_n0, next_mvar, next_mb0) is completely built
	lda snap0_m_ok
	beq .pdo_mgf
	lda snap0_mb0
	cmp next_mb0
	bne .pdo_mgf
	lda snap0_mn0
	cmp next_n0
	bne .pdo_mgf
	lda snap0_mvar
	cmp next_mvar
	beq .pdo_mry
.pdo_mgf:
	jmp .pdo_far
.pdo_mry:
	ldx pdo_buf
	lda pdo_m_ok,x
	beq .pdo_mi
	lda pdo_mn0,x
	cmp next_n0
	bne .pdo_mi
	lda pdo_mvar,x
	cmp next_mvar
	bne .pdo_mi
	lda pdo_mb0,x
	cmp next_mb0
	bne .pdo_mi
	ldy pdo_mrow,x
	bra .pdo_mg
.pdo_mi:stz b_mval,x
	lda #1
	sta pdo_m_ok,x
	lda next_n0
	sta pdo_mn0,x
	lda next_mvar
	sta pdo_mvar,x
	lda next_mb0
	sta pdo_mb0,x
	stz pdo_mrow,x
	cly
.pdo_mg:sty t4
	lda buf_mw0l,x
	clc
	adc r64_lo,y
	sta v0
	lda buf_mw0h,x
	adc r64_hi,y
	sta v1
	stz t7
	ldx next_mvar
	lda next_mb0
	bne .pdo_mw0
	lda #<TB_MW
	ldy #>TB_MW
	bra .pdo_mwa
.pdo_mw0:
	lda #<B6F_MW0
	ldy #>B6F_MW0
.pdo_mwa:
	clc
	adc voff2_lo,x
	sta mw2_0
	tya
	adc voff2_hi,x
	sta mw2_1
.pdo_ml:lda t4
	cmp #6
	bcs .pdo_mdn
	jsr pdo_chk
	bcc .pdo_mdo
	ldx pdo_buf
	lda t4
	sta pdo_mrow,x
	jmp .pdo_exit
.pdo_mdo:
	jsr set_vmawr
	ldx t4
	lda row_mode,x
	beq .pdo_mbg
	jsr tia66_snap
	bra .pdo_mnx
.pdo_mbg:
	lda mw2_0
	clc
	adc row66_lo,x
	sta t2
	lda mw2_1
	adc row66_hi,x
	sta t3
	lda next_mb0
	sta t7
	jsr tia66_t2t3
	stz t7
.pdo_mnx:
	inc t4
	bra .pdo_ml
.pdo_mdn:
	ldx pdo_buf
	stz pdo_m_ok,x
	lda #1
	sta b_mval,x
	lda next_n0
	sta b_mn0,x
	lda next_mvar
	sta b_mvar,x
	lda next_mb0
	sta b_mph0,x

	; ---- 2) Far rows 6..all_near_r0-1 ----
.pdo_far:
	lda all_near_r0
	cmp #7
	bcs .pdo_f0
	jmp .pdo_near
.pdo_f0:ldx pdo_buf
	lda b_fval,x
	beq .pdo_fs
	lda b_fn0,x
	cmp next_fn0
	bne .pdo_fs
	lda b_fc0,x
	cmp next_fc0
	bne .pdo_fs
	lda b_fph0,x
	cmp next_fb0
	bne .pdo_fs
	jmp .pdo_near
.pdo_fs:lda next_fn0
	sta t0
	lda next_fc0
	sta t1
	lda next_fb0
	sta t7
	jsr try_direct_far
	bcc .pdo_fry
	lda next_fb0
	bne .pdo_fs1
	lda snap0_f_ok
	beq .pdo_fgf
	lda snap0_fn0
	cmp next_fn0
	bne .pdo_fgf
	lda snap0_fc0
	cmp next_fc0
	beq .pdo_fry
.pdo_fgf:
	jmp .pdo_near
.pdo_fs1:
	lda snap1_f_ok
	beq .pdo_fgf
	lda snap1_fn0
	cmp next_fn0
	bne .pdo_fgf
	lda snap1_fc0
	cmp next_fc0
	bne .pdo_fgf
.pdo_fry:
	ldx pdo_buf
	lda pdo_f_ok,x
	beq .pdo_fi
	lda pdo_fn0,x
	cmp next_fn0
	bne .pdo_fi
	lda pdo_fc0,x
	cmp next_fc0
	bne .pdo_fi
	lda pdo_fb0,x
	cmp next_fb0
	bne .pdo_fi
	ldy pdo_frow,x
	bra .pdo_fg
.pdo_fi:stz b_fval,x
	lda #1
	sta pdo_f_ok,x
	lda next_fn0
	sta pdo_fn0,x
	lda next_fc0
	sta pdo_fc0,x
	lda next_fb0
	sta pdo_fb0,x
	lda #6
	sta pdo_frow,x
	tay
.pdo_fg:sty t4
	jsr pdo_calc_vma
	lda next_fb0
	sta t7
	lda next_fc0
	sta fc0
.pdo_fl:lda t4
	cmp all_near_r0
	bcs .pdo_fdn
	jsr pdo_chk
	bcc .pdo_fdo
	ldx pdo_buf
	lda t4
	sta pdo_frow,x
	jmp .pdo_exit
.pdo_fdo:
	jsr set_vmawr
	ldx t4
	lda row_mode,x
	beq .pdo_fbg
	jsr tia66_snap
	bra .pdo_fnx
.pdo_fbg:
	jsr load_far_t2t3
	jsr tia66_t2t3
.pdo_fnx:
	inc t4
	bra .pdo_fl
.pdo_fdn:
	stz far_direct_bk
	ldx pdo_buf
	stz pdo_f_ok,x
	lda #1
	sta b_fval,x
	lda next_fn0
	sta b_fn0,x
	lda next_fc0
	sta b_fc0,x
	lda next_fb0
	sta b_fph0,x

.pdo_near:
	lda all_near_r0
	cmp #16
	bcs .pdo_exit
	ldx pdo_buf
	lda b_nval,x
	beq .pdo_ngo
	lda b_nn0,x
	cmp next_n0
	beq .pdo_exit
.pdo_ngo:
	jsr pdo_chk
	bcs .pdo_exit
	cmp #112
	bcs .pdo_exit
	ldx pdo_buf
	stz b_nval,x
	ldy all_near_r0
	sty t4
	jsr pdo_calc_vma
	lda next_n0
	sta n0
.pdo_nl:jsr pdo_chk
	bcs .pdo_exit
	jsr set_vmawr
	jsr tia66_near
	inc t4
	lda t4
	cmp #16
	bne .pdo_nl
	ldx pdo_buf
	lda #1
	sta b_nval,x
	lda next_n0
	sta b_nn0,x

.pdo_exit:
	stz far_direct_bk
	pla
	sta cur_buf
	pla
	sta fc0
	pla
	sta n0
	pla
	tay
	php
	sei
	sty <VDCREG
	sty $0000
	plp
	rts
pdo_calc_vma:
	lda buf_mw0l,x
	clc
	adc r64_lo,y
	sta v0
	lda buf_mw0h,x
	adc r64_hi,y
	sta v1
	rts
pdo_buf:.db 0

; Sync SH_VISCUR from SH_VISPRE (or rebuild snap + scan) at end of ownrows
cold_sync_vis:
	lda nm
	beq .sv_far
	lda bset_m
	bne .sv_far
	lda vis_cm_ok
	beq .sv_cm
	lda vis_cm_n0
	cmp n0
	bne .sv_cm
	lda vis_cm_mv
	cmp mvar
	beq .sv_far
.sv_cm:	lda vis_pm_ok
	beq .sv_ms0
	lda vis_pm_n0
	cmp n0
	bne .sv_ms0
	lda vis_pm_mv
	cmp mvar
	bne .sv_ms0
	clx
	lda nm
	jsr cold_cp_vis
	bra .sv_mok
.sv_ms0:jsr sync_vis_miss_mid
.sv_mok:lda #1
	sta vis_cm_ok
	lda n0
	sta vis_cm_n0
	lda mvar
	sta vis_cm_mv

.sv_far:
	lda bset_f
	bne .sv_ret
	jsr chk_far_vis_ok
	bcs .sv_ret
.sv_fr0:
	lda vis_cf_ok
	beq .sv_cf
	lda vis_cf_n0
	cmp n0
	bne .sv_cf
	lda vis_cf_fc
	cmp fc0
	beq .sv_ret
.sv_cf:	lda vis_pf_ok
	beq .sv_fs
	lda vis_pf_n0
	cmp n0
	bne .sv_fs
	lda vis_pf_fc
	cmp fc0
	bne .sv_fs
	lda vis_pf_all1
	sta vis_cf_all1
	bne .sv_fok
	jsr cold_cp_vis_far
	bra .sv_fok
.sv_fs:	jsr sync_vis_miss_far
.sv_fok:lda #1
	sta vis_cf_ok
	lda n0
	sta vis_cf_n0
	lda fc0
	sta vis_cf_fc
.sv_ret:
	rts

; Copy SH_VISPRE -> SH_VISCUR for far slots [nm..ntot) or [X..A).
cold_cp_vis_far:
	ldx nm
	lda ntot
cold_cp_vis:
	sta .cpv_e+1
.cpv_l:	lda SH_VISPRE + $6000,x
	sta SH_VISCUR + $6000,x
	inx
.cpv_e:	cpx #0
	bne .cpv_l
	rts

cold_sync_ac_snap:
	lda is_43
	bne .csa_r
	lda ac_ok
	beq .csa_r
	lda snap0_f_ok
	beq .csa_r
	lda snap0_fn0
	sta t0
	lda snap0_fc0
	sta t1
	stz t7
	jmp cif_wr
.csa_r:	rts

; Prepare speculative Far pre-staging when fph == 0 (MPR3=TBANK, MPR4=COLDBANK, MPR6=SHBANK).
; Returns C=0 if bands remain to upload, C=1 if already complete.
cold_ps_f0_prep:
	jsr chk_far_vis_ok
	bcc .pf0_g0
.pf0_no0:
	stz ps_f0_pend
	sec
	rts
.pf0_g0:jsr ps_eff_dir
	tax
	lda is_43
	beq .pf0_44
	stz pf0_fc
	lda #6
	cpx #2
	bne .pf0_sn
	lda #2
	bra .pf0_sn
.pf0_44:lda fc0
	sta pf0_fc
	lda #7
	cpx #2
	bne .pf0_sn
	lda #1
.pf0_sn:sta pf0_ph
	lda n0
	cpx #2
	bne .pf0_w0
	tax
	beq .pf0_w0
	dec a
.pf0_w0:sta pf0_n0

.pf0_chk:
	lda pf0_ph
	cmp sent_fph
	bne .pf0_rst
	lda pf0_n0
	cmp chk_fn0
	bne .pf0_rst
	lda pf0_fc
	cmp chk_fc0
	bne .pf0_rst
	jmp .pf0_rem

.pf0_rst:
	lda vis_cf_ok
	beq .pf0_vp
	lda vis_cf_n0
	cmp pf0_n0
	bne .pf0_vp
	lda vis_cf_fc
	cmp pf0_fc
	bne .pf0_vp
	jmp .pf0_vok
.pf0_vp:lda vis_pf_ok
	beq .pf0_sc
	lda vis_pf_n0
	cmp pf0_n0
	bne .pf0_sc
	lda vis_pf_fc
	cmp pf0_fc
	bne .pf0_sc
	lda vis_pf_all1
	sta vis_cf_all1
	bne .pf0_vmk
	jsr cold_cp_vis_far
	bra .pf0_vmk
.pf0_sc:lda SPLITN
	bne .pf0_sc2
	bbs6 <SPLITS, .pf0_ab
	jsr calc_since_vb
	bcs .pf0_ab
	cmp #12
	bcc .pf0_sg
	bra .pf0_ab
.pf0_sc2:
	jsr pb_chk_frames_vb
	bcs .pf0_ab
	ldx ac_vf_ok
	bne .pf0_acv
	ldx nf
	cpx #56
	bcc .pf0_acv
	cmp #99
	bcc .pf0_sg
	bra .pf0_ab
.pf0_acv:
	cmp #109
	bcc .pf0_sg
.pf0_ab:sec
	rts
.pf0_sg:lda nf
	cmp #56
	bcs .pf0_fs
	jsr sync_vis_miss_far
	bra .pf0_vmk
.pf0_fs:lda pf0_n0
	sta sv_n0
	lda pf0_fc
	sta v0
	lda #1
	sta v1
	jsr scan_vis_far
.pf0_vmk:
	lda #1
	sta vis_cf_ok
	lda pf0_n0
	sta vis_cf_n0
	lda pf0_fc
	sta vis_cf_fc
.pf0_vok:
	lda pf0_ph
	sta sent_fph
	lda pf0_n0
	sta chk_fn0
	lda pf0_fc
	sta chk_fc0
	jsr reset_far_curs

.pf0_rem:
	jsr chk_far_rem
	bcc .pf0_yes
.pf0_no:stz ps_f0_pend
	sec
	rts
.pf0_yes:
	clc
	rts
pf0_ph:	.db 0
pf0_n0:	.db 0
pf0_fc:	.db 0

cold_predict:
	lda CAMX
	clc
	adc #16
	sta pb_v0
	lda CAMX+1
	adc #0
	sta pb_v1
	lda #1
	sta pb_k
.pb_klp:
	lda cam_dir
	cmp #1
	bne .pb_chkL
	lda pb_v0
	clc
	adc #2
	sta pb_v0
	bcc .pb_vn
	inc pb_v1
	bra .pb_vn
.pb_chkL:
	cmp #2
	bne .pb_vn
	lda pb_v0
	sec
	sbc #2
	sta pb_v0
	bcs .pb_vn
	dec pb_v1
.pb_vn:
	lda PHC
	and #3
	clc
	adc pb_k
	tax
	lsr a
	lsr a
	clc
	adc mvar
	and #3
	sta next_mvar
	txa
	inc a
	lsr a
	lsr a
	clc
	adc mvar
	and #3
	sta dn2_mvar

	lda pb_v1
	bpl .pb_vp
	stz t0
	stz t1
	bra .pb_vpos
.pb_vp:	sta t1
	lda pb_v0
	sta t0
.pb_vpos:
	lda t1
	asl a
	asl a
	asl a
	asl a
	asl a
	sta t2
	lda t0
	lsr a
	lsr a
	lsr a
	ora t2
	sta next_n0
	sta next_fn0
	stz next_mb0
	stz next_fb0
	lda t0
	and #7
	sta t5
	tax
	lda is_43
	bne .pb_f43
	cpx #0
	bne .pb_m0k
	inc next_mb0
.pb_m0k:jsr calc_far05_v
	sta next_fc0
	cpx #0
	bne .pb_ok0
.pb_fb1:inc next_fb0
	bra .pb_ok0
.pb_f43:stz next_fc0
	cpx #0
	bne .pb_ok0
	lda use_dp
	beq .pb_u0
	lda last_move_dir
	lsr a
	bcs .pb_fb1
	bra .pb_lm0
.pb_u0:	lda next_n0
	cmp n0
	bne .pb_ok0
	lda next_mvar
	cmp mvar
	beq .pb_ok0
.pb_lm0:inc next_mb0
.pb_ok0:
	lda pb_k
	cmp #1
	beq .pb_set_imm
	ldy use_dp
	beq .pb_chk_adv
.pb_set_imm:
	lda next_n0
	sta imm_n0
	lda next_mvar
	sta imm_mvar
	lda next_mb0
	sta imm_mb0
	lda next_fc0
	sta imm_fc0
	lda next_fb0
	sta imm_fb0
	lda use_dp
	beq .pb_chk_adv
.pb_44i:lda #8
	sec
	sbc t5
	and #7
	sta imm_mph
	ldy is_43
	beq .pb_44f
	tax
.pb_44f:stx imm_fph
	rts
.pb_chk_adv:
	lda shown_ok
	beq .pb_ret
	lda cam_dir
	beq .pb_still
	lda pb_k
	cmp #5
	bcs .pb_ret
.pb_ckn:lda next_n0
	cmp n0
	bne .pb_ret
	inc pb_k
	jmp .pb_klp
.pb_still:
	lda pb_k
	cmp #1
	bne .pb_ret
	lda n0
	beq .pbs_r
	lda CAMX+1
	bmi .pbs_r
	ora CAMX
	beq .pbs_r
	lda dn
	beq .pbs_l
	lda last_move_dir
	cmp #2
	beq .pbs_l
.pbs_r:	lda n0
	inc a
	cmp #240
	bcs .pb_ret
	clx
	bra .pbs_go
.pbs_l:	lda n0
	dec a
	ldx #6
.pbs_go:sta pb_st_n0
	stx pb_st_dn
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	sta pb_v1
	lda pb_st_n0
	asl a
	asl a
	asl a
	ora pb_st_dn
	sta pb_v0
	lda #2
	sta pb_k
	jmp .pb_vn
.pb_ret:rts
dn2_mvar:.db 0

cold_s1_bp:
	lda pb_rlim
	sec
	sbc #3
	sta pb_fclim
	lda #1
	sta pb_defer_ac
	lda mid_bat_pend
	beq .sbp_pm1
	lda bset_m
	bra .sbp_gm1
.sbp_pm1:
	lda nm
	beq .sbp_f
	lda bset_m
	beq .sbp_f
	cla
.sbp_gm1:
	sta mid_b6f
	lda n0
	sta t0
	lda mvar
	sta t1
	lda #1
	sta t7
	jsr cold_inc_mid
.sbp_f:	lda far_bat_pend
	beq .sbp_d
	lda n0
	sta t0
	lda fc0
	sta t1
	lda bset_f
	sta t7
	jsr try_direct_far
	bcc .sbp_d
	jsr cold_inc_far
.sbp_d:	stz pb_defer_ac
	lda #110
	sta pb_fclim
	rts

bit8_tbl: .db $01, $02, $04, $08, $10, $20, $40, $80
mul32_tbl:.db $00, $20, $40, $60, $80, $A0, $C0, $E0, $00

ac_rd_660:
	sta .ar_tai+3
	lda #$DA
	ldy t7
	bne .ar_c
	stz sp1_f_ok
	bra .ar_hi
.ar_c:	lda #$CC
.ar_hi:	sta .ar_tai+4
	lda #32
	sta .ar_tai+5
	ldy #21
.ar_lp:	cpy #1
	bne .ar_tai
	lda #20
	sta .ar_tai+5
.ar_tai:tai $1A00, $DACC, 32
	dey
	beq .ar_dn
	lda .ar_tai+3
	clc
	adc #32
	sta .ar_tai+3
	bcc .ar_lp
	inc .ar_tai+4
	bra .ar_lp
.ar_dn:	rts

ac_rd_dacc:
	lda #$CC
	jmp ac_rd_660

ac_rd_daca:
	lda #$CA
	jmp ac_rd_660

ac_wr_cccc:
	lda #$CC
	bra ac_wr_go
ac_wr_dacc:
	lda #$DA
ac_wr_go:
	sta .aw_tia+2
	lda #$CC
	sta .aw_tia+1
	lda #32
	sta .aw_tia+5
	ldy #21
.aw_lp:	cpy #1
	bne .aw_tia
	lda #20
	sta .aw_tia+5
.aw_tia:tia $DACC, $1A00, 32
	dey
	beq .aw_dn
	lda .aw_tia+1
	clc
	adc #32
	sta .aw_tia+1
	bcc .aw_lp
	inc .aw_tia+2
	bra .aw_lp
.aw_dn:	rts

; Compose row t4 into SH_SNAP based on row_mode[t4] (must be != 0), t3:t2 = BG row ptr
compose_snap_t4:
	ldx t4
	lda row_mode,x
	cmp #1
	beq .cs_1
	jmp build_snap_near_then_bg
.cs_1:	jmp build_snap_bg_then_near

try_direct_far:
	stz far_direct_bk
	sec
	rts

far128_lo:	.db <(0), <(128), <(256), <(384), <(512), <(640), <(768), <(896), <(1024), <(1152)
far128_hi:	.db >(0), >(128), >(256), >(384), >(512), >(640), >(768), >(896), >(1024), >(1152)

cold_restore_vram:
	jsr clean_bat
	php
	sei
	st0 #0
	st1 #$00
	st2 #$74
	vsel 2
	plp
	lda #<(SH_VSAVE + $6000)
	sta .rv_tia+1
	lda #>(SH_VSAVE + $6000)
	sta .rv_tia+2
	ldy #50
.rv_lp:
.rv_tia:tia SH_VSAVE + $6000, $0002, 32
	lda .rv_tia+1
	clc
	adc #32
	sta .rv_tia+1
	bcc .rv_nx
	inc .rv_tia+2
.rv_nx:	dey
	bne .rv_lp
	ldx #142
.zt:	ldy #16
.zw:	st1 #0
	st2 #0
	dey
	bne .zw
	dex
	bne .zt
	rts
clean_bat:
	stz t0
	stz t1
	php
	sei
	lda #1
	jsr .cb_set
	st1 #0
	st2 #0
	plp
.cb_lp:	lda $0002
	tax
	lda $0003
	and #7
	cmp #$07
	beq .cb_ckx
	ldy use_dp
	beq .cb_nx
	cmp #$06
	bne .cb_nx
.cb_ckx:cpx #<POOLT
	bcc .cb_nx
	lda t0
	and #63
	cmp #40
	bcs .cb_nx
	php
	sei
	cla
	jsr .cb_set
	st1 #0
	st2 #0
	inc t0
	bne .cb_m
	inc t1
.cb_m:	lda #1
	jsr .cb_set
	plp
	bra .cb_hi
.cb_nx:	inc t0
	bne .cb_lp
	inc t1
.cb_hi:	lda t1
	cmp #$10
	bne .cb_lp
	rts
.cb_set:sta $0000
	lda t0
	sta $0002
	lda t1
	sta $0003
	vsel 2
	rts

	.if (* > $A000)
	.fail "Bank 1 ($79) overflow"
	.endif

	.bank 2
	.org $C000

	jmp c7c_save_v64
	jmp c7c_rest_v64
	jmp c7c_upload_pool
	jmp c7c_p0_ph0
	jmp c7c_idle_44
	jmp c7c_late_44
	jmp c7c_init_p1_bats
	jmp c7c_pick_buf_44
	jmp c7c_bake_ef
	jmp c7c_ensure_c79
c7c_sig:.db "ILB32C2B"

c7c_p0_ph0:
	cla
	cly
	ldx #$0D
c7c_p0_set:
	sta $1A02
	sty $1A03
	stx $1A04
	bra c7c_p0_tail

c7c_m43_p0:
	stx $1A02
	stz t2
	asl a
	rol t2
	asl a
	rol t2
	sty t3
	ora t3
	sta $1A03
	lda t2
	clc
	adc #$04
	sta $1A04
c7c_p0_tail:
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	rts

; Position-independent Port 0 setup for EF tables: (X:Y:00) + t6*660. Outputs (t4:t3:t2) = t6*660.
c7c_mul660_p0:
	stz t3
	lda t6
	asl a
	asl a
	sta t2
	rol t3
	clc
	lda t2
	adc t6
	sta t2
	lda t3
	adc #0
	sta t3
	asl t2
	rol t3
	asl t2
	rol t3
	lda t6
	lsr a
	pha
	cla
	ror a
	adc t2
	sta t2
	sta $1A02
	pla
	adc t3
	sta t3
	lda #0
	rol a
	sta t4
	lda t6
	asl a
	adc t3
	sta t3
	bcc .m6_nc
	inc t4
.m6_nc:	tya
	clc
	adc t3
	sta $1A03
	txa
	adc t4
	sta $1A04
	bra c7c_p0_tail

c7c_adv_v64:
	lda c7c_ml
	clc
	adc #16
	sta c7c_ml
	bcc .av_nc
	inc c7c_mh
.av_nc:	rts

c7c_save_v64:
	lda use_dp
	beq c7c_sv_x
	lda sav64
	bne c7c_sv_x
	lda ac_ok
	beq c7c_sv_x
	jsr c7c_v64_init
.sv_lp:	php
	sei
	st0 #1
	lda c7c_ml
	sta $0002
	lda c7c_mh
	sta $0003
	st0 #2
	tai $0002, C7C_SNAP_P1, 32
	lda <VDCREG
	sta $0000
	plp
	tia C7C_SNAP_P1, $1A00, 32
	jsr c7c_adv_v64
	dex
	bne .sv_lp
	lda #1
	sta sav64
c7c_v64_done:
	lda #$FF
	sta p_mph+1
	sta p_fph+1
c7c_sv_x:rts

c7c_rest_v64:
	lda sav64
	beq .rs_x
	tma #4
	pha
	jsr c7c_v64_init
	lda #$40
	tam #4
.rs_lp:	php
	sei
	st0 #0
	lda c7c_ml
	sta $0002
	lda c7c_mh
	sta $0003
	st0 #2
	tia $8000, $0002, 32
	lda <VDCREG
	sta $0000
	plp
	jsr c7c_adv_v64
	dex
	bne .rs_lp
	pla
	tam #4
	stz sav64
	bra c7c_v64_done
.rs_x:	rts

c7c_upload_pool:
	tma #3
	pha
	tma #4
	pha
	lda <VDCREG
	pha
	lda #SHBANK
	tam #3
	jsr c7c_set_vis_cur
	lda #$74
	ldx cur_buf
	beq .pb_ok
	lda #$64
.pb_ok:	sta c7c_pbase

	; 1. Mid slots [0..nm) (<= 47 tiles, always contiguous; skip when bset_m!=0 -> B6F_MW0!)
	lda nm
	beq .m_sk
	lda bset_m
	bne .m_sk
	ldx cur_buf
	jsr m_cur_hit
	beq .m_sk
	stz v0
	lda nm
	sta v1
	lda mph
	sta t0
	jsr c7c_up_mvis
	ldx cur_buf
	jsr m_cur_set
	lda t4
	sta um_cnt
	bra .do_far
.m_sk:	stz um_cnt

	; 2. Far slots in top-to-bottom CRT order: [far_r9..ntot) -> [far_r12..far_r9) -> [nm..far_r12)
.do_far:
	lda nf
	beq .f_sk
	lda bset_f
	bne .f_sk
	lda all_near_r0
	cmp #7
	bcc .f_sk
	ldx cur_buf
	lda p_fph,x
	cmp fph
	bne .f_rst
	lda p_fn0,x
	cmp n0
	bne .f_rst
	lda p_fc0,x
	cmp fc0
	beq .f_chk
.f_rst:	lda fph
	sta p_fph,x
	lda n0
	sta p_fn0,x
	lda fc0
	sta p_fc0,x
	stz p_fdone,x
.f_chk:	lda p_fdone,x
	cmp #3
	bcc .f_go
.f_sk:	stz uf_cnt
	bra .up_dn
.f_go:	lda fph
	sta t0
	lda vis_cf_all1
	sta c7c_contig
	stz c7c_uf
	ldx cur_buf
	lda p_fdone,x
	cmp #1
	bcs .fb1
	lda far_r9
	ldx ntot
	jsr c7c_far_band
	ldx cur_buf
	lda #1
	sta p_fdone,x
.fb1:	ldx cur_buf
	lda p_fdone,x
	cmp #2
	bcs .fb2
	lda far_r12
	ldx far_r9
	jsr c7c_far_band
	ldx cur_buf
	lda #2
	sta p_fdone,x
.fb2:	ldx cur_buf
	lda p_fdone,x
	cmp #3
	bcs .fb3
	lda nm
	ldx far_r12
	jsr c7c_far_band
	ldx cur_buf
	lda #3
	sta p_fdone,x
.fb3:	lda c7c_uf
	sta uf_cnt

.up_dn:	pla
	php
	sei
	sta <VDCREG
	sta $0000
	plp
	pla
	tam #4
	pla
	tam #3
	rts

c7c_set_vis_cur:
	lda #<SH_VISCUR
	ldy #>SH_VISCUR
	bra c7c_set_vis
c7c_set_vis_pre:
	lda #<SH_VISPRE
	ldy #>SH_VISPRE
c7c_set_vis:
	sta c7c_vl1+1
	sta c7c_vl2+1
	sta c7c_vl3+1
	sty c7c_vl1+2
	sty c7c_vl2+2
	sty c7c_vl3+2
	rts

c7c_far_band:
	sta v0
	stx v1
	cmp v1
	bcs .fb_x
	jsr c7c_up_range
	lda c7c_uf
	clc
	adc t4
	sta c7c_uf
.fb_x:	rts

c7c_up_range:
	stz t4
	stz c7c_curbk
	ldx t0
	beq c7c_ur_fn
	lda ph_glo,x
	sta t1
	lda ph_ghi,x
	sta t2
c7c_ur_fn:
	ldx v0
	cpx v1
	bcs c7c_ur_dn
	lda c7c_contig
	beq c7c_ur_lp
	ldx v1
	bra c7c_ur_er
c7c_ur_lp:
c7c_vl1:lda SH_VISCUR,x
	bne c7c_ur_s0
	inx
	cpx v1
	bcc c7c_ur_lp
	stx v0
c7c_ur_dn:
	rts
c7c_ur_s0:stx v0
c7c_ur_s1:inx
	cpx v1
	bcs c7c_ur_er
c7c_vl2:lda SH_VISCUR,x
	bne c7c_ur_s1
	inx
	cpx v1
	bcs c7c_ur_r1
c7c_vl3:lda SH_VISCUR,x
	bne c7c_ur_s1
c7c_ur_r1:dex
c7c_ur_er:
	stx c7c_rend

c7c_ur_has:
	; Set VDC MAWR = (c7c_pbase + (v0>>4)) : SH_VRLO[v0]
	ldx v0
	ldy SH_VRLO,x
	txa
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc c7c_pbase
	php
	sei
	st0 #0
	sty $0002
	sta $0003
	vsel 2
	plp

	lda c7c_rend
	sec
	sbc v0
	sta t5

	lda t0
	bne .from_cd

	lda v0
	lsr a
	lsr a
	lsr a
	tay
	lda v0
	asl a
	asl a
	asl a
	asl a
	asl a
	ldx #$0D
	jsr c7c_p0_set
	lda #$40
	cmp c7c_curbk
	beq .c0_go
	sta c7c_curbk
	tam #4
.c0_go:	ldx t5
.c0_8:	cpx #4
	bcc .c0_1
	tia $8000, $0002, 32
	tia $8000, $0002, 32
	tia $8000, $0002, 32
	tia $8000, $0002, 32
	txa
	sec
	sbc #4
	bne .c0_nx
	jmp c7c_ur_adv
.c0_nx:	tax
	bra .c0_8
.c0_1:	cpx #0
	beq .c0_dn
.c0_1l:	tia $8000, $0002, 32
	dex
	bne .c0_1l
.c0_dn:	jmp c7c_ur_adv

.from_cd:
	lda v0
	clc
	adc t1
	sta t3                  ; idx_lo
	lda t2
	adc #0
	tay
	lda tbank_list,y
	cmp c7c_curbk
	beq .bk_ok
	sta c7c_curbk
	tam #4
.bk_ok:	lda t3
	beq .cd_c
	lda #0
	sec
	sbc t3
	cmp t5
	bcs .cd_c
	sta t5
.cd_c:	lda t3
	lsr a
	lsr a
	lsr a
	ora #$80
	sta c7c_pg
	lda t3
	and #7
	sta c7c_k
	lda #8
	sec
	sbc c7c_k               ; rem_pg = 8 - k (1..8)
	sta c7c_tmp0
	lda t5
	cmp c7c_tmp0
	bcs .cd_go_pg
	jmp c7c_ur_tailk        ; t5 < rem_pg: < 1 partial page -> tail loop
.cd_go_pg:
	sec
	sbc c7c_tmp0
	sta c7c_rem
	lda c7c_k
	asl a
	tax
	jsr c7c_set_cbpg
	jmp [c7c_cb_jtbl,x]
c7c_ur_pglp:
	jsr c7c_set_cbpg
c7c_cb0:tia $8000, $0002, 32
c7c_cb1:tia $8020, $0002, 32
c7c_cb2:tia $8040, $0002, 32
c7c_cb3:tia $8060, $0002, 32
c7c_cb4:tia $8080, $0002, 32
c7c_cb5:tia $80A0, $0002, 32
c7c_cb6:tia $80C0, $0002, 32
c7c_cb7:tia $80E0, $0002, 32
	lda c7c_rem
	beq c7c_ur_adv
	inc c7c_pg
	cmp #8
	bcc c7c_ur_tail0
	sec
	sbc #8
	sta c7c_rem
	jmp c7c_ur_pglp
c7c_set_cbpg:
	ldy c7c_pg
	sty c7c_cb0+2
	sty c7c_cb1+2
	sty c7c_cb2+2
	sty c7c_cb3+2
	sty c7c_cb4+2
	sty c7c_cb5+2
	sty c7c_cb6+2
	sty c7c_cb7+2
	rts
c7c_ur_tail0:
	tax
	stz c7c_ct1+1
	bra c7c_ur_tgo
c7c_ur_tailk:
	tax
	lda c7c_k
	asl a
	asl a
	asl a
	asl a
	asl a
	sta c7c_ct1+1
c7c_ur_tgo:
	lda c7c_pg
	sta c7c_ct1+2
c7c_ur_1:
c7c_ct1:tia $8000, $0002, 32
	dex
	beq c7c_ur_adv
	lda c7c_ct1+1
	clc
	adc #32
	sta c7c_ct1+1
	bra c7c_ur_1

c7c_ur_adv:
	lda v0
	clc
	adc t5
	sta v0
	tax
	lda t4
	clc
	adc t5
	sta t4
	cpx v1
	bcs .ur_end
	cpx c7c_rend
	bcc .j_has
	jmp c7c_ur_fn
.j_has:	jmp c7c_ur_has
.ur_end:rts

c7c_idle_44:
	lda upl
	beq .i44_chk
	stz upl
	jsr c7c_upload_pool
.i44_chk:
	lda WINDOW
	bne .i44_r0
	lda FRAMES
	cmp lastrf
	beq c7c_prep_44
.i44_r0:rts                     ; spilled into F1: return immediately (NEVER write STUB_T0OK-7!)
c7c_prep_44:
	jsr prebuild_predict
	jsr wait_s1_or_s2
	lda SPLITN
	cmp #1
	bne .p44_wh
	lda WINDOW
	bne c7c_i44_ret
	lda FRAMES
	cmp lastrf
	bne c7c_i44_ret
	stz pb_do_pdo
	lda #86
	ldx #84
	jsr c7c_run_pb_44
	lda #1
	sta pb_do_pdo
	jsr c7c_spec_s1
.p44_wh:
	lda #1
	sta pb_do_pdo
	stz vbt_lim
	jsr wait_hud_or_vb
	bcs .p44_ab
	lda FRAMES
	cmp lastrf
	bne .p44_ab
	lda is_43
	bne .p44_pb1
	jsr c7c_spec_pool
.p44_pb1:
	lda #113
	ldx #110
	jsr c7c_run_pb_44
	lda is_43
	beq .p44_ab
	jsr c7c_spec_pool
.p44_ab:
c7c_i44_ret:
	lda #1
	sta pb_do_pdo
	rts

c7c_run_pb_44:
	sta pb_vlim
	inc a
	sta pb_pdo_lim
	stx pb_fclim
	lda FRAMES
	cmp lastrf
	bne .rpb_r
	jsr prebuild_snap
.rpb_r:	lda #113
	sta pb_vlim
	inc a
	sta pb_pdo_lim
	lda #110
	sta pb_fclim
	rts

c7c_spec_chk:
	ldy is_43
	beq .sc_k
	lda #108
.sc_k:	sta c7c_slim
	lda WINDOW
	bne .sc_no
	lda SPLITN
	cmp #2
	bne .sc_no
	lda FRAMES
	cmp lastrf
	bne .sc_no
	jsr calc_since_vb
	bcs .sc_no
	cmp c7c_slim
	bcs .sc_no
	clc
	rts
.sc_no:	sec
	rts

c7c_spec_pool:
	lda shown_ok
	bne .sp_s0
	rts
.sp_s0:	tma #3
	pha
	tma #4
	pha
	lda <VDCREG
	pha
	lda #SHBANK
	tam #3
	lda shown
	eor #1
	sta c7c_sbuf
	tax
	lda #$74
	cpx #0
	beq .sp_pb
	lda #$64
.sp_pb:	sta c7c_pbase

	; 1) Speculative Mid (imm_mph; skip when imm_mb0!=0 -> B6F_MW0!)
	lda nm
	beq .sp_far
	lda imm_mb0
	bne .sp_far
	ldx c7c_sbuf
	jsr c7c_mi_hit
	beq .sp_far
	lda #98
	jsr c7c_spec_chk
	bcs .sp_far
	stz v0
	lda nm
	sta v1
	lda imm_mph
	sta t0
	jsr c7c_sp_mvis
	ldx c7c_sbuf
	jsr c7c_mi_set
	bra .sp_far
.sp_dnj:jmp c7c_sp_dn

	; 2) Speculative Far (imm_fph, imm_n0, imm_fc0; skip when imm_fb0!=0 -> B6F_FW0!)
.sp_far:lda nf
	beq .sp_dnj
	lda imm_fb0
	bne .sp_dnj
	lda all_near_r0
	cmp #7
	bcc .sp_dnj
	lda vis_cf_ok
	beq .sp_vp
	lda vis_cf_n0
	cmp imm_n0
	bne .sp_vp
	lda vis_cf_fc
	cmp imm_fc0
	bne .sp_vp
	jsr c7c_set_vis_cur
	lda vis_cf_all1
	sta c7c_contig
	bra .sp_fck
.sp_vp:	lda vis_pf_ok
	beq .sp_va1
	lda vis_pf_n0
	cmp imm_n0
	bne .sp_va1
	lda vis_pf_fc
	cmp imm_fc0
	bne .sp_va1
	lda vis_pf_all1
	bne .sp_va1
	jsr c7c_set_vis_pre
	stz c7c_contig
	bra .sp_fck
.sp_va1:lda #1
	sta c7c_contig
.sp_fck:ldx c7c_sbuf
	lda p_fph,x
	cmp imm_fph
	bne .sp_frst
	lda p_fn0,x
	cmp imm_n0
	bne .sp_frst
	lda p_fc0,x
	cmp imm_fc0
	beq .sp_fb0
.sp_frst:
	lda #100
	jsr c7c_spec_chk
	bcs .sp_dnj
	ldx c7c_sbuf
	lda imm_fph
	sta p_fph,x
	lda imm_n0
	sta p_fn0,x
	lda imm_fc0
	sta p_fc0,x
	stz p_fdone,x
.sp_fb0:lda imm_fph
	sta t0
	stz c7c_uf
	ldx c7c_sbuf
	lda p_fdone,x
	cmp #1
	bcs .sp_fb1
	lda #100
	jsr c7c_spec_chk
	bcs c7c_sp_dn
	lda far_r9
	ldx ntot
	jsr c7c_far_band
	ldx c7c_sbuf
	lda #1
	sta p_fdone,x
.sp_fb1:ldx c7c_sbuf
	lda p_fdone,x
	cmp #2
	bcs .sp_fb2
	lda #106
	jsr c7c_spec_chk
	bcs c7c_sp_dn
	lda far_r12
	ldx far_r9
	jsr c7c_far_band
	ldx c7c_sbuf
	lda #2
	sta p_fdone,x
.sp_fb2:ldx c7c_sbuf
	lda p_fdone,x
	cmp #3
	bcs c7c_sp_dn
	lda #97
	jsr c7c_spec_chk
	bcs c7c_sp_dn
	lda nm
	ldx far_r12
	jsr c7c_far_band
	ldx c7c_sbuf
	lda #3
	sta p_fdone,x
c7c_sp_dn:
	jsr c7c_set_vis_cur
	pla
	php
	sei
	sta <VDCREG
	sta $0000
	plp
	pla
	tam #4
	pla
	tam #3
	rts

c7c_late_44:
	bbr1 <SATF, .lu_latched
	; SATF == 1: natural 2F pass (VBlank F0 fired before satbody; satwait blocks until VBlank F1 anyway)
	lda FRAMES
	sta lastrf
	lda upl
	beq .lu_p1
	stz upl
	jsr c7c_upload_pool
	bbr1 <SATF, .lu_x       ; VBlank F1 latched SATF during upload -> exit immediately!
.lu_p1:	lda FRAMES
	cmp lastrf
	bne .lu_x               ; VBlank crossed -> exit immediately!
	jsr c7c_prep_44
	jmp sync_vb_exact
.lu_latched:
	; SATF == 0: VBlank F0 already latched cur_buf; upload top-to-bottom and return immediately!
	lda upl
	beq .lu_x
	stz upl
	jmp c7c_upload_pool
.lu_x:	rts

remap_p1_a .macro
	bit #$04
	beq .k\@
	dec a
.k\@:
	.endm

c7c_sync_sp1_mid:
	lda use_dp
	beq .sm_r
	lda p0_mb0
	bne .sm_r
	cly
.sm_p0:	lda $D940,y
	sta $9840,y
	lda $D941,y
	remap_p1_a
	sta $9841,y
	iny
	iny
	bne .sm_p0
.sm_p1:	lda $DA40,y
	sta $9940,y
	lda $DA41,y
	remap_p1_a
	sta $9941,y
	iny
	iny
	cpy #140
	bne .sm_p1
	lda #1
	sta sp1_m_ok
.sm_r:	rts

c7c_bake_p1_far:
	jsr c7c_prep_ef_p0
	tma #3
	pha
	lda #SHBANK
	tam #3
	lda #$CC
	sta c7c_ip_r0+1
	sta c7c_ip_r1+1
	sta c7c_ip_w0+1
	sta c7c_ip_w1+1
	lda #$7A
	sta c7c_ip_r0+2
	sta c7c_ip_r1+2
	lda #$D9
	sta c7c_ip_w0+2
	sta c7c_ip_w1+2
	lda #2
	sta c7c_pgcnt
	stz c7c_lim
	jsr c7c_ip_pages
	lda #148
	sta c7c_lim
	jsr c7c_ip_1pg
	pla
	tam #3
	lda #20
	sta t5
	lda #$D9
	ldx #$CC
	ldy #21
c7c_tia_p0:
	sta .bf_tia+2
	stx .bf_tia+1
	lda #32
	sta .bf_tia+5
.bf_lp:	cpy #1
	bne .bf_tia
	lda t5
	sta .bf_tia+5
.bf_tia:tia $D9CC, $1A00, 32
	dey
	beq .bf_dn
	lda .bf_tia+1
	clc
	adc #32
	sta .bf_tia+1
	bcc .bf_lp
	inc .bf_tia+2
	bra .bf_lp
.bf_dn:	rts

c7c_spec_s1:
	lda shown_ok
	bne .s1_g0
	rts
.s1_g0:	lda WINDOW
	bne .s1_rtj
	lda SPLITN
	cmp #1
	bne .s1_rtj
	lda FRAMES
	cmp lastrf
	bne .s1_rtj
	jsr calc_since_vb
	bcs .s1_rtj
	cmp #43
	bcc .s1_rtj
	cmp #62
	bcc .s1_go
.s1_rtj:rts
.s1_go:	tma #3
	pha
	tma #4
	pha
	lda <VDCREG
	pha
	lda #SHBANK
	tam #3
	lda shown
	eor #1
	sta c7c_sbuf
	tax
	lda #$74
	cpx #0
	beq .s1_pb
	lda #$64
.s1_pb:	sta c7c_pbase
	lda nm
	beq .s1_f0
	lda imm_mb0
	bne .s1_f0
	ldx c7c_sbuf
	jsr c7c_mi_hit
	beq .s1_f0
	stz v0
	lda nm
	sta v1
	lda imm_mph
	sta t0
	jsr c7c_sp_mvis
	ldx c7c_sbuf
	jsr c7c_mi_set
.s1_f0:	lda nf
	beq .s1_dn
	lda imm_fb0
	bne .s1_dn
	lda all_near_r0
	cmp #7
	bcc .s1_dn
	lda SPLITN
	cmp #1
	bne .s1_dn
	lda FRAMES
	cmp lastrf
	bne .s1_dn
	jsr calc_since_vb
	bcs .s1_dn
	cmp #57
	bcc .s1_dn
	cmp #60
	bcs .s1_dn
	jsr c7c_set_vis_cur
	lda #1
	sta c7c_contig
	ldx c7c_sbuf
	lda p_fph,x
	cmp imm_fph
	bne .s1_fr
	lda p_fn0,x
	cmp imm_n0
	bne .s1_fr
	lda p_fc0,x
	cmp imm_fc0
	beq .s1_fc
.s1_fr:	lda imm_fph
	sta p_fph,x
	lda imm_n0
	sta p_fn0,x
	lda imm_fc0
	sta p_fc0,x
	stz p_fdone,x
.s1_fc:	lda p_fdone,x
	bne .s1_dn
	lda imm_fph
	sta t0
	stz c7c_uf
	lda far_r9
	ldx ntot
	jsr c7c_far_band
	ldx c7c_sbuf
	lda #1
	sta p_fdone,x
.s1_dn:	pla
	php
	sei
	sta <VDCREG
	sta $0000
	plp
	pla
	tam #4
	pla
	tam #3
	rts

c7c_init_p1_bats:
	tma #3
	pha
	lda #TBANK
	tam #3
	stz c7c_ip_r0+1
	stz c7c_ip_r1+1
	stz c7c_ip_w0+1
	stz c7c_ip_w1+1
	lda #$71
	sta c7c_ip_r0+2
	sta c7c_ip_r1+2
	lda #>C7C_MW_P1
	sta c7c_ip_w0+2
	sta c7c_ip_w1+2
	lda #6
	sta c7c_pgcnt
	stz c7c_lim
	jsr c7c_ip_pages
	lda #48
	sta c7c_lim
	jsr c7c_ip_1pg

	lda #SHBANK
	tam #3
	lda #$40
	sta c7c_ip_r0+1
	sta c7c_ip_r1+1
	sta c7c_ip_w0+1
	sta c7c_ip_w1+1
	lda #$74
	sta c7c_ip_r0+2
	sta c7c_ip_r1+2
	lda #>C7C_FW_P1
	sta c7c_ip_w0+2
	sta c7c_ip_w1+2
	lda #5
	sta c7c_pgcnt
	stz c7c_lim
	jsr c7c_ip_pages
	pla
	tam #3
	rts
c7c_ip_pages:
	jsr c7c_ip_1pg
	inc c7c_ip_r0+2
	inc c7c_ip_r1+2
	inc c7c_ip_w0+2
	inc c7c_ip_w1+2
	dec c7c_pgcnt
	bne c7c_ip_pages
	rts
c7c_ip_1pg:
	cly
c7c_ip_lp:
c7c_ip_r0:lda $7100,y
c7c_ip_w0:sta C7C_MW_P1,y
	iny
c7c_ip_r1:lda $7100,y
	remap_p1_a
c7c_ip_w1:sta C7C_MW_P1,y
	iny
	cpy c7c_lim
	bne c7c_ip_lp
	rts

c7c_tia66_p1:
	lda t3
	cmp #$71
	bcc .go_sl
	cmp #$78
	bcs .chk_fw
	clc
	adc #$1C
	bra .fast_tia
.go_sl:	jmp .slow - $4000
.chk_fw:ldx far_direct_bk
	bne .go_sl
	cmp #$D4
	bcc .go_sl
	beq .chk_fw_lo
	cmp #$D9
	bcc .do_fw
	beq .chk_m_lo
	cmp #$DA
	beq .chk_da
	cmp #$DE
	bcs .go_sl
.chk_f:	ldx sp1_f_ok
	beq .go_sl
	bra .do_fw
.chk_da:ldx t2
	cpx #$CC
	bcs .chk_f
.chk_m:	ldx sp1_m_ok
	beq .go_sl
	bra .do_fw
.chk_m_lo:
	ldx t2
	cpx #$40
	bcc .do_fw
	bra .chk_m
.chk_fw_lo:
	ldx t2
	cpx #$40
	bcc .go_sl
.do_fw:	sec
	sbc #$41
.fast_tia:
	tax
	lda t2
	sta .ft1 - $4000 + 1
	clc
	adc #32
	sta .ft2 - $4000 + 1
	txa
	sta .ft1 - $4000 + 2
	adc #0
	sta .ft2 - $4000 + 2
	lda t2
	clc
	adc #64
	sta .ft3 - $4000 + 1
	txa
	adc #0
	sta .ft3 - $4000 + 2
.ft1:	tia $8D00, $0002, 32
.ft2:	tia $8D20, $0002, 32
.ft3:	tia $8D40, $0002, 2
	rts

.slow:	lda t2
	sta .cp1 - $4000 + 1
	clc
	adc #32
	sta .cp2 - $4000 + 1
	lda t3
	sta .cp1 - $4000 + 2
	adc #0
	sta .cp2 - $4000 + 2
	lda t2
	clc
	adc #64
	sta .cp3 - $4000 + 1
	lda t3
	adc #0
	sta .cp3 - $4000 + 2
.cp1:	tii $8000, TB_ROW66, 32
.cp2:	tii $8020, TB_ROW66 + 32, 32
.cp3:	tii $8040, TB_ROW66 + 64, 2
	ldx #1
.rm_lp:	lda TB_ROW66,x
	remap_p1_a
	sta TB_ROW66,x
	lda TB_ROW66 + 2,x
	remap_p1_a
	sta TB_ROW66 + 2,x
	lda TB_ROW66 + 4,x
	remap_p1_a
	sta TB_ROW66 + 4,x
	txa
	clc
	adc #6
	tax
	cpx #67
	bne .rm_lp
	tia TB_ROW66, $0002, 32
	tia TB_ROW66 + 32, $0002, 32
	tia TB_ROW66 + 64, $0002, 2
	rts

c7c_pick_buf_44:
	stz bset_m
	stz bset_f
	sec
	ldx is_43
	beq .pb4_cm
	lda last_move_dir
	lsr a
	bcs .pb4_m0
.pb4_cm:lda mph
	bne .pb4_m0
	inc bset_m
.pb4_m0:bcc .pb4_f0
	lda fph
	bne .pb4_f0
	inc bset_f
.pb4_f0:ldx shown
	lda nm
	beq .pb4_cf
	lda b_mval,x
	beq .pb4_f1
	lda b_mn0,x
	cmp n0
	bne .pb4_f1
	lda b_mvar,x
	cmp mvar
	bne .pb4_f1
	lda b_mph0,x
	cmp bset_m
	bne .pb4_f1
	lda bset_m
	bne .pb4_cf
	jsr m_cur_hit
	beq .pb4_cf
.pb4_f1:jmp .pb4_fl
.pb4_cf:lda all_near_r0
	cmp #7
	bcc .pb4_cn
	lda b_fval,x
	beq .pb4_fl
	lda b_fn0,x
	cmp n0
	bne .pb4_fl
	lda b_fc0,x
	cmp fc0
	bne .pb4_fl
	lda b_fph0,x
	cmp bset_f
	bne .pb4_fl
	lda nf
	beq .pb4_cn
	lda bset_f
	bne .pb4_cn
	lda p_fph,x
	cmp fph
	bne .pb4_fl
	lda p_fn0,x
	cmp n0
	bne .pb4_fl
	lda p_fc0,x
	cmp fc0
	bne .pb4_fl
	lda p_fdone,x
	cmp #3
	bne .pb4_fl
.pb4_cn:lda all_near_r0
	cmp #16
	bcs .pb4_kp
	lda b_nval,x
	beq .pb4_fl
	lda b_nn0,x
	cmp n0
	beq .pb4_kp
.pb4_fl:inc did_flip
	txa
	eor #1
	sta shown
	tax
.pb4_kp:stx cur_buf
	lda buf_mw0l,x
	sta mw0l
	lda buf_mw0h,x
	sta mw0h
	rts

c7c_try_ef:
	lda c7c_ef_ok - $4000
	beq .te_ms
	lda t0
	ldx is_43
	beq .te_240
	cmp #41
	bcs .te_ms
.te_240:cmp #240
	bcs .te_ms
	lsr a
	sta t6
	bcc .te_even
	jsr te_chk_o
	bne .te_ms
	ldy t7
	bne .te_of0
	lda #$6C
	sta c7c_ef_p1m - $4000
	lda #$1A
	sta c7c_ef_p1h - $4000
	lda #$00
	ldx #$18
	bra .te_lim
.te_of0:lda is_43
	beq .te_ms
	lda #$80
	ldx #$18
	bra .te_lim
.te_even:
	jsr te_chk_e
	bne .te_ms
	lda #$36
	sta c7c_ef_p1m - $4000
	lda #$19
	sta c7c_ef_p1h - $4000
	lda #$31
	ldx #$0D
	ldy t7
	beq .te_lim
	lda #$67
	ldx #$0E
.te_lim:tay
	jsr c7c_chk_rlim - $4000
	bcc .te_rd
	clc
	rts
.te_ms:	sec
	rts
.te_rd:	jsr c7c_mul660_p0 - $4000
	lda #$DA
	ldy t7
	beq .te_r0
	lda #$6F
	tam #6
	lda #$CC
.te_r0:	jsr c7c_tai_660 - $4000
	lda t7
	bne .te_d1
	lda t2
	sta $1A02
	clc
	lda t3
	adc c7c_ef_p1m - $4000
	sta $1A03
	lda t4
	adc c7c_ef_p1h - $4000
	sta $1A04
	lda #$99
	jsr c7c_tai_660 - $4000
	lda #1
	sta sp1_f_ok
	stz p0_f_act
	sta snap0_f_ok
	tii t0, snap0_fn0, 2
	clc
	rts
.te_d1:	lda #SHBANK
	tam #6
	stz p1_f_act
	lda #1
	sta snap1_f_ok
	tii t0, snap1_fn0, 2
	clc
	rts

c7c_chk_rlim:
	lda pb_rlim
	cmp #$FF
	beq .cr_ok
	jsr pb_chk_frames_vb
	bcs .cr_ab
	cmp pb_rlim
	bcs .cr_ab
	cmp #109
	bcc .cr_ok
.cr_ab:	sec
	rts
.cr_ok:	clc
	rts

c7c_try_v43:
	lda is_43
	beq .tv_ms
	lda c7c_ef_ok - $4000
	beq .tv_ms
	lda sv_n0
	cmp #41
	bcs .tv_ms
	asl a
	asl a
	ora v0
	ldx #$20
	ldy #$03
	jsr c7c_m43_p0 - $4000
	lda nm
	sec
	sbc #64
	sta t5
	ldy #3
	lda v1
	bne .tv_c
	lda #$DD
	ldx #$60
	bra .tv_g
.tv_c:	lda #$DE
	ldx #$20
.tv_g:	jsr c7c_tai_gen - $4000
	clc
	rts
.tv_ms:	sec
	rts

c7c_tai_660:
	ldx #$CC
	ldy #21
	pha
	lda #20
	bra c7c_tai_set
c7c_tai_396:
	ldx #$40
	ldy #13
	pha
	lda #12
c7c_tai_set:
	sta t5
	pla
c7c_tai_gen:
	sta .t6_op - $4000 + 4
	stx .t6_op - $4000 + 3
	lda #32
	sta .t6_op - $4000 + 5
.t6_lp:	cpy #1
	bne .t6_op
	lda t5
	sta .t6_op - $4000 + 5
.t6_op:	tai $1A00, $DACC, 32
	dey
	beq .t6_dn
	lda .t6_op - $4000 + 3
	clc
	adc #32
	sta .t6_op - $4000 + 3
	bcc .t6_lp
	inc .t6_op - $4000 + 4
	bra .t6_lp
.t6_dn:	rts

c7c_ef_p1m: .db 0
c7c_ef_p1h: .db 0

c7c_mi_ld:
	lda imm_n0
	asl a
	asl a
	ora imm_mvar
	tay
	lda imm_mph
	rts
c7c_mi_hit:
	jsr c7c_mi_ld
	jmp m_hit_go
c7c_mi_set:
	jsr c7c_mi_ld
	jmp m_set_go

c7c_cb_jtbl:
	.dw c7c_cb0, c7c_cb1, c7c_cb2, c7c_cb3, c7c_cb4, c7c_cb5, c7c_cb6, c7c_cb7

c7c_ml:    .db 0
c7c_mh:    .db 0
c7c_pbase: .db $74
c7c_contig:.db 0
c7c_curbk: .db 0
c7c_rend:  .db 0
c7c_uf:    .db 0
c7c_pgcnt: .db 0
c7c_lim:   .db 0
c7c_sbuf:  .db 0
c7c_slim:  .db 0
c7c_pg:    .db 0
c7c_k:     .db 0
c7c_rem:   .db 0
c7c_tmp0:  .db 0
c7c_ef_ok: .db 0
c7c_ef_k:  .db 0

	.if (* > $CD00)
	.fail "Bank 2 ($7C) code overflowed $CD00"
	.endif

	.org $CD00
C7C_MW_P1: .ds 1584
c7c_e79_bk:
	lda ac_ok
	sec
	sbc c79_ac_saved
	beq .bk_r
	inc c79_ac_saved
	jmp c7c_c79_rw
.bk_r:	rts
	.org $D340
C7C_FW_P1: .ds 1280
	.org $D840
C7C_SNAP_P1:.ds 1056

	.org $DC60
	jmp c7c_try_ef - $4000
	jmp c7c_try_m43 - $4000
	jmp c7c_try_v43 - $4000
	jmp c7c_sync_sp1_mid - $4000
	jmp c7c_pcb_43 - $4000

c7c_try_m43:
	lda is_43
	beq .tm_ms
	lda c7c_ef_ok - $4000
	beq .tm_ms
	lda mid_b6f
	bne .tm_ms
	lda t0
	cmp #41
	bcs .tm_ms
	jsr c7c_chk_rlim - $4000
	bcc .tm_rd
	clc
	rts
.tm_ms:	sec
	rts
.tm_rd:	lda t0
	asl a
	asl a
	ora t1
	clx
	cly
	jsr c7c_m43_p0 - $4000
	lda t7
	bne .tm_1
	lda #$D9
	jsr c7c_tai_396 - $4000
	lda #$98
	jsr c7c_tai_396 - $4000
	lda #1
	sta sp1_m_ok
	sta snap0_m_ok
	stz snap0_mb0
	stz p0_m_act
	tii t0, snap0_mn0, 2
	clc
	rts
.tm_1:	lda #$6F
	tam #6
	lda #$CB
	jsr c7c_tai_396 - $4000
	lda #SHBANK
	tam #6
	lda #1
	sta snap1_m_ok
	stz snap1_mb0
	stz p1_m_act
	tii t0, snap1_mn0, 2
	clc
	rts

c7c_ensure_c79:
	jsr ac_detect
	jsr chk_c79_sig
	beq .ce_bk
	lda ac_ok
	and c79_ac_saved
	beq .ce_cd
	cla
	jsr c7c_c79_rw
	jsr chk_c79_sig
	beq .ce_rdy
.ce_cd:	jsr load_c79_cd
	bne .ce_er
.ce_bk:	jsr c7c_e79_bk
.ce_rdy:jmp c79_rdy_b0
.ce_er:	rts

c7c_bake_ef:
	lda ac_ok
	beq .ef_r0
	lda all_near_r0
	cmp #7
	bcc .ef_r0
	lda nf
	bne .ef_go
.ef_r0:	rts
.ef_go:	tma #3
	pha
	lda #SHBANK
	tam #3
	tii cur_tile, C7C_SNAP_P1, 32
	pla
	tam #3
	tii C7C_SNAP_P1, TB_ROW66, 32
	lda TB_ROW66
	eor #$37
	sta TB_ROW66
	jsr c7c_p0_d30
	tai $1A00, TB_ROW66 + 32, 32
	ldx #31
.ef_tc:	lda TB_ROW66,x
	cmp TB_ROW66 + 32,x
	bne .ef_ms
	dex
	bpl .ef_tc
	lda #1
	sta c7c_ef_ok
	rts
.ef_ms:	stz c7c_ef_ok
	jsr c7c_p0_d30
	stz $1A00
	stz c7c_ef_k
.ef_lp:	lda c7c_ef_k
	asl a
	sta t0
	lda c7c_ef_k
	dec a
	and #31
	sta t1
	jsr c7c_bef0
	ldy #$31
	ldx #$0D
	jsr c7c_ef_p0_wr
	ldy #$36
	ldx #$19
	jsr c7c_bake_p1_far
	lda c7c_ef_k
	asl a
	ora #1
	sta t0
	lda c7c_ef_k
	and #31
	sta t1
	jsr c7c_bef0
	cly
	ldx #$18
	jsr c7c_ef_p0_wr
	ldy #$6C
	ldx #$1A
	jsr c7c_bake_p1_far
	lda c7c_ef_k
	asl a
	sta t0
	lda c7c_ef_k
	dec a
	and #31
	sta t1
	lda #1
	sta t7
	jsr c7c_bef1
	ldy #$67
	ldx #$0E
	jsr c7c_ef_p0_wr
	lda is_43
	beq .ef_nx
	inc t0
	jsr c7c_bef1
	ldy #$80
	ldx #$18
	jsr c7c_ef_p0_wr
.ef_nx:	inc c7c_ef_k
	lda #120
	ldx is_43
	beq .ef_cp
	lda #21
.ef_cp:	cmp c7c_ef_k
	beq .ef_m43
	jmp .ef_lp
.ef_m43:lda is_43
	bne .m4_go
	jmp .ef_dn
.m4_go:	stz c7c_ef_k
.m4_n0:	stz c7c_k
.m4_mv:	lda c7c_ef_k
	sta t0
	sta sv_n0
	lda c7c_k
	sta t1
	sta v0
	stz t7
	stz mid_b6f
	stz snap0_m_ok
	stz p0_m_act
	lda #$0C                ; cold_snap_mid (builds SH_SNAP Mid + C7C_SNAP_P1 Mid)
	jsr bake_c79_sh
	clx
	cly
	jsr c7c_ef_m43
	lda #12
	sta t5
	lda #$79
	ldx #$40
	ldy #13
	jsr c7c_sh_tia
	lda #$D8
	ldx #$40
	ldy #13
	jsr c7c_tia_p0
	stz v1
	lda #$1B                ; scan_vis_mid -> SH_VISPRE
	jsr bake_c79_sh
	ldx #$20
	ldy #$03
	jsr c7c_ef_m43
	lda #32
	sta t5
	lda #$7D
	ldx #$60
	ldy #3
	jsr c7c_sh_tia
	inc c7c_k
	lda c7c_k
	cmp #4
	bcs .m4_mvd
	jmp .m4_mv
.m4_mvd:inc c7c_ef_k
	lda c7c_ef_k
	cmp #41
	bcs .m4_n0d
	jmp .m4_n0
.m4_n0d:stz snap0_m_ok
	stz snap1_m_ok
	stz sp1_m_ok
	stz p0_m_act
	stz p1_m_act
.ef_dn:	jsr c7c_p0_d30
	tia TB_ROW66, $1A00, 32
	inc c7c_ef_ok
	stz snap0_f_ok
	stz snap1_f_ok
	stz p0_f_act
	stz p1_f_act
	stz t7
	rts

c7c_p0_d30:
	cla
	ldy #$30
	ldx #$0D
	jmp c7c_p0_set
c7c_bef0:
	stz t7
	stz snap0_f_ok
	stz p0_f_act
	jmp bake_ef_snap
c7c_bef1:
	stz snap1_f_ok
	stz p1_f_act
	jmp bake_ef_snap
c7c_ef_p0_wr:
	jsr c7c_prep_ef_p0
	jmp bake_ef_wr
c7c_ef_m43:
	lda c7c_ef_k
	asl a
	asl a
	ora c7c_k
	jmp c7c_m43_p0
c7c_sh_tia:
	sta t2
	tma #3
	pha
	lda #SHBANK
	tam #3
	lda t2
	jsr c7c_tia_p0
	pla
	tam #3
	rts

c7c_prep_ef_p0:
	lda c7c_ef_k
	sta t6
	jmp c7c_mul660_p0

c7c_pcb_43:
	stz bset_m
	stz bset_f
.p4_nb:	ldx shown
	lda b_fval,x
	beq .p4_fl
	lda b_fn0,x
	cmp n0
	bne .p4_fl
	lda b_nval,x
	beq .p4_fl
	lda b_nn0,x
	cmp n0
	beq .p4_kp
.p4_fl:	inc did_flip
	txa
	eor #1
	sta shown
	tax
.p4_kp:	stx cur_buf
	lda buf_mw0l,x
	sta mw0l
	lda buf_mw0h,x
	sta mw0h
	lda mph
	bne .p4t_r
	tst #$08, LOCKB
	bne .p4t_r
	lda last_move_dir
	lsr a
	bcs .p4t_r
	lda b_mvar,x
	cmp mvar
	beq .p4t_r
	inc bset_m
.p4t_r:	rts

c7c_c79_rw:
	pha
	cla
	ldy #$E0
	ldx #$0F
	jsr c7c_p0_set
	lda #$80
	sta .r_st+2
	sta .w_ld+2
	ldx #32
	pla
	cly
	bne .w_ld
.r_ld:	lda $1A00
.r_st:	sta $8000,y
	iny
	bne .r_ld
	inc .r_st+2
	dex
	bne .r_ld
	rts
.w_ld:	lda $8000,y
	sta $1A00
	iny
	bne .w_ld
	inc .w_ld+2
	dex
	bne .w_ld
	rts

c7c_up_mvis:
	ldx #1
	lda cam_dir
	beq c7c_um_c
	lda nm
	cmp #56
	bcc c7c_um_c
	clx
c7c_um_c:stx c7c_contig
	jmp c7c_up_range

c7c_sp_mvis:
	lda cam_dir
	beq .s_c1
	lda nm
	cmp #56
	bcc .s_c1
	lda vis_cm_ok
	beq .s_vp
	lda vis_cm_n0
	cmp imm_n0
	bne .s_vp
	lda vis_cm_mv
	cmp imm_mvar
	bne .s_vp
	clx
	bra c7c_um_c
.s_vp:	lda vis_pm_ok
	beq .s_c1
	lda vis_pm_n0
	cmp imm_n0
	bne .s_c1
	lda vis_pm_mv
	cmp imm_mvar
	bne .s_c1
	jsr c7c_set_vis_pre
	stz c7c_contig
	jsr c7c_up_range
	jmp c7c_set_vis_cur
.s_c1:	ldx #1
	bra c7c_um_c

c7c_v64_init:
	cla
	ldy #$18
	ldx #$0D
	jsr c7c_p0_set
	stz c7c_ml
	lda #$64
	sta c7c_mh
	ldx #192
	rts

	.if (* > $E000)
	.fail "Bank 2 ($7C) overflow"
	.endif
