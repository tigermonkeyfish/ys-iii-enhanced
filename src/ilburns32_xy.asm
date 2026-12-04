
PARTNER_32   = 0            ; 0 standalone / forest.asm; $7E when paired with ilburns32.asm
PAD_Y_MAX    = 22

SC_SLOPE46   = 46           ; $2E
SC_SLOPE47   = 47           ; $2F
TARGET_MODE  = $2D
BK_SELF      = $7A
BK_COLD      = $7B
BK_FAR_BASE  = $69          ; $69..$78 (16 banks = 32 x 4 KB Far state pages)
COLD_SEC     = 12012

	.include "stubsyms.inc"

TIMER        = $0C00
CD_READ      = $E009        ; System Card cd_read entry
VDCREG       = $F7          ; System Card active VDC register shadow
SPLITS       = $F3
SATF         = $B1          ; bit 1 set while SATB DMA / scroll latch pending

MAPZP        = $34          ; near/mid map bank ($87 in Block 32 slopes)
MODEZP       = $55          ; room scroll flags ($2D in Scenes 46 & 47)
PROPZP       = $59
NBZP         = $66          ; near tile VRAM base ($01E0 door / $02E0 cont)
MBZP         = $6A          ; mid cloud tile VRAM base ($0230 door / $0330 cont)
FBZP         = $6E          ; far horizon tile VRAM base ($0260 door / $0360 cont)

LOCKB        = $2025        ; bit 3 ($08) = dark room load; bit 4 ($10) = transition lock
SCENE        = $207C        ; active scene ID
FRAMES       = $2241        ; VBlank frame counter
TXTPAGE      = $2BFD        ; non-zero when dialogue/item text window allocated
BXRLAT       = $2D04        ; split-0 latched BXR value (copied from BXRV at VBlank)
BXRV         = $2D08        ; playfield BXR latch variable
ZERO09       = $2D09        ; always 0 in play
CAMX         = $2D0C
CAMY         = $2D0E
FINEX        = $2D10        ; stock fine X
FINEY        = $2D11        ; stock fine Y
AREA         = $2F9C        ; active area block (32 in Forest)
PASS         = $339F        ; renderer pass counter
WINDOW       = $36D6        ; non-zero while menu/window active
MENUST       = $3799        ; non-zero on Select / Save-Load screen
MENUPG       = $379B        ; $21 inside Select submenus
PALBG1       = $3C20        ; BG Pal 1 RAM buffer (32 B, clouds)
PALBG2       = $3C40        ; BG Pal 2 RAM buffer (32 B, far)
PALBG3       = $3C60        ; BG Pal 3 RAM buffer (32 B, free -> lossless row-6 seam)

ALLOCEND     = $40B3        ; VRAM allocator end pages (48 B, 0-terminated)
LATCH        = $4AE0        ; latched pass parity in bank $80
BYRLO        = $4AF6        ; playfield split-0 BYR low table (2 B)
BYRHI        = $4AF8        ; playfield split-0 BYR high table (2 B)
SPLITN       = $4B4B
FINEADCX     = $4CC3        ; bank $80 object fine-X add (operand low byte at $4CC4)
FINEADCY     = $4CEB        ; bank $80 object fine-Y add (operand low byte at $4CEC)
CULLY        = $4D87        ; bank $80 bottom sprite cull threshold ($D8 - dy)
ROWGAME      = $5FFF        ; disc_boot flag: 1 = run stock row compositor

GAMEBANK     = $81
OP_MAWRLO    = $6C85        ; stock row 0 MAWR low operand
OP_MAWRHI    = $6C87        ; stock row 0 MAWR high operand
ROWCNT       = $6CCF        ; stock row counter (0 on first row of pass)
OP_ROWMAX    = $6CD1        ; stock row limit operand (17 in $2D slopes)
HOOKSITE     = $6CD4        ; end-of-pass counter site in bank $81
OP_MIDPTR    = $6D0B        ; cloud map pointer ($D000/$D020/$D040/$D060)

FAR0_PTR     = $9621
FAR6_PTR     = $96E1        ; row 6 of far0 in bank $83 (10 rows x 32 cols = 320 B)

SMAIN         = $F7
SLOAD         = SMAIN - 4
ROW_PAD_STEPS = 0           ; zero artificial lag -> pure 60 fps 1-frame passes!

COLD_SETUP      = $00       ; Full room dark-span prebuilder
COLD_SEAM_PREP  = $03
COLD_SEAM_UP    = $06       ; Direct contiguous-run TIA upload to $0002
COLD_PREWARM_C5 = $09       ; Safe SPLITN==1 idle pre-warm of c_fr0_stage & c_c5_stage

zp_p0        = $C8          ; 2 B pointer
zp_p1        = $CA          ; 2 B pointer
zp_t0        = $CC
zp_t1        = $CD
zp_t2        = $CE
zp_t3        = $CF
zp_dx        = $D0
zp_dy        = $D1
zp_nc0       = $D2
zp_nr0       = $D3
zp_fc0       = $D4
zp_fsub      = $D5
zp_mvar      = $D6
zp_r         = $D7
zp_c         = $D8
zp_k         = $D9
zp_xsh       = $DA
zp_yidx      = $DB
zp_ml        = $DC
zp_mh        = $DD
zp_duf       = $DE
zp_tmp       = $DF

vsel	.macro
	lda #\1
	sta <VDCREG
	sta $0000
	.endm

	.bank 0
	.org $A000

	jmp rowent
	jmp satbody
	jmp modinit
	jmp idlework
	jmp idlelate
	jmp lateup
	jmp leave
	jmp norts
	jmp hook

magic:          .db $32, $2D
ac_chk:         .db 0
ac_ok:          .db 0
cold_ok:        .db 0       ; 1 = cold bank $7B loaded & verified
eng:            .db 0
hooked:         .db 0       ; 1 = HOOKSITE patched to STUB_MHOOK
mwr50:          .db 0
pal_on:         .db 0       ; 1 = PALBG3 & VCE $030 active
pool_dirty:     .db 0       ; 1 = VRAM pool modified since last restore
vram_saved:     .db 0
sfb_saved:      .db 0
setok:          .db 0
own_byr:        .db 0
ours:           .db 0       ; 1 = current pass drawn by rowent
rok:            .db 0       ; 1 = pass reached hook cleanly
upl:            .db 0       ; 1 = idlework upload check pending
blk_setup:      .db 0
gap:            .db 0       ; 1 = SLOAD dark pass seen
resuming:       .db 0
ws_f0:          .db 0

ik_sc:          .db $FF
ik_mb:          .db 0
ik_nbl:         .db 0
ik_nbh:         .db 0
ik_mbl:         .db 0
ik_mbh:         .db 0
ik_fbl:         .db 0
ik_fbh:         .db 0

s_sc:           .db 0
s_mb:           .db 0
s_pb:           .db 0
s_pl:           .db 0
s_ph:           .db 0
s_nbl:          .db 0
s_nbh:          .db 0
s_mbl:          .db 0
s_mbh:          .db 0
s_fbl:          .db 0
s_fbh:          .db 0

n_cloud_q:      .db 0       ; unique cloud 2x2 quads built (expected 47)
n_c5_pairs:     .db 0       ; unique cloud row-5 hpairs built (expected 19)
n_far_q:        .db 0       ; unique non-flat far 2x2 quads built (expected 128)

hv:             .db 0       ; desired BXR = dx (0, 2, 4, 6)
sv:             .db 0       ; desired fine Y = dy (0, 2, 4, 6)
want_mvar:      .db 0       ; cloud variant 0..3
want_fsub:      .db 0       ; far fine X 0..7
want_fc0:       .db 0
want_cloud_st:  .db 0
want_far_st:    .db 0
want_seam_c5:   .db 0
want_seam_dy:   .db 0       ; dy (0, 2, 4, 6)
want_seam_fx:   .db 0

cur_cloud_st:   .db $FF, $FF ; uploaded cloud state per pool (0, 1)
cur_far_st:     .db $FF, $FF ; uploaded far state per pool (0, 1)
far_pend_st:    .db $FF
uc_bmd:         .db 0
uff_bhi:        .db 0
vis_fq128:      .db 0
loaded_fq128:   .db 0, 0    ; 1 if 129th Far quad is uploaded per pool (0, 1)
spilled_to_f1:  .db 0       ; >0 once .dtu_1f_entry crossed VBlank into F1
was_row_pass:   .db 0       ; 1 if ROWDRAW (rowent) ran on this pass
cur_seam_ok:    .db 0, 0    ; 1 if seam tiles match cur_seam_* per pool (0, 1)
cur_seam_c5:    .db $FF, $FF
cur_seam_dy:    .db $FF, $FF
cur_seam_fx:    .db $FF, $FF
cur_seam_nc0:   .db $FF, $FF
cur_seam_nr0:   .db $FF, $FF

target_pool:    .db 0
seam_any_vis:   .db 0       ; 1 if at least one col on br=6 was uncovered
seam_staged_now:.db 0       ; 1 if seam RAM stage prepared and awaiting COLD_SEAM_UP
bat_nc0:        .db $FF, $FF ; last drawn nc0 per BAT buffer (0, 1)
bat_nr0:        .db $FF, $FF ; last drawn nr0 per BAT buffer (0, 1)
bat_fc0:        .db $FF, $FF ; last drawn fc0 per BAT buffer (0, 1)
vis_nc0:        .db $FF
vis_nr0:        .db $FF
last_nc0:       .db 0
last_nr0:       .db 0

last_p1_c6:     .db $FF     ; PALBG1[3] lo cache for fade tracking
last_p1_c7:     .db $FF     ; PALBG1[3] hi cache
last_p2_c4:     .db $FF     ; PALBG2[2] lo cache
last_p2_c5:     .db $FF     ; PALBG2[2] hi cache

sav_byr_ok:     .db 0
baselo:         .db $FF, $8F
basehi:         .db $FF, $00
buf_bylo:       .db $FF, $8F
buf_byhi:       .db $FF, $00

row0_fr:        .db 0       ; FRAMES at row 0 entry
new_b_ofs:      .db 0
u_vblf:         .db 0       ; FRAMES at do_tile_uploads entry
uc_p0_m:        .db 0       ; MAWR lo tracker
uc_p0_h:        .db 0       ; MAWR hi tracker
bat_defer:      .db 0       ; 1/2 = hidden-BAT blast mode
def_ml:         .db 0       ; target BAT MAWR lo ($02 or $82)
def_mh:         .db 0       ; target BAT MAWR hi ($00 or $04)
vbl_chk:        .db 0       ; atomic VBlank epoch check for tile bursts
hs_base:        .db 0       ; bitmask scratch
my_hs:          .db 0
active_hv:      .db 0       ; currently displayed BXR on active BAT buffer
active_sv:      .db 0       ; currently displayed fine Y on active BAT buffer
active_pool:    .db 0       ; currently displayed BAT buffer index (0 or 1)
pend_2f_commit: .db 0       ; 2 = 2-frame pass: commit BAT/HV/SV after hidden upload
smc_th_tmp:     .db 0       ; contiguous upload tracker
ndist:          .db 0

; Diagnostics for gate inspection
cnt_frames:     .dw 0
cnt_cloud_up:   .dw 0
cnt_seam_up:    .dw 0
cnt_far_up:     .dw 0
cnt_cache_hit:  .dw 0
vis_tbl_vhi:    .db $80
ws8_mode:       .db 0
ws8_snap_hi:    .db $A4
ws8_tag_lo:     .db $20
ws8_dir:        .db 0

in_cx:          .dw 0
in_cy:          .dw 0
prev_cx_lo:     .db 0
prev_cy_lo:     .db 0
cam_dx:         .db 0
cam_dy:         .db 0
tr0m:           .db 0
ref_tr0:        .db 0
ref_s0:         .db 0
row0_late:      .db 0
pre_comm:       .db 0
pass_done:      .db 0

zero_w:         .dw 0
zp_save:        .ds 24
cd_zp_save:     .ds 8

CLOUD_ROW_LO:
	.db <(CLOUD_IBAT + 0*66), <(CLOUD_IBAT + 1*66), <(CLOUD_IBAT + 2*66)
	.db <(CLOUD_IBAT + 3*66), <(CLOUD_IBAT + 4*66), <(CLOUD_IBAT + 5*66)
CLOUD_ROW_HI:
	.db >(CLOUD_IBAT + 0*66), >(CLOUD_IBAT + 1*66), >(CLOUD_IBAT + 2*66)
	.db >(CLOUD_IBAT + 3*66), >(CLOUD_IBAT + 4*66), >(CLOUD_IBAT + 5*66)

ROW_NMIN_M4  = $8F80        ; 256-B ROW_NMIN in MPR4 = BK_COLD ($CF80 in Bank 1)
ROW_NMAX_M4  = $9B00        ; 256-B ROW_NMAX in MPR4 = BK_COLD ($DB00 in Bank 1)
ROW_NMIN_M6  = $CF80
ROW_NMAX_M6  = $DB00
ROW_BUF       = $9080       ; 66-B runtime BAT row scratch in MPR4 = BK_COLD ($D080 in Bank 1, post-cold)
FAR_IBAT_P1   = $9100       ; 960-B Pool 1 Far BAT words in MPR4 = BK_COLD ($D100..$D4BF in Bank 1, post-cold)
CLOUD_IBAT_P1 = $94C0       ; 396-B Pool 1 Cloud BAT words in MPR4 = BK_COLD ($D4C0..$D64B in Bank 1, post-cold)
SEAM_IBAT_P1  = $964C       ; 66-B Pool 1 Seam BAT words in MPR4 = BK_COLD ($D64C..$D68D in Bank 1, post-cold)

sfb_vhi:        .db $26
seam_p1_vhi:    .db $29
cloud_vhi_tbl:  .db $74, $26
far_vhi_tbl:    .db $78, $2D
fq128_vhi_tbl:  .db $77, $2C
uff_vhi:        .db $78
uff_mofs:       .db 0

; ============================================================================
; Helper Subroutines (Bank 0)
; ============================================================================
norts:
	rts

zp_enter:
	tii $20C8, zp_save, 12
	tii $20D4, zp_save+12, 12
	rts

zp_leave:
	tii zp_save, $20C8, 12
	tii zp_save+12, $20D4, 12
	rts

ac_detect:
	lda ac_chk
	bne .done
	lda #1
	sta ac_chk
	stz ac_ok
	lda $1AFF
	cmp #$51
	bne .done
	lda $1A09
	pha
	lda $1A02
	pha
	stz $1A09
	lda #$5A
	sta $1A02
	cmp $1A02
	bne .rest
	lda #$A5
	sta $1A02
	cmp $1A02
	bne .rest
	lda #1
	sta ac_ok
.rest:
	pla
	sta $1A02
	pla
	sta $1A09
.done:
	rts

ac_p0_init:
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	rts

; Self-loaded Cold Bank $7B check & CD_READ loader (called ONLY when ac_ok == 1)
cold_sig_ref:
	.db "ILB32XYB"

chk_cold_sig:
	ldx #7
.lp:	lda $C00C,x
	cmp cold_sig_ref,x
	bne .bad
	dex
	bpl .lp
	clc
	rts
.bad:	sec
	rts

ensure_cold7b:
	tma #6
	pha
	lda #BK_COLD
	tam #6
	lda cold_ok
	beq .load
	jsr chk_cold_sig
	bcc .ok
.load:
	stz cold_ok
	tma #3
	pha
	lda #BK_COLD
	tam #3
	ldx #7
.sv:	lda <$F8,x
	sta cd_zp_save,x
	dex
	bpl .sv

	lda #4
	sta <$F8
	stz <$FA
	lda #$60
	sta <$FB
	stz <$FC
	lda #>COLD_SEC
	sta <$FD
	lda #<COLD_SEC
	sta <$FE
	lda #1
	sta <$FF
	jsr CD_READ
	tay

	ldx #7
.rs:	lda cd_zp_save,x
	sta <$F8,x
	dex
	bpl .rs

	pla
	tam #3
	tya
	bne .fail
	jsr chk_cold_sig
	bcs .fail
	lda #1
	sta cold_ok
.ok:
	pla
	tam #6
	clc
	rts
.fail:
	pla
	tam #6
	sec
	rts

call_cold:
	sta .cj+1
	tma #6
	pha
	lda #BK_COLD
	tam #6
.cj:	jsr $C000
	pla
	tam #6
	rts

mwr_set50:
	lda mwr50
	bne .x
	php
	sei
	st0 #9
	st1 #$50
	st2 #$00
	lda <VDCREG
	sta $0000
	plp
	lda #1
	sta mwr50
.x:	rts

mwr_set5a:
	lda mwr50
	beq .x
	php
	sei
	st0 #9
	st1 #$5A
	st2 #$00
	lda <VDCREG
	sta $0000
	plp
	stz mwr50
.x:	rts

sprest:
	lda FINEADCX
	cmp #$6D
	bne .y
	lda FINEADCX+2
	cmp #>FINEX
	bne .y
	lda #<FINEX
	sta FINEADCX+1
.y:	lda FINEADCY
	cmp #$6D
	bne .c
	lda FINEADCY+2
	cmp #>FINEY
	bne .c
	lda #<FINEY
	sta FINEADCY+1
.c:	lda #$D8
	sta CULLY
	rts

sp_engage_xy:
	lda FINEADCX
	cmp #$6D
	bne .x
	lda FINEADCX+2
	cmp #>FINEX
	bne .x
	lda FINEADCY
	cmp #$6D
	bne .x
	lda FINEADCY+2
	cmp #>FINEY
	bne .x
	lda ZERO09
	bne .x
	lda #<ZERO09
	sta FINEADCX+1
	sta FINEADCY+1
.x:	lda #$D8
	sec
	sbc sv
	sta CULLY
	rts

; Compute hv, sv, want_mvar, want_cloud_st, want_far_st, want_fc0, want_seam_* from live CAMX/CAMY/OP_MIDPTR
; Uses only A, X, Y and module state bytes (no ZP scratch needed; safe in satbody with MPR3 not assumed!)
latch_live_cam_wants:
	lda CAMX
	sec
	sbc prev_cx_lo
	sta cam_dx
	lda CAMY
	sec
	sbc prev_cy_lo
	sta cam_dy
	tii CAMX, in_cx, 4
	lda in_cx
	sta prev_cx_lo
	lda in_cy
	sta prev_cy_lo
compute_scroll_wants:
	lda in_cx
	clc
	adc #16
	tax
	lda in_cx+1
	adc #0
	bpl .csw_cxp
	ldx #0
	cla
	bra .csw_cxok
.csw_cxp:
	cmp #1
	bcc .csw_cxok
	bne .csw_cxm
	cpx #0
	beq .csw_cxok
.csw_cxm:
	ldx #0
	lda #1
.csw_cxok:
	lsr a                   ; C = clamped hi (0 or 1)
	txa
	and #6
	sta hv
	txa
	ror a
	lsr a
	lsr a
	sta last_nc0

	lda in_cy+1
	bmi .csw_cy0
	bne .csw_cym
	lda in_cy
	cmp #129
	bcc .csw_cyok
.csw_cym:
	lda #128
	bra .csw_cyok
.csw_cy0:
	cla
.csw_cyok:
	tax
	and #6
	sta sv
	sta want_seam_dy
	txa
	lsr a
	lsr a
	lsr a
	sta last_nr0

	; 3. Cloud variant: when MPR3=$81 use OP_MIDPTR; otherwise keep want_mvar (OP_MIDPTR only changes in ROWDRAW!)
	tma #3
	cmp #GAMEBANK
	bne .csw_mv_have
	lda OP_MIDPTR
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	and #3
	sta want_mvar
.csw_mv_have:
	lda want_mvar
	asl a
	asl a
	sta .csw_or1+1
	lda hv
	lsr a
.csw_or1:
	ora #0
	sta want_seam_c5

	lda want_mvar
	asl a
	asl a
	asl a
	asl a
	sta .csw_or2+1
	lda sv
	asl a
.csw_or2:
	ora #0
	sta .csw_or3+1
	lda hv
	lsr a
.csw_or3:
	ora #0
	sta want_cloud_st

	; 4. Far fx_base = ((in_cx >> 1) - hv) & 127 -> want_fc0, want_fsub, want_far_st
	lda in_cx+1
	cmp #$80
	lda in_cx
	ror a
	sec
	sbc hv
	and #$7F
	sta want_seam_fx
	tax
	and #7
	sta want_fsub
	sta .csw_or4+1
	txa
	lsr a
	lsr a
	lsr a
	sta want_fc0

	lda sv
	lsr a
	asl a
	asl a
	asl a
.csw_or4:
	ora #0
	sta want_far_st
	rts

save_byr_once:
	lda sav_byr_ok
	bne .x
	lda BYRLO
	sta baselo
	lda BYRLO+1
	sta baselo+1
	lda BYRHI
	sta basehi
	lda BYRHI+1
	sta basehi+1
	lda #1
	sta sav_byr_ok
.x:	rts

restore_byr:
	lda own_byr
	beq .x
	lsr a
	bcc .b1
	lda baselo
	sta BYRLO
	lda basehi
	sta BYRHI
.b1:	lda own_byr
	bit #2
	beq .cl
	lda baselo+1
	sta BYRLO+1
	lda basehi+1
	sta BYRHI+1
.cl:	stz own_byr
.x:	rts

hookin:
	lda HOOKSITE
	cmp #$20
	bne .g
	lda HOOKSITE+1
	cmp #<STUB_MHOOK
	bne .no
	lda HOOKSITE+2
	cmp #>STUB_MHOOK
	bne .no
	bra .ok
.g:	cmp #$EE
	bne .no
	lda HOOKSITE+1
	cmp #<PASS
	bne .no
	lda HOOKSITE+2
	cmp #>PASS
	bne .no
	lda #<STUB_MHOOK
	sta HOOKSITE+1
	lda #>STUB_MHOOK
	sta HOOKSITE+2
	lda #$20
	sta HOOKSITE
.ok:	lda #1
	sta hooked
	clc
	rts
.no:	sec
	rts

hookout4:
	stz hooked
	tma #4
	pha
	lda #GAMEBANK
	tam #4
	lda HOOKSITE+$2000
	cmp #$20
	bne .r
	lda HOOKSITE+$2001
	cmp #<STUB_MHOOK
	bne .r
	lda HOOKSITE+$2002
	cmp #>STUB_MHOOK
	bne .r
	lda #$EE
	sta HOOKSITE+$2000
	lda #<PASS
	sta HOOKSITE+$2001
	lda #>PASS
	sta HOOKSITE+$2002
.r:	pla
	tam #4
	rts

restore_row_mawr:
	php
	sei
	st0 #0
	lda OP_MAWRLO
	sta $0002
	lda OP_MAWRHI
	sta $0003
	lda <VDCREG
	sta $0000
	plp
	rts

sync_pal3:
	lda pal_on
	beq .do
	lda PALBG1+6
	cmp last_p1_c6
	bne .do
	lda PALBG1+7
	cmp last_p1_c7
	bne .do
	lda PALBG2+4
	cmp last_p2_c4
	bne .do
	lda PALBG2+5
	cmp last_p2_c5
	beq .x
.do:
	tii PALBG2, PALBG3, 18
	lda PALBG1+6
	sta PALBG3+18
	lda PALBG1+7
	sta PALBG3+19
	tii PALBG1+12, PALBG3+20, 8
	stz PALBG3+28
	stz PALBG3+29
	stz PALBG3+30
	stz PALBG3+31
	lda gap
	beq .sp_vce
	tst #$08, LOCKB
	bne clear_pal_cache
.sp_vce:
	jsr flush_pal3_vce
	lda PALBG1+6
	sta last_p1_c6
	lda PALBG1+7
	sta last_p1_c7
	lda PALBG2+4
	sta last_p2_c4
	lda PALBG2+5
	sta last_p2_c5
	lda #1
	sta pal_on
.x:	rts

clear_pal3:
	lda pal_on
	beq clear_pal_ret
	stz zero_w
	stz zero_w+1
	tai zero_w, PALBG3, 32
	jsr flush_pal3_vce
clear_pal_cache:
	stz pal_on
	lda #$FF
	sta last_p1_c6
	sta last_p2_c4
clear_pal_ret:
	rts

flush_pal3_vce:
	php
	sei
	lda #$30
	sta $0402
	stz $0403
	tia PALBG3, $0404, 16
	plp
	nop
	php
	sei
	lda #$38
	sta $0402
	stz $0403
	tia PALBG3+16, $0404, 16
	plp
	rts

; Helper: zero X contiguous VRAM tiles starting at MAWR = Y(hi):A(lo), VBlank- & RCR-safe
zero_vram_run:
	sta uc_p0_m
	sty uc_p0_h
	stz zero_w
	stz zero_w+1
	tai zero_w, VIS_SEAM, 32
.zlp:	jsr wr_vis_seam_tile_vram
	dex
	bne .zlp
	bra rest_vdc_reg

restore_card_run:
	stz $1A02
	sty $1A03
restore_card_run_from_p0:
	sta uc_p0_h
	jsr ac_p0_init
	lda #$01
	sta $1A04
.rcr_lp:
	tai $1A00, VIS_SEAM, 32
	jsr wr_vis_seam_tile_vram
	dex
	bne .rcr_lp
rest_vdc_reg:
	php
	sei
	lda <VDCREG
	sta $0000
	plp
	rts

wr_vis_seam_tile_vram:
.redo:	lda FRAMES
	sta vbl_chk
	php
	sei
	st0 #0
	lda uc_p0_m
	sta $0002
	lda uc_p0_h
	sta $0003
	vsel 2
	plp
	tia VIS_SEAM, $0002, 32
	lda FRAMES
	cmp vbl_chk
	bne .redo
	lda uc_p0_m
	clc
	adc #$10
	sta uc_p0_m
	bcc .nx
	inc uc_p0_h
.nx:	rts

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

wait_next_frame:
	php
	pla
	bit #$04
	bne .wnf_x
	lda FRAMES
.wnf_lp:cmp FRAMES
	beq .wnf_lp
.wnf_x:	rts

write_stock_bat1:
	ldx #$04
	lda #$82
	bra wsb_set
write_stock_bat0:
	clx
	lda #$02
wsb_set:
	stx def_mh
	sta def_ml
	lda cold_ok
	beq .wsb_x
	lda setok
	beq .wsb_x
	lda LOCKB
	and #$08
	bne .wsb_x
	jsr is_target_scene
	bcc .wsb_x
	lda SCENE
	cmp s_sc
	bne .wsb_x
	jsr latch_live_cam_wants
	jsr zp_enter
	jsr stock_bat_buf
	jmp zp_leave
.wsb_x:	rts

stock_bat_buf:
	tma #3
	pha
	tma #4
	pha
	lda <VDCREG
	pha
	lda #$79
	tam #3

	lda last_nc0
	sta <zp_nc0
	lda in_cx+1
	cmp #$80
	lda in_cx
	ror a
	lsr a
	lsr a
	lsr a
	and #$0F
	sta <zp_fc0

	lda want_mvar
	asl a
	asl a
	asl a
	asl a
	asl a
	sta <zp_mvar

	lda last_nr0
	jsr set_np79_row

	lda #$1F
	sta <zp_tmp
	lda def_mh
	sta <zp_mh
	lda def_ml
	sta <zp_ml
	stz <zp_r
.csb_rlp:
	lda <zp_r
	cmp #6
	bcs .csb_far

	lda s_mb
	tam #4
	lda <zp_r
	ora #$90
	sta <zp_t1
	lda <zp_mvar
	sta <zp_t0
	stz <zp_duf
	lda #$10
	sta <zp_yidx
	stz <zp_xsh
	bra .csb_bg

.csb_far:
	lda s_pb
	tam #4
	lda <zp_r
	sec
	sbc #6
	cmp #10
	bcc .csb_frok
	lda #9
.csb_frok:
	stz <zp_t1
	asl a
	asl a
	asl a
	asl a
	asl a
	rol <zp_t1
	clc
	adc #<FAR6_PTR
	sta <zp_t0
	lda <zp_t1
	adc #>FAR6_PTR
	sta <zp_t1
	lda <zp_fc0
	sta <zp_duf
	lda #$20
	sta <zp_yidx
	lda #2
	sta <zp_xsh

.csb_bg:
	ldy #0
	stz <zp_c
.csb_bglp:
	tya
	clc
	adc <zp_duf
	and <zp_tmp
	phy
	tay
	lda [zp_t0],y
	ldx <zp_xsh
	clc
	adc s_mbl,x
	phx
	ldx <zp_c
	sta stock_row_buf,x
	plx
	lda s_mbh,x
	adc #0
	and #$07
	ora <zp_yidx
	ldx <zp_c
	sta stock_row_buf+1,x
	inx
	inx
	stx <zp_c
	ply
	iny
	cpy #33
	bcc .csb_bglp

.csb_near:
	ldy #1
.csb_nlp:
	lda [zp_p0],y
	bmi .csb_nnx
	sta stock_row_buf,y
	dey
	lda [zp_p0],y
	sta stock_row_buf,y
	iny
.csb_nnx:
	iny
	iny
	cpy #66
	bcc .csb_nlp

.csb_vwr:
	lda FRAMES
	sta vbl_chk
	php
	sei
	st0 #0
	lda <zp_ml
	sta $0002
	lda <zp_mh
	sta $0003
	vsel 2
	plp
	tia stock_row_buf, $0002, 32
	tia stock_row_buf+32, $0002, 32
	tia stock_row_buf+64, $0002, 2
	lda FRAMES
	cmp vbl_chk
	bne .csb_vwr

	lda last_nr0
	clc
	adc <zp_r
	cmp #31
	bcs .csb_nr_done
	lda <zp_p0
	clc
	adc #$80
	sta <zp_p0
	bcc .csb_nr_done
	inc <zp_p0+1
.csb_nr_done:
	lda <zp_ml
	clc
	adc #64
	sta <zp_ml
	bcc .csb_mho
	inc <zp_mh
.csb_mho:
	inc <zp_r
	lda <zp_r
	cmp #17
	bcs .csb_done
	jmp .csb_rlp

.csb_done:
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	pla
	tam #3
	rts

restore_pool0:
	lda pool_dirty
	beq .rp0_x
	lda vram_saved
	beq .zero_all
	stz uc_p0_m
	lda #$74
	ldy #$40
	ldx #50
	jsr restore_card_run
	bra .z_rest
.zero_all:
	lda #$00
	ldy #$74
	ldx #50
	jsr zero_vram_run
.z_rest:
	lda #$20
	ldy #$77
	ldx #142
	jsr zero_vram_run
	lda #$70
	ldy #$6F
	ldx #9
	jsr zero_vram_run
	lda #$80
	ldy #$6B
	ldx #8
	jmp zero_vram_run
.rp0_x:	rts

restore_sfb:
	lda pool_dirty
	beq .rsf_x
	lda sfb_saved
	beq .rsf_x
	stz uc_p0_m
	lda sfb_vhi
	ldy #$D0
	ldx #81
	jsr restore_card_run
	lda #$E0
	sta $1A02
	lda #$DD
	sta $1A03
	lda #$F0
	sta uc_p0_m
	lda sfb_vhi
	clc
	adc #$06
	ldx #129
	jmp restore_card_run_from_p0
.rsf_x:	rts

; Restore Pool 0 & Pool 1, then reset caches
restore_pool:
	lda pool_dirty
	bne .rp_go
	rts
.rp_go:
	jsr restore_pool0
	jsr restore_sfb
.rp_clr_st:
	jsr reset_pool_caches
	stz pool_dirty
.x:	rts

reset_pool_caches:
	lda #$FF
	sta cur_cloud_st
	sta cur_cloud_st+1
	sta cur_far_st
	sta cur_far_st+1
	sta far_pend_st
	sta bat_nc0
	sta bat_nc0+1
	sta bat_nr0
	sta bat_nr0+1
	sta bat_fc0
	sta bat_fc0+1
	sta vis_nc0
	sta vis_nr0
	stz vis_fq128
	stz loaded_fq128
	stz loaded_fq128+1
	stz spilled_to_f1
	stz cur_seam_ok
	stz cur_seam_ok+1
	ldx #7
.rpc_fm:
	stz LOADED_FMASK,x
	stz LOADED_FMASK+8,x
	stz VIS_FMASK,x
	stz VIS_CMASK,x
	dex
	bpl .rpc_fm
	ldx #11
.rpc_cm:
	stz LOADED_CMASK,x
	dex
	bpl .rpc_cm
	rts

alloc_conflict:
	ldx #0
.lp:	lda ALLOCEND,x
	beq .ok
	cmp #$6B
	bcs .hit
	inx
	cpx #48
	bne .lp
.ok:	clc
	rts
.hit:	sec
	rts

should_standdown:
	lda LOCKB
	and #$18
	beq .lock_ok
	lda gap
	bne .lock_ok
	jsr is_lit_fadeout
	bcc .yes
.lock_ok:
	lda WINDOW
	ora TXTPAGE
	ora MENUST
	bne .yes
	jsr alloc_conflict
	bcs .yes
	clc
	rts
.yes:	sec
	rts

disengage_soft:
	lda eng
	beq .ds_no_eng
	lda active_pool
	beq .ds_ap0
	; active_pool == 1: flip cleanly to BAT 0 + Pool 0 first so BAT 1 & s_fb go off-screen!
	stz active_pool
	jsr apply_active_scroll
	jsr wait_next_frame
.ds_ap0:
	; active_pool == 0 (BAT 0 + Pool 0 displayed): BAT 1 & s_fb are 100% off-screen
	jsr restore_sfb
	jsr write_stock_bat1
	jsr wait_next_frame
	php
	sei
	lda baselo+1
	sta BYRLO
	sta BYRLO+1
	lda basehi+1
	sta BYRHI
	sta BYRHI+1
	lda #3
	sta own_byr
	plp
	jsr .ds_regs_nb
	jsr wait_next_frame
	; Hardware is now displaying 100% clean Stock BAT 1 + restored s_fb; BAT 0 & Pool 0 are off-screen!
	jsr write_stock_bat0
	jsr restore_pool0
	jsr restore_byr
	bra .ds_clr
.ds_no_eng:
	lda pool_dirty
	ora own_byr
	ora mwr50
	ora pal_on
	beq .ds_regs_only
	jsr wait_next_frame
	jsr .ds_regs
	jsr restore_pool0
	jsr restore_sfb
	bra .ds_clr
.ds_regs_only:
	jsr .ds_regs
.ds_clr:
	jsr reset_pool_caches
	stz pool_dirty
	stz eng
	stz ours
	stz rok
	stz upl
	stz bat_defer
	stz resuming
	stz row0_late
	stz pre_comm
	stz pass_done
	ldx #3
.ds_ca:	stz active_hv,x
	dex
	bpl .ds_ca
	rts
.ds_regs:
	jsr restore_byr
.ds_regs_nb:
	jsr sprest
	jsr hookout4
	stz BXRV
	stz BXRLAT
	jsr clear_pal3
	jmp mwr_set5a

disengage_row:
	jsr disengage_leave
	jmp restore_row_mawr

disengage_leave:
	jsr disengage_soft
	stz setok
	stz vram_saved
	stz sfb_saved
	stz sav_byr_ok
	stz blk_setup
	stz gap
	lda #$FF
	sta ik_sc
	rts

is_lit_fadeout:
	lda eng
	beq .lf_no
	lda LOCKB
	and #$08
	beq .lf_no
	lda gap
	bne .lf_no
	lda PALBG1+6
	ora PALBG1+7
	ora PALBG2+4
	ora PALBG2+5
	ora last_p1_c6
	ora last_p1_c7
	ora last_p2_c4
	ora last_p2_c5
	beq .lf_no
	sec
	rts
.lf_no:	clc
	rts

is_target_scene:
	lda SCENE
	cmp #SC_SLOPE46
	beq .yes
	cmp #SC_SLOPE47
	beq .yes
	jmp is_lit_fadeout
.yes:	sec
	rts

; ============================================================================
; Entry 2: modinit / Entry 6: leave
; ============================================================================
modinit:
	ldx #10
.mi_c0:	stz ac_chk,x
	dex
	bpl .mi_c0
	ldx #5
.mi_c1:	stz own_byr,x
	dex
	bpl .mi_c1
	stz sav_byr_ok
	stz n_cloud_q
	stz cnt_cache_hit
	stz cnt_cache_hit+1
	lda #$FF
	sta ik_sc
	jsr reset_pool_caches
	stz row0_late
	stz pre_comm
	stz was_row_pass
	stz pend_2f_commit
	stz active_hv
	stz active_sv
	stz active_pool
	jsr ac_detect
	lda ac_ok
	beq .no_ac
	jmp ensure_cold7b       ; Preload cold bank $7B inside areaload BEFORE CD_PLAY (0 mid-area CD_READ!)
.no_ac:
	lda #1
	sta ROWGAME
	rts

leave:
	jsr disengage_leave
	stz ROWGAME
	rts

; ============================================================================
; Entry 0: rowent
; ============================================================================
rowent:
	lda ROWCNT
	beq .r0
	lda ours
	bne .claim_rest
	sec
	rts
.claim_rest:
	clc
	rts

.r0:
	jsr rdtim
	sta tr0m
	lda FRAMES
	sta row0_fr
	stz pre_comm
	stz pass_done
	stz seam_staged_now
	stz ours

	jsr is_target_scene
	bcs .chk_ac

	jsr any_full_state
	beq .chk_partner
	tsx
	cpx #SLOAD
	bne .nt_dis
	stz sfb_saved
.nt_dis:
	jsr disengage_row
.chk_partner:
	.if PARTNER_32
	lda STUB_CURBLK
	cmp #32
	bne .pass_stock
	lda SCENE
	cmp #43
	bcc .pass_stock
	cmp #46
	bcs .pass_stock
	stz ROWGAME
	lda #PARTNER_32
	sta STUB_CURMOD
	pla
	pla
	jmp STUB_ROWM
	.endif
.pass_stock:
	stz STUB_T0OK
	lda #1
	sta ROWGAME
	sec
	rts

.chk_ac:
	jsr ac_detect
	lda ac_ok
	bne .in_target
	jsr mwr_set5a
	bra .pass_stock

.in_target:
	; Check mode & valid tile/map bases (including 16-tile alignment of FBZP for Pool 1)
	lda <MODEZP
	cmp #TARGET_MODE
	bne .pass_stock
	lda <MAPZP
	beq .pass_stock
	lda <NBZP
	ora <NBZP+1
	beq .pass_stock
	lda <MBZP
	ora <MBZP+1
	beq .pass_stock
	lda <MBZP
	and #$0F
	bne .pass_stock
	lda <FBZP
	ora <FBZP+1
	beq .pass_stock
	lda <FBZP
	and #$0F
	bne .pass_stock

	tsx
	cpx #SLOAD
	bne .not_sload
	lda LOCKB
	and #$08
	beq .not_sload
	lda eng
	ora hooked
	ora own_byr
	ora mwr50
	ora pal_on
	beq .sload_setup
	stz sfb_saved
	jsr disengage_row
.sload_setup:
	stz setok
	stz vram_saved
	stz sfb_saved
	jsr capture_room_key
	jsr run_dark_setup_sload
	jsr restore_row_mawr
.sload_gap:
	lda #1
	sta gap
	jmp .pass_stock

.not_sload:
	tsx
	cpx #SMAIN
	beq .chk_main
	jmp .pass_stock

.chk_main:
	lda LOCKB
	and #$18
	bne .chk_sd
	stz gap
.chk_sd:
	jsr should_standdown
	bcc .active_pass
	jsr any_soft_state
	bne .do_sd
	jmp .pass_stock
.do_sd:
	jsr disengage_soft
	jsr restore_row_mawr
	jmp .pass_stock

.active_pass:
	jsr is_lit_fadeout
	bcs .key_ready
	jsr check_key_match
	beq .key_ready
	jsr any_full_state
	beq .sched_blk
	lda gap
	pha
	jsr disengage_row
	pla
	sta gap
.sched_blk:
	jsr capture_room_key
	lda #1
	sta blk_setup
	jmp .pass_stock

.key_ready:
	jsr ensure_cold7b
	bcc .cold_rdy
	jmp .pass_stock
.cold_rdy:
	jsr hookin
	bcc .hook_rdy
	jmp .pass_stock
.hook_rdy:
	jsr save_byr_once
	jsr latch_live_cam_wants
	jsr row_prep_and_pad
	lda eng
	bne .eng_on
	jmp .resume_pass
.eng_on:
	jsr mwr_set50
	jsr sync_pal3
	jmp .prestage_cur
.resume_pass:
	lda resuming
	cmp #2
	beq .res_s2
	; Stage 1 (resuming 0->1): keep stock display steady while idlework warms Pool 0 tiles offscreen!
	lda #1
	sta resuming
	sta was_row_pass
	sta upl
	stz target_pool
	stz active_pool
	stz bat_defer
	jsr set_def_m_tp
	lda #1
	sta ROWGAME
	sec
	rts
.res_s2:
	jsr sp_engage_xy
	stz ref_s0
	lda SPLITN
	bne .ib_ns0
	inc ref_s0
.ib_ns0:
	lda tr0m
	sta ref_tr0
	stz row0_late
	stz target_pool
	stz active_pool
	lda #2
	sta bat_defer
	jsr set_def_m_tp
	jsr set_seam_stage_tp
	lda #16
	sta ROWCNT
	lda #1
	sta was_row_pass
	sta upl
	stz ROWGAME
	clc
	rts
.prestage_cur:
	jsr apply_active_scroll

	lda SPLITN
	bne .rt_calc
	lda ref_s0
	beq .rt_lock_s0
.rt_calc:
	lda ref_tr0
	sec
	sbc tr0m
	bcs .rt_ok
	adc #116
.rt_ok:
	cmp #12
	bcc .rt_lock
	cmp #96
	bcs .rt_lock
	ldx SPLITN
	bne .rt_store_late
	cmp #24
	bcs .rt_lock_s0
.rt_store_late:
	sta row0_late
	lda ref_tr0
	bne .rt_dec
	lda #116
.rt_dec:
	dec a
	sta ref_tr0
	bra .rt_done
.rt_lock_s0:
	lda #1
	sta ref_s0
.rt_lock:
	lda tr0m
	sta ref_tr0
	stz row0_late
.rt_done:

	ldx active_pool
	stx target_pool
	stz bat_defer
	stz seam_staged_now
	lda last_nc0
	cmp bat_nc0,x
	bne .row_flip_tp
	lda last_nr0
	cmp bat_nr0,x
	bne .row_flip_tp
	lda want_fc0
	cmp bat_fc0,x
	bne .row_flip_tp
	jsr need_cloud_pool_x
	bcs .row_flip_tp
	jsr need_seam_pool_x
	bcs .row_flip_tp
	jsr need_far_pool_x
	bcc .row_set_defm
.row_flip_tp:
	txa
	eor #1
	sta target_pool
	jsr calc_bat_defer_tp
	jsr set_seam_stage_tp
.row_set_defm:
	jsr set_def_m_tp
	lda row0_late
	cmp #65
	bcc .rft_chk_mvar
	lda SPLITN
	cmp #2
	beq .rft_do_pre
.rft_chk_mvar:
	lda SPLITN
	beq .set_rowcnt
	lda bat_defer
	cmp #2
	bne .set_rowcnt
	lda row0_late
	cmp #32
	bcs .rft_inc_pass
	cmp #20
	bcc .set_rowcnt
	ldx target_pool
	lda cur_cloud_st,x
	eor want_cloud_st
	and #$30
	beq .set_rowcnt
.rft_inc_pass:
	inc PASS
	inc pass_done
.rft_do_pre:
	tma #4
	pha
	lda <VDCREG
	pha
	jsr commit_hv_sv_now
	lda active_hv
	sta BXRLAT
	inc pre_comm
	jsr dtu_blast_top7
	jsr dtu_upload_cloud_seam
	jsr dtu_blast_far10
	jsr dtu_upload_far_if_needed
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	bra .set_rowcnt

.set_rowcnt:
	lda #16
	sta ROWCNT

.claim_rdy:
	lda #1
	sta eng
	sta ours
	sta rok
	sta was_row_pass
	stz ROWGAME
	clc
	rts

set_def_m_tp:
	lda target_pool
	bne .sdm_b1
	lda #$02
	sta def_ml
	stz def_mh
	rts
.sdm_b1:
	lda #$82
	sta def_ml
	lda #$04
	sta def_mh
	rts

check_key_match:
	lda setok
	beq .diff
	lda SCENE
	cmp ik_sc
	bne .diff
	lda <MAPZP
	cmp ik_mb
	bne .diff
	lda <NBZP
	cmp ik_nbl
	bne .diff
	lda <NBZP+1
	cmp ik_nbh
	bne .diff
	lda <MBZP
	cmp ik_mbl
	bne .diff
	lda <MBZP+1
	cmp ik_mbh
	bne .diff
	lda <FBZP
	cmp ik_fbl
	bne .diff
	lda <FBZP+1
	cmp ik_fbh
	rts
.diff:
	lda #1                  ; clear Z
	rts

capture_room_key:
	lda SCENE
	sta s_sc
	lda <MAPZP
	sta s_mb
	tma #4
	sta s_pb
	lda <PROPZP
	sta s_pl
	lda <PROPZP+1
	sta s_ph
	lda <NBZP
	sta s_nbl
	lda <NBZP+1
	sta s_nbh
	lda <MBZP
	sta s_mbl
	lda <MBZP+1
	sta s_mbh
	lda <FBZP
	sta s_fbl
	lda <FBZP+1
	sta s_fbh
	stz setok
	rts

run_dark_setup_sload:
	lda FRAMES
	and #3
	sta my_hs
	jsr ensure_cold7b
	bcc .go
	rts
.go:
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	lda <VDCREG
	pha
	jsr zp_enter
	jsr ws8_run_cached_setup
	jsr zp_leave
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #6
	pla
	tam #4
	pla
	tam #3

	lda s_sc
	sta ik_sc
	lda s_mb
	sta ik_mb
	tii s_nbl, ik_nbl, 6
	jsr reset_pool_caches
	jsr init_p1_ibats
	lda #1
	sta setok
	stz pend_2f_commit
	jsr sload_prewarm_pool0
.rds_mod4:
	lda FRAMES
.rds_w1:
	cmp FRAMES
	beq .rds_w1
	lda FRAMES
	and #3
	cmp my_hs
	bne .rds_mod4
	rts

init_p1_ibats:
	tma #4
	pha
	lda #BK_COLD
	tam #4
	jsr zp_enter
	lda s_fbh
	and #$07
	asl a
	asl a
	asl a
	asl a
	sta far_vhi_tbl+1
	lda s_fbl
	lsr a
	lsr a
	lsr a
	lsr a
	ora far_vhi_tbl+1
	sta sfb_vhi
	sta cloud_vhi_tbl+1
	clc
	adc #3
	sta seam_p1_vhi
	clc
	adc #3
	sta fq128_vhi_tbl+1
	inc a
	sta far_vhi_tbl+1

	lda #<FAR_IBAT_M4
	sta <zp_p0
	lda #>FAR_IBAT_M4
	sta <zp_p0+1
	stz <zp_p1
	lda #$91
	sta <zp_p1+1
	ldx #15
.fip_blk:
	ldy #0
.fip_lp:
	lda [zp_p0],y
	sta <zp_t0
	iny
	lda [zp_p0],y
	cmp #$27
	bne .fip_flat
	lda <zp_t0
	sec
	sbc #$10
	clc
	adc s_fbl
	sta <zp_t0
	lda s_fbh
	adc #0
	and #$07
	ora #$20
.fip_flat:
	sta [zp_p1],y
	dey
	lda <zp_t0
	sta [zp_p1],y
	iny
	iny
	cpy #64
	bcc .fip_lp
	lda <zp_p0
	clc
	adc #64
	sta <zp_p0
	bcc .fip_s
	inc <zp_p0+1
.fip_s:
	lda <zp_p1
	clc
	adc #64
	sta <zp_p1
	bcc .fip_d
	inc <zp_p1+1
.fip_d:
	dex
	bne .fip_blk

	ldx #0
.cip_row:
	lda CLOUD_ROW_LO,x
	sta <zp_p0
	lda CLOUD_ROW_HI,x
	sta <zp_p0+1
	lda CLOUD_P1_ROW_LO,x
	sta <zp_p1
	lda CLOUD_P1_ROW_HI,x
	sta <zp_p1+1
	ldy #0
.cip_lp:
	lda [zp_p0],y
	sec
	sbc #$40
	clc
	adc s_fbl
	sta [zp_p1],y
	lda s_fbh
	adc #0
	and #$07
	ora #$10
	iny
	sta [zp_p1],y
	iny
	cpy #66
	bcc .cip_lp
	inx
	cpx #6
	bcc .cip_row

	ldx #0
	ldy #0
.sip_lp:
	txa
	clc
	adc #48
	clc
	adc s_fbl
	sta SEAM_IBAT_P1,y
	lda s_fbh
	adc #0
	and #$07
	ora #$30
	sta SEAM_IBAT_P1+1,y
	iny
	iny
	inx
	cpx #33
	bcc .sip_lp

	jsr zp_leave
	pla
	tam #4
	rts

sload_prewarm_pool0:
	tma #4
	pha
	lda <VDCREG
	pha
	jsr latch_live_cam_wants
	stz target_pool
	lda #$02
	sta def_ml
	stz def_mh
	lda #1
	sta was_row_pass
	jsr sync_vis_seam
	jsr set_seam_stage_tp
	jsr dtu_prep_seam_ram
	jsr need_cloud_upload
	bcc .spw_nocloud
	jsr upload_cloud_fast
.spw_nocloud:
	lda seam_staged_now
	beq .spw_noseam
	stz seam_staged_now
	jsr dtu_run_seam_up
.spw_noseam:
	jsr dtu_upload_far_if_needed
	lda #$FF
	sta bat_nc0
	sta bat_nc0+1
	sta bat_nr0
	sta bat_nr0+1
	sta bat_fc0
	sta bat_fc0+1
	stz bat_defer
	stz row0_late
	ldx #7
.spw_cz:
	stz cnt_frames,x
	dex
	bpl .spw_cz
	stz was_row_pass
	lda #2
	sta resuming
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	rts

run_dark_setup:
	jsr run_dark_setup_sload
	lda setok
	beq .fail
	lda FRAMES
.rds_vs:
	cmp FRAMES
	beq .rds_vs
.fail:	rts

sync_vis_seam:
	lda last_nc0
	cmp vis_nc0
	bne .svs_upd
	lda last_nr0
	cmp vis_nr0
	bne .svs_upd
	rts
.svs_upd:
	tma #6
	pha
	lda s_mb
	tam #6
	jsr zp_enter
	lda last_nc0
	sta vis_nc0
	sta <zp_nc0
	lda last_nr0
	sta vis_nr0
	clc
	adc #6
	cmp #32
	bcc .svs_nr6
	lda #31
.svs_nr6:
	jsr set_np0_row
	lda <zp_p0
	sec
	sbc #223
	sta .svs_rd+1
	lda <zp_p0+1
	sbc #0
	sta .svs_rd+2
	stz seam_any_vis
	ldx #223
.svs_lp:
.svs_rd:
	lda $FFFF,x
	and #$7F
	tay
	lda NEAR_HI,y
	bpl .svs_sol
	lda #1
	sta VIS_SEAM - 223,x
	sta seam_any_vis
	bra .svs_nx
.svs_sol:
	cla
	sta VIS_SEAM - 223,x
.svs_nx:
	inx
	bne .svs_lp

	lda n_far_q
	cmp #129
	cla
	rol a
	sta vis_fq128
	lda vis_nr0
	stz <zp_t1
	asl a
	asl a
	asl a
	asl a
	rol <zp_t1
	asl a
	rol <zp_t1
	clc
	adc vis_nr0
	bcc .svs_fm1
	inc <zp_t1
.svs_fm1:
	clc
	adc vis_nc0
	sta <zp_t0
	bcc .svs_fm2
	inc <zp_t1
.svs_fm2:
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	jsr ac_p0_init
	lda <zp_t0
	sta $1A02
	lda <zp_t1
	clc
	adc vis_tbl_vhi
	sta $1A03
	lda #$03
	sta $1A04
	tai $1A00, VIS_FMASK, 14

	jsr zp_leave
	pla
	tam #6
.svs_ok:
	rts

stream_bat_vram:
	sta <zp_tmp
	tma #4
	pha
	tma #3
	pha
	lda #BK_COLD
	tam #4
	lda #$79
	tam #3

	lda last_nc0
	sta <zp_nc0
	jsr nc0_to_bofs
	sta new_b_ofs
	lda last_nr0
	sta <zp_nr0
	lda want_fc0
	sta <zp_fc0

	ldx target_pool
	stz <zp_mvar
	lda bat_nr0,x
	sta <zp_dy              ; old_nr0 ($FF if Pool tp cold)
	bmi .sb_no_old
	lda bat_fc0,x
	cmp <zp_fc0
	bne .sb_set_ob
	inc <zp_mvar            ; same_fc0 = 1
.sb_set_ob:
	lda bat_nc0,x
	jsr nc0_to_bofs
	sta <zp_fsub            ; old_b_ofs
.sb_no_old:

	vsel 2

	lda <zp_tmp
	cmp #7
	beq .sb_top7

	stz <zp_duf
	lda bat_defer
	stz bat_defer
	cmp #1
	bne .sb_f10_go
	inc <zp_duf
.sb_f10_go:
	lda def_ml
	clc
	adc #$C0
	sta <zp_ml
	lda def_mh
	adc #$01
	sta <zp_mh
	lda <zp_nr0
	clc
	adc #7
	cmp #32
	bcc .sb_r7_ok
	lda #31
.sb_r7_ok:
	jsr set_np79_row
	lda #7
	sta <zp_r
	bra .sb_row_lp

.sb_top7:
	stz <zp_duf
	lda def_ml
	sta <zp_ml
	lda def_mh
	sta <zp_mh
	lda <zp_nr0
	jsr set_np79_row
	stz <zp_r

.sb_row_lp:
	lda <zp_nr0
	clc
	adc <zp_r
	cmp #32
	bcc .sb_nt_ok
	lda #31
.sb_nt_ok:
	ora new_b_ofs
	tay                     ; Y = new_b_ofs | min(31, zp_nr0 + zp_r)
	lda $9C00,y
	sta <zp_dx
	cmp #66
	bne .sb_not_sol
	lda <zp_duf
	bne .sb_skip_sol        ; fc0-only update -> solid Near row has 0 Far cells!
	lda <zp_p0
	sta <zp_t2
	lda <zp_p0+1
	sta <zp_t3
	jmp .sb_direct_t23
.sb_skip_sol:
	jmp .sb_next_row

.sb_not_sol:
	lda <zp_r
	cmp #6
	bcc .sb_src_cloud
	beq .sb_src_seam
	sec
	sbc #7
	tax
	lda <zp_fc0
	asl a
	ldx target_pool
	bne .sb_src_fp1
	pha
	lda <zp_r
	sec
	sbc #7
	tax
	pla
	clc
	adc FAR_IBAT_ROW_LO,x
	sta <zp_t2
	lda FAR_IBAT_ROW_HI,x
	adc #0
	sta <zp_t3
	bra .sb_chk_bg
.sb_src_fp1:
	pha
	lda <zp_r
	sec
	sbc #7
	tax
	pla
	clc
	adc FAR_P1_ROW_LO,x
	sta <zp_t2
	lda FAR_P1_ROW_HI,x
	adc #0
	sta <zp_t3
	bra .sb_chk_bg

.sb_src_cloud:
	tax
	lda target_pool
	bne .sb_src_cp1
	lda CLOUD_ROW_LO,x
	sta <zp_t2
	lda CLOUD_ROW_HI,x
	sta <zp_t3
	bra .sb_chk_bg
.sb_src_cp1:
	lda CLOUD_P1_ROW_LO,x
	sta <zp_t2
	lda CLOUD_P1_ROW_HI,x
	sta <zp_t3
	bra .sb_chk_bg

.sb_src_seam:
	lda target_pool
	bne .sb_src_sp1
	lda #<SEAM_IBAT
	sta <zp_t2
	lda #>SEAM_IBAT
	sta <zp_t3
	bra .sb_chk_bg
.sb_src_sp1:
	lda #<SEAM_IBAT_P1
	sta <zp_t2
	lda #>SEAM_IBAT_P1
	sta <zp_t3

.sb_chk_bg:
	lda ROW_NMAX_M4,y       ; 0 iff 100% pure BG row (0 solid Near cells)!
	bne .sb_mixed
	lda <zp_dy              ; old_nr0 ($FF if Pool tp cold)
	bmi .sb_go_dir
	ldx <zp_r
	cpx #7
	bcc .sb_chk_old_bg      ; r = 0..6 (Cloud + Seam): BAT words are static!
	ldx <zp_mvar
	beq .sb_go_dir
.sb_chk_old_bg:
	clc
	adc <zp_r
	cmp #32
	bcc .sb_onr_ok
	lda #31
.sb_onr_ok:
	ora <zp_fsub
	tax
	lda ROW_NMAX_M4,x       ; was old row in Pool tp ALSO 100% pure BG?
	bne .sb_go_dir
	jmp .sb_next_row
.sb_go_dir:
	jmp .sb_direct_t23

.sb_mixed:
	asl a
	sta <zp_t1
	lda ROW_NMIN_M4,y
	asl a
	sta <zp_t0

	lda <zp_dx
	and #$F0
	bne .sb_has_pfx
	lda <zp_t0
	sta <zp_dx
	lda <zp_t2
	sta .sb_b0+1
	lda <zp_t3
	sta .sb_b0+2
.sb_b0:	tii SEAM_IBAT, ROW_BUF, 32
.sb_bg_from32:
	lda <zp_t2
	clc
	adc #32
	sta .sb_b32+1
	lda <zp_t3
	adc #0
	sta .sb_b32+2
	lda .sb_b32+1
	clc
	adc #32
	sta .sb_b64+1
	lda .sb_b32+2
	adc #0
	sta .sb_b64+2
.sb_b32:tii SEAM_IBAT+32, ROW_BUF+32, 32
.sb_b64:tii SEAM_IBAT+64, ROW_BUF+64, 2
	jmp .sb_bg_done

.sb_has_pfx:
	cmp #32
	bcc .sb_pfx16
	beq .sb_pfx32
	lda #48
	sta <zp_dx
	lda <zp_p0
	sta .sb_n48a+1
	clc
	adc #32
	sta .sb_n48b+1
	lda <zp_p0+1
	sta .sb_n48a+2
	adc #0
	sta .sb_n48b+2
.sb_n48a:tii $7000, ROW_BUF, 32
.sb_n48b:tii $7020, ROW_BUF+32, 16
	lda <zp_t2
	clc
	adc #48
	sta .sb_b48+1
	lda <zp_t3
	adc #0
	sta .sb_b48+2
.sb_b48:tii SEAM_IBAT+48, ROW_BUF+48, 18
	bra .sb_bg_done

.sb_pfx16:
	lda #16
	sta <zp_dx
	lda <zp_p0
	sta .sb_n16+1
	lda <zp_p0+1
	sta .sb_n16+2
.sb_n16:tii $7000, ROW_BUF, 16
	lda <zp_t2
	clc
	adc #16
	sta .sb_b16+1
	lda <zp_t3
	adc #0
	sta .sb_b16+2
.sb_b16:tii SEAM_IBAT+16, ROW_BUF+16, 16
	jmp .sb_bg_from32

.sb_pfx32:
	sta <zp_dx
	lda <zp_p0
	sta .sb_n32+1
	lda <zp_p0+1
	sta .sb_n32+2
.sb_n32:tii $7000, ROW_BUF, 32
	jmp .sb_bg_from32
.sb_bg_done:

	ldx <zp_dx
	cpx <zp_t1
	bcs .sb_ov_done

	lda <zp_p0
	sta .sb_nlo+1
	ora #1
	sta .sb_nhi+1
	lda <zp_p0+1
	sta .sb_nlo+2
	sta .sb_nhi+2
.sb_ov_lp:
.sb_nhi:
	lda $7001,x
	bmi .sb_ov_nx
	sta ROW_BUF+1,x
.sb_nlo:
	lda $7000,x
	sta ROW_BUF,x
.sb_ov_nx:
	inx
	inx
	cpx <zp_t1
	bcc .sb_ov_lp

.sb_ov_done:
	lda #<ROW_BUF
	sta <zp_t2
	lda #>ROW_BUF
	sta <zp_t3

.sb_direct_t23:
	lda <zp_t2
	sta .sb_d0+1
	clc
	adc #32
	sta .sb_d1+1
	lda <zp_t3
	sta .sb_d0+2
	adc #0
	sta .sb_d1+2
	lda .sb_d1+1
	clc
	adc #32
	sta .sb_d2+1
	lda .sb_d1+2
	adc #0
	sta .sb_d2+2
.sb_rb_redo:
	lda FRAMES
	sta vbl_chk
	php
	sei
	st0 #0
	lda <zp_ml
	sta $0002
	lda <zp_mh
	sta $0003
	st0 #2
	plp
.sb_d0:	tia ROW_BUF, $0002, 32
.sb_d1:	tia ROW_BUF+32, $0002, 32
.sb_d2:	tia ROW_BUF+64, $0002, 2
	lda FRAMES
	cmp vbl_chk
	bne .sb_rb_redo

.sb_next_row:
	lda <zp_nr0
	clc
	adc <zp_r
	cmp #31
	bcs .sb_nr_stay
	lda <zp_p0
	clc
	adc #$80
	sta <zp_p0
	bcc .sb_nr_stay
	inc <zp_p0+1
.sb_nr_stay:
	lda <zp_ml
	clc
	adc #64
	sta <zp_ml
	bcc .sb_mh_ok
	inc <zp_mh
.sb_mh_ok:
	inc <zp_r
	lda <zp_r
	cmp <zp_tmp
	bcs .sb_done
	jmp .sb_row_lp

.sb_done:
	lda <zp_tmp
	cmp #17
	bcc .sb_exit
	ldx target_pool
	lda <zp_nc0
	sta bat_nc0,x
	lda <zp_nr0
	sta bat_nr0,x
	lda <zp_fc0
	sta bat_fc0,x
.sb_exit:
	pla
	tam #3
	pla
	tam #4
	rts

nc0_to_bofs:
	lsr a
	lsr a
	cmp #8
	bcc .b_ok
	lda #7
.b_ok:	asl a
	asl a
	asl a
	asl a
	asl a
	rts

set_np0_row:
	stz <zp_p0
	lsr a
	ror <zp_p0
	lsr a
	ror <zp_p0
	ora #$C0
	sta <zp_p0+1
	lda <zp_p0
	clc
	adc <zp_nc0
	sta <zp_p0
	bcc .nc
	inc <zp_p0+1
.nc:	rts

set_np79_row:
	stz <zp_p0
	lsr a
	ror <zp_p0
	ora #$70
	sta <zp_p0+1
	lda <zp_nc0
	asl a
	clc
	adc <zp_p0
	sta <zp_p0
	bcc .nc2
	inc <zp_p0+1
.nc2:	rts

hook:
	phy
	lda rok
	beq .latch_only
	lsr pass_done
	bcs .sp_only
	inc PASS
.sp_only:
	jsr sp_engage_xy
	ply
	rts

.latch_only:
	lsr pass_done
	bcs .lo_out
	inc PASS
.lo_out:
	ply
	rts

; ============================================================================
; Entry 1: satbody (interrupts off, right before DVSSR write)
; ============================================================================
satbody:
	cli
	jsr .sb_body
	sei
	rts
.sb_body:
	lda ac_ok
	bne .ac_go
	jmp .done
.ac_go:
	jsr is_target_scene
	bcs .sc_ok
	jmp .off_full
.sc_ok:
	jsr should_standdown
	bcc .sd_ok
	jmp .off
.sd_ok:
	lda rok
	bne .rok_ok
	jmp .sub_or_idle
.rok_ok:
	stz rok
	lda ours
	bne .ours_ok
	jmp .sub_or_idle
.ours_ok:
	stz ours

	lda #1
	sta was_row_pass
	jsr sp_engage_xy
	jsr sat_measure_and_commit
	lda #1
	sta upl
	rts

.sub_or_idle:
	lda eng
	beq .chk_own
	stz was_row_pass
	stz upl
	jsr sp_engage_xy
	jmp apply_active_scroll

.chk_own:
	lda resuming
	cmp #2
	beq .chk_own_byr
	jsr sprest
.chk_own_byr:
	lda own_byr
	beq .done
	jmp restore_byr

.off_full:
	jsr any_full_state
	beq .done
	jmp disengage_leave

.off:
	jsr any_soft_state
	beq .done
	jmp disengage_soft
.done:
	rts

any_full_state:
	lda setok
	ora vram_saved
	ora sfb_saved
	bra any_soft_or
any_soft_state:
	cla
any_soft_or:
	ora eng
	ora hooked
	ora own_byr
	ora pool_dirty
	ora mwr50
	ora pal_on
	rts

sat_measure_and_commit:
	stz pend_2f_commit
	lda pre_comm
	bne apply_active_scroll
	lda row0_fr
	cmp FRAMES
	bne .smc_nat_2f
	jmp commit_hv_sv_now

.smc_nat_2f:
	lda #2
	sta pend_2f_commit
	jmp apply_active_scroll

commit_hv_sv_now:
	lda hv
	sta active_hv
	lda sv
	sta active_sv
	ldy target_pool
	sty active_pool
apply_active_scroll:
	php
	sei
	lda active_hv
	sta BXRV
	ldy active_pool
	lda buf_bylo,y
	clc
	adc active_sv
	sta BYRLO
	sta BYRLO+1
	lda buf_byhi,y
	adc #0
	sta BYRHI
	sta BYRHI+1
	lda #3
	sta own_byr
	plp
	rts

; ============================================================================
; Entry 3: idlework / Entry 4: idlelate / Entry 5: lateup
; ============================================================================
idlework:
	lda ac_ok
	beq .ret
	jsr should_standdown
	bcc .chk_blk
	jsr any_soft_state
	beq .ret
	jmp disengage_soft

.chk_blk:
	lda eng
	beq .no_remwr
	jsr mwr_set50
.no_remwr:
	lda blk_setup
	beq .chk_upl
	stz blk_setup
	jmp run_dark_setup

.chk_upl:
	lda upl
	beq .ret
	stz upl
	jmp do_tile_uploads
.ret:	rts

idlelate:
	bbr1 <SATF, lateup_ret
	lda ac_ok
	beq lateup_ret
	jsr should_standdown
	bcs lateup_ret
	lda upl
	beq .il_sync_only
	stz upl
	jmp do_tile_uploads
.il_sync_only:
	lda eng
	beq lateup_ret
.il_wsat:
	bbs1 <SATF, .il_wsat
	rts

lateup:
	lda ac_ok
	beq lateup_ret
	jsr should_standdown
	bcs lateup_ret
	lda resuming
	cmp #2
	beq lateup_ret
	lda upl
	beq lateup_ret
	stz upl
	jmp do_tile_uploads
lateup_ret:
	rts

; ============================================================================
; Unified Hidden-Pool Uploader + Drift-Free Hardware 1F/2F Frame Sync
; ============================================================================
row_prep_and_pad:
	phx
	phy
	tma #4
	pha
	lda <VDCREG
	pha
	jsr sync_vis_seam
	inc cnt_frames
	bne .rpp_cf
	inc cnt_frames+1
.rpp_cf:
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	ply
	plx
	rts

dtu_blast_top7:
	lda bat_defer
	cmp #2
	bne .dbt_x
	jsr zp_enter
	lda #7
	jsr stream_bat_vram
	jsr zp_leave
.dbt_x:	rts

dtu_blast_far10:
	lda bat_defer
	beq .dbf_x
	jsr zp_enter
	lda #17
	jsr stream_bat_vram
	jsr zp_leave
.dbf_x:	rts

dtu_prep_seam_ram:
	lda seam_staged_now
	beq .psr_x
	lda want_seam_dy
	beq .psr_x
	jsr zp_enter
	jsr ac_p0_init
	lda #COLD_SEAM_PREP
	jsr call_cold
	jsr zp_leave
.psr_x:	rts

dtu_upload_cloud_seam:
	jsr need_cloud_upload
	bcc .ucs_seam
	jsr upload_cloud_fast
.ucs_seam:
	lda seam_staged_now
	beq .ucs_done
	jsr dtu_prep_seam_ram
	stz seam_staged_now
	jmp dtu_run_seam_up
.ucs_done:
	rts

dtu_upload_far_if_needed:
	jsr need_far_upload
	bcc .ufn_done
	lda want_far_st
	jmp upload_far_from_ay
.ufn_done:
	rts

; C=1 if Seam pool X (0 or 1) needs upload; preserves X
need_seam_pool_x:
	lda seam_any_vis
	beq .ns_no
	lda cur_seam_ok,x
	beq .ns_yes
	lda last_nc0
	cmp cur_seam_nc0,x
	bne .ns_yes
	lda last_nr0
	cmp cur_seam_nr0,x
	bne .ns_yes
	lda want_seam_dy
	cmp cur_seam_dy,x
	bne .ns_yes
	lda want_seam_fx
	cmp cur_seam_fx,x
	bne .ns_yes
	lda want_seam_dy
	beq .ns_no
	lda want_seam_c5
	cmp cur_seam_c5,x
	beq .ns_no
.ns_yes:
	sec
	rts
.ns_no:
	clc
	rts

set_seam_stage_tp:
	stz seam_staged_now
	ldx target_pool
	jsr need_seam_pool_x
	bcc .ss_done
	lda #1
	sta seam_staged_now
.ss_done:
	rts

; C=1 if Cloud pool X (0 or 1) needs upload; preserves X
need_cloud_upload:
	ldx target_pool
need_cloud_pool_x:
	lda n_cloud_q
	beq .ncu_no
	lda want_cloud_st
	cmp cur_cloud_st,x
	bne .ncu_chk_any
	ldy #5
	cpx #0
	beq .ncu_go
	ldy #11
.ncu_go:
	phx
	ldx #5
.ncu_lp:
	lda VIS_CMASK,x
	eor LOADED_CMASK,y
	and VIS_CMASK,x
	bne .ncu_yes_plx
	dey
	dex
	bpl .ncu_lp
	plx
.ncu_no:
	clc
	rts
.ncu_yes_plx:
	plx
	sec
	rts
.ncu_chk_any:
	phx
	ldx #5
.ncu_any:
	lda VIS_CMASK,x
	bne .ncu_yes_plx
	dex
	bpl .ncu_any
	plx
	clc
	rts

dtu_run_seam_up:
	jsr zp_enter
	lda #COLD_SEAM_UP
	jsr call_cold
	jsr zp_leave
	ldx target_pool
	lda #1
	sta cur_seam_ok,x
	sta pool_dirty
	lda want_seam_c5
	sta cur_seam_c5,x
	lda want_seam_dy
	sta cur_seam_dy,x
	lda want_seam_fx
	sta cur_seam_fx,x
	lda vis_nc0
	sta cur_seam_nc0,x
	lda vis_nr0
	sta cur_seam_nr0,x
	inc cnt_seam_up
	bne .x
	inc cnt_seam_up+1
.x:	rts

; C=1 if Far pool X (0 or 1) needs upload; need_far_upload tests target_pool
need_far_upload:
	ldx target_pool
need_far_pool_x:
	lda want_far_st
	cmp cur_far_st,x
	bne .nfu_chk_any
	txa
	asl a
	asl a
	asl a
	ora #7
	tay
	phx
	ldx #7
.nfu_lp:
	lda VIS_FMASK,x
	eor LOADED_FMASK,y
	and VIS_FMASK,x
	bne .nfu_yes_plx
	dey
	dex
	bpl .nfu_lp
	plx
	lda vis_fq128
	beq .nfu_no
	lda loaded_fq128,x
	beq .nfu_yes
.nfu_no:
	clc
	rts
.nfu_yes_plx:
	plx
.nfu_yes:
	sec
	rts
.nfu_chk_any:
	phx
	ldx #7
.nfu_any:
	lda VIS_FMASK,x
	bne .nfu_yes_plx
	dex
	bpl .nfu_any
	plx
	lda vis_fq128
	beq .nfu_no
	sec
	rts

do_tile_uploads:
	tma #4
	pha
	lda <VDCREG
	pha

	lda was_row_pass
	bne .dtu_has_rp
	jmp .up_out_clean
.dtu_has_rp:
	lda FRAMES
	sta u_vblf

	lda resuming
	beq .dtu_normal
	cmp #1
	bne .dtu_res2
	lda #1
	sta pool_dirty
	stz bat_defer
	jsr dtu_upload_cloud_seam
	jsr dtu_upload_far_if_needed
	lda #2
	sta resuming
	jmp .up_out_clean
.dtu_res2:
	lda #1
	sta pool_dirty
	jsr dtu_upload_cloud_seam
	jsr dtu_upload_far_if_needed
	jsr wait_next_frame
	jsr should_standdown
	bcc .res2_go
	jmp .up_out_clean
.res2_go:
	jsr dtu_blast_top7
	jsr dtu_blast_far10
	jsr mwr_set50
	jsr sync_pal3
	jsr commit_hv_sv_now
	jsr sp_engage_xy
	lda #1
	sta eng
	stz resuming
	lda #16
	sta ROWCNT
	jmp .up_out_clean

.dtu_normal:
	lda pend_2f_commit
	beq .dtu_1f_entry

	jsr dtu_blast_top7
	jsr dtu_upload_cloud_seam
	jsr dtu_blast_far10
	jsr dtu_upload_far_if_needed
.dtu_2f_wf1:
	lda row0_fr
	cmp FRAMES
	beq .dtu_2f_wf1
.dtu_2f_ws0:
	lda SPLITN
	beq .dtu_2f_ws0
	jsr commit_hv_sv_now
	stz pend_2f_commit
	lda row0_fr
	inc a
.dtu_2f_wf2:
	cmp FRAMES
	beq .dtu_2f_wf2
	jmp .up_out_clean

.dtu_1f_entry:
	stz spilled_to_f1
	jsr dtu_blast_top7
	jsr dtu_upload_cloud_seam
	jsr dtu_blast_far10
	jsr dtu_upload_far_if_needed

.dtu_1f_chk_sp:
	tst #$18, LOCKB
	beq .dtu_lk_ok
	jmp .up_out_clean
.dtu_lk_ok:
	ldx cnt_frames+1
	bne .dtu_chk_vbl
	ldx cnt_frames
	cpx #8
	bcs .dtu_chk_vbl
	jmp .up_out_clean
.dtu_chk_vbl:
	lda FRAMES
	cmp row0_fr
	bne .dtu_spilled

	; Finished before VBlank (FRAMES == u_vblf):
	lda row0_late
	stz row0_late
	ldx cam_dx
	bne .dtu_mov_ok
	ldx cam_dy
	beq .dtu_sp_s0
.dtu_mov_ok:
	ldx SPLITN
	beq .dtu_sp_s0
	cpx #1
	bne .dtu_s2_chk
.dtu_w_s2:
	ldx FRAMES
	cpx u_vblf
	bne .dtu_sp_s0
	ldx SPLITN
	cpx #1
	beq .dtu_w_s2
	bra .dtu_pw_bat
.dtu_s2_chk:
	pha
	jsr rdtim
	sta hs_base
	lda tr0m
	sec
	sbc hs_base
	bcs .dtu_el_ok
	adc #116
.dtu_el_ok:
	sta hs_base
	pla
	clc
	adc hs_base
	bcs .up_out_clean
	cmp #64
	bcs .up_out_clean
.dtu_pw_bat:
	lda #1
.dtu_do_pw:
	jsr dtu_run_pred_mode
	bra .up_out_clean

.dtu_spilled:
	inc spilled_to_f1
	lsr pre_comm
	bcs .dtu_sp_pre
	ldx SPLITN
	bne .dtu_sp_nz
	pha
	bra .dtu_f1_all
.dtu_sp_s0:
	bra .up_out_clean
.dtu_sp_pre:
	ldx SPLITN
	beq .dtu_sp_pre
.dtu_sp_nz:
	pha
	jsr rdtim
	sta hs_base
	lda ref_tr0
	sec
	sbc hs_base
	bcs .dtu_f1_ok
	adc #116
.dtu_f1_ok:
	cmp #54
	bcc .dtu_f1_all
	cmp #76
	bcs .dtu_f1_skip
	lda #1
	bra .dtu_f1_go
.dtu_f1_all:
	cla
.dtu_f1_go:
	jsr dtu_run_pred_mode
.dtu_f1_skip:
	pla
.dtu_1f_wsync:
	cmp FRAMES
	beq .dtu_1f_wsync

.up_out_clean:
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	rts

rdtim:
	lda TIMER
	and #$7F
	cmp #116
	bcc .ok
	cla
.ok:	rts

dtu_run_pred_mode:
	pha
	lda #$09
	jsr call_cold
	jsr sync_vis_seam
	jsr dtu_blast_top7
	jsr dtu_blast_far10
	pla
	bne .drp_done
	jsr dtu_upload_far_if_needed
.drp_done:
	stz bat_defer
	lda active_pool
	sta target_pool
	lda active_sv
	sta sv
	rts

calc_bat_defer_tp:
	stz bat_defer
	ldx target_pool
	lda last_nc0
	cmp bat_nc0,x
	bne .cbd_d2
	lda last_nr0
	cmp bat_nr0,x
	bne .cbd_d2
	lda want_fc0
	cmp bat_fc0,x
	beq .cbd_x
	inc bat_defer
	rts
.cbd_d2:
	lda #2
	sta bat_defer
.cbd_x:	rts

pred_finish_bat:
	jsr calc_bat_defer_tp
	jmp set_def_m_tp

upload_cloud_fast:
	lda n_cloud_q
	bne .ucf_go
	rts
.ucf_go:
	lda #$40
	tam #4

	ldx target_pool
	lda cloud_vhi_tbl,x
	sta uff_vhi
	lda #0
	cpx #0
	beq .ucf_mo
	lda #6
.ucf_mo:
	sta uff_mofs

	lda want_cloud_st
	cmp cur_cloud_st,x
	beq .ucf_keep_ld
	lda uff_mofs
	clc
	adc #5
	tax
	ldy #5
.ucf_clr_ld:
	stz LOADED_CMASK,x
	dex
	dey
	bpl .ucf_clr_ld
.ucf_keep_ld:
	lda want_cloud_st
	asl a
	clc
	adc want_cloud_st
	asl a
	sta uff_bhi
	lda #$02
	adc #0
	sta uc_bmd
	jsr ac_p0_init
	vsel 2
	lda FRAMES
	sta vbl_chk
	stz smc_th_tmp

	ldy #0
.ucf_byte_lp:
	tya
	clc
	adc uff_mofs
	tax
	lda VIS_CMASK,y
	eor LOADED_CMASK,x
	and VIS_CMASK,y
	bne .ucf_has_bits
	stz smc_th_tmp
	jmp .ucf_next_byte

.ucf_has_bits:
	sta hs_base
	cmp #$FF
	beq .ucf_is_ff
	jmp .ucf_start_bits
.ucf_is_ff:
	lda smc_th_tmp
	bne .ucf_fb_go
	stz $1A02
	tya
	clc
	adc uff_bhi
	sta $1A03
	lda uc_bmd
	adc #0
	sta $1A04
	stz uc_p0_m
	tya
	lsr a
	bcc .ucf_fb_ev
	pha
	lda #$80
	sta uc_p0_m
	pla
.ucf_fb_ev:
	clc
	adc uff_vhi
	sta uc_p0_h
	jsr uff_set_mawr
.ucf_fb_go:
	ldx #4
.ucf_fb_lp:
	tia $8000, $0002, 32
	tia $8000, $0002, 32
	dex
	bne .ucf_fb_lp
	lda FRAMES
	cmp vbl_chk
	bne .ucf_fb_ab
	jmp .ucf_store_ld
.ucf_fb_ab:
	stz smc_th_tmp
	lda #$FF
	sta hs_base

.ucf_start_bits:
	ldx #0
.ucf_bit_lp:
	lsr hs_base
	bcs .ucf_do_q
	stz smc_th_tmp
	lda hs_base
	bne .ucf_skip_q
	jmp .ucf_byte_done
.ucf_skip_q:
	inx
	bra .ucf_bit_lp

.ucf_do_q:
.ucf_redo_q:
	lda FRAMES
	cmp vbl_chk
	beq .ucf_v_ok
	sta vbl_chk
	stz smc_th_tmp
.ucf_v_ok:
	lda smc_th_tmp
	bne .ucf_ptr_ok
	txa
	asl a
	asl a
	asl a
	asl a
	sta uc_p0_m
	tya
	lsr a
	bcc .ucf_even_y
	pha
	lda uc_p0_m
	ora #$80
	sta uc_p0_m
	pla
.ucf_even_y:
	clc
	adc uff_vhi
	sta uc_p0_h
	lda PAIR_VLO,x
	sta $1A02
	tya
	clc
	adc uff_bhi
	sta $1A03
	lda uc_bmd
	adc #0
	sta $1A04
	jsr uff_set_mawr
.ucf_ptr_ok:
	tia $8000, $0002, 32
	lda FRAMES
	cmp vbl_chk
	beq .ucf_q_ok
	stz smc_th_tmp
	bra .ucf_redo_q

.ucf_q_ok:
	inx
	cpx #8
	bcs .ucf_store_ld
	jmp .ucf_bit_lp

.ucf_byte_done:
	stz smc_th_tmp
.ucf_store_ld:
	tya
	clc
	adc uff_mofs
	tax
	lda VIS_CMASK,y
	ora LOADED_CMASK,x
	sta LOADED_CMASK,x
.ucf_next_byte:
	iny
	cpy #6
	bcs .ucf_end
	jmp .ucf_byte_lp

.ucf_end:
	ldx target_pool
	lda want_cloud_st
	sta cur_cloud_st,x
	lda #1
	sta pool_dirty
	inc cnt_cloud_up
	bne .ucf_ret
	inc cnt_cloud_up+1
.ucf_ret:
	rts

PAIR_VLO:
	.db $00,$20,$40,$60,$80,$A0,$C0,$E0
PAIR_SLO:
	.db $00,$40,$80,$C0,$00,$40,$80,$C0
PAIR_SHI:
	.db 0,0,0,0, 1,1,1,1

upload_far_from_ay:
	sta far_pend_st
	ldx target_pool
	lda far_vhi_tbl,x
	sta uff_vhi
	txa
	asl a
	asl a
	asl a
	sta uff_mofs
	lda far_pend_st
	cmp cur_far_st,x
	beq .uff_keep_ld
	stz loaded_fq128,x
	lda uff_mofs
	ora #7
	tax
	ldy #7
.uff_clr_ld:
	stz LOADED_FMASK,x
	dex
	dey
	bpl .uff_clr_ld
.uff_keep_ld:
	lda far_pend_st
	lsr a
	clc
	adc #BK_FAR_BASE
	tam #4

	lda far_pend_st
	and #1
	bne .uff_odd
	lda #$80
	bra .uff_pg
.uff_odd:
	lda #$90
.uff_pg:
	sta uff_bhi

	vsel 2
	lda FRAMES
	sta vbl_chk
	stz smc_th_tmp

	ldy #0
.uff_byte_lp:
	tya
	ora uff_mofs
	tax
	lda VIS_FMASK,y
	eor LOADED_FMASK,x
	and VIS_FMASK,y
	bne .uff_has_bits
	stz smc_th_tmp
	jmp .uff_next_byte

.uff_has_bits:
	sta hs_base
	tya
	clc
	adc uff_vhi
	sta uc_p0_h
	tya
	asl a
	clc
	adc uff_bhi
	sta uc_bmd
	lda hs_base
	cmp #$FF
	bne .uff_start_bits

.uff_is_ff:
	stz .uff_ff_t0+1
	lda #$20
	sta .uff_ff_t1+1
	lda uc_bmd
	sta .uff_ff_t0+2
	sta .uff_ff_t1+2
	ldx #0
.uff_ff_chk:
	lda FRAMES
	cmp vbl_chk
	beq .uff_ff_vok
	sta vbl_chk
	stz smc_th_tmp
.uff_ff_vok:
	lda smc_th_tmp
	bne .uff_ff_go
	lda PAIR_VLO,x
	sta uc_p0_m
	jsr uff_set_mawr
.uff_ff_go:
.uff_ff_t0:
	tia $8000, $0002, 32
.uff_ff_t1:
	tia $8020, $0002, 32
	lda FRAMES
	cmp vbl_chk
	beq .uff_ff_ok
	stz smc_th_tmp
	bra .uff_ff_chk
.uff_ff_ok:
	lda .uff_ff_t0+1
	clc
	adc #$40
	sta .uff_ff_t0+1
	ora #$20
	sta .uff_ff_t1+1
	bcc .uff_ff_nc
	inc .uff_ff_t0+2
	inc .uff_ff_t1+2
.uff_ff_nc:
	inx
	cpx #8
	bcc .uff_ff_chk
	jmp .uff_store_ld

.uff_start_bits:
	ldx #0
.uff_bit_lp:
	lsr hs_base
	bcs .uff_do_pair
	stz smc_th_tmp
	lda hs_base
	bne .uff_skip_b
	jmp .uff_byte_done
.uff_skip_b:
	inx
	bra .uff_bit_lp

.uff_do_pair:
	lda PAIR_VLO,x
	sta uc_p0_m
	lda uc_bmd
	clc
	adc PAIR_SHI,x
	sta .uff_t0a+2
	sta .uff_t1a+2
	lda PAIR_SLO,x
	sta .uff_t0a+1
	ora #$20
	sta .uff_t1a+1

.uff_redo_pair:
	lda FRAMES
	cmp vbl_chk
	beq .uff_v_ok
	sta vbl_chk
	stz smc_th_tmp
.uff_v_ok:
	lda smc_th_tmp
	bne .uff_mw_ok
	jsr uff_set_mawr
.uff_mw_ok:
.uff_t0a:
	tia $8000, $0002, 32
.uff_t1a:
	tia $8020, $0002, 32
	lda FRAMES
	cmp vbl_chk
	beq .uff_pair_ok

.uff_ab_ns:
	stz smc_th_tmp
	bra .uff_redo_pair

.uff_pair_ok:
	inx
	cpx #8
	bcs .uff_store_ld
	jmp .uff_bit_lp

.uff_byte_done:
	stz smc_th_tmp
.uff_store_ld:
	tya
	ora uff_mofs
	tax
	lda VIS_FMASK,y
	ora LOADED_FMASK,x
	sta LOADED_FMASK,x

.uff_next_byte:
	iny
	cpy #8
	bcs .uff_pages_done
	jmp .uff_byte_lp

.uff_pages_done:
	ldx target_pool
	lda vis_fq128
	beq .uff_no_128
	lda loaded_fq128,x
	bne .uff_no_128
	lda n_far_q
	cmp #129
	bcc .uff_no_128
	lda #1
	sta loaded_fq128,x
	lda fq128_vhi_tbl,x
	sta uc_p0_h
	lda #$40
	tam #4
	jsr ac_p0_init
.uff_redo_128:
	lda FRAMES
	sta vbl_chk
	lda far_pend_st
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02
	lda far_pend_st
	lsr a
	lsr a
	lsr a
	ora #$4C
	sta $1A03
	lda #$01
	sta $1A04
	php
	sei
	st0 #0
	st1 #$F0
	lda uc_p0_h
	sta $0003
	st0 #2
	plp
	nop
	php
	sei
	tia $8000, $0002, 16
	plp
	nop
	php
	sei
	tia $8000, $0002, 16
	plp
	lda FRAMES
	cmp vbl_chk
	bne .uff_redo_128
.uff_no_128:

	ldx target_pool
	lda far_pend_st
	sta cur_far_st,x
	lda #1
	sta pool_dirty
	inc cnt_far_up
	bne .uff_ok
	inc cnt_far_up+1
.uff_ok:
	rts

uff_set_mawr:
	php
	sei
	st0 #0
	lda uc_p0_m
	sta $0002
	lda uc_p0_h
	sta $0003
	st0 #2
	plp
	lda #1
	sta smc_th_tmp
	rts

set_seam_mawr_y:
	lda target_pool
	bne .ssm_p1
	php
	sei
	st0 #0
	lda SEAM_VADDR_LO,y
	sta $0002
	lda SEAM_VADDR_HI,y
	sta $0003
	st0 #2
	plp
	rts
.ssm_p1:
	tya
	asl a
	asl a
	asl a
	asl a
	sta uc_p0_m
	tya
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc seam_p1_vhi
	sta uc_p0_h
	php
	sei
	st0 #0
	lda uc_p0_m
	sta $0002
	lda uc_p0_h
	sta $0003
	st0 #2
	plp
	rts

cold_emit_cmask:
	ldx #7
.cecm_z:
	stz VIS_CMASK,x
	dex
	bpl .cecm_z
	stz <zp_r
	stz <zp_k
.cecm_r:
	lda <zp_nr0
	clc
	adc <zp_r
	tax
	ora <zp_t3
	tay
	lda $DC00,y
	cmp #66
	beq .cecm_rnx
	txa
	stz .cecm_nrd+1
	lsr a
	ror .cecm_nrd+1
	lsr a
	ror .cecm_nrd+1
	ora #$80
	sta .cecm_nrd+2
	lda .cecm_nrd+1
	clc
	adc <zp_nc0
	sta .cecm_nrd+1
	bcc .cecm_np
	inc .cecm_nrd+2
.cecm_np:
	ldy #32
.cecm_bc:
.cecm_nrd:
	lda $8000,y
	and #$7F
	tax
	lda NEAR_HI,x
	bpl .cecm_bcnx
	tya
	clc
	adc <zp_k
	tax
	phy
	ldy c_mid_map+256,x
	lda c_mid_map,x
	ora VIS_CMASK,y
	sta VIS_CMASK,y
	ply
.cecm_bcnx:
	dey
	bpl .cecm_bc
.cecm_rnx:
	lda <zp_k
	clc
	adc #33
	sta <zp_k
	inc <zp_r
	lda <zp_r
	cmp #6
	bcc .cecm_r
	tia VIS_CMASK, $1A00, 8
	rts

ws8_sig_g:      .db "XYG8"
ws8_sig_s:      .db "XY4S"
ws8_blk_lo:     .db <NEAR_HI, $80, 0, 0, 0
ws8_blk_hi:     .db >NEAR_HI, $8F, $9B, $9C, $70
ws8_blk_cnt:    .db 8, 8, 8, 8, 128

ws8_tag_card:
	jsr ac_p0_init
	stx $1A02
	lda #$F2
	sta $1A03
	lda #$01
	sta $1A04
	rts

ws8_card3_p79:
	sta ws8_dir
	jsr ac_p0_init
	stz $1A02
	sty $1A03
	lda #$03
	sta $1A04
	lda #$79
	tam #3
	rts

ws8_build_gtag:
	tii ws8_sig_g, stock_row_buf, 4
	lda s_mb
	sta stock_row_buf+4
	tii s_mbl, stock_row_buf+5, 7
	lda #$69
	tam #4
	tii $8000, stock_row_buf+12, 2
	lda #$79
	tam #3
	tii $6000, stock_row_buf+14, 2
	rts

ws8_build_stag:
	tii ws8_sig_s, stock_row_buf, 4
	tii s_sc, stock_row_buf+4, 11
	stz stock_row_buf+15
	rts

ws8_chk_tag:
	phy
	jsr ws8_tag_card
	tai $1A00, stock_row_buf+16, 16
	ply
.lp:	lda stock_row_buf,y
	cmp stock_row_buf+16,y
	bne .no
	dey
	bpl .lp
	lda #0
	rts
.no:	lda #1
	rts

ws8_wr_tag:
	jsr ws8_tag_card
	tia stock_row_buf, $1A00, 16
	rts

ws8_xfer:
	lda <zp_p0
	sta .wx_tia+1
	sta .wx_tai+3
	lda <zp_p0+1
	sta .wx_tia+2
	sta .wx_tai+4
.wx_lp:
	lda ws8_dir
	bne .wx_rd
.wx_tia:
	tia $0000, $1A00, 32
	bra .wx_adv
.wx_rd:
.wx_tai:
	tai $1A00, $0000, 32
.wx_adv:
	lda .wx_tia+1
	clc
	adc #32
	sta .wx_tia+1
	sta .wx_tai+3
	bcc .wx_nc
	inc .wx_tia+2
	inc .wx_tai+4
.wx_nc:
	dex
	bne .wx_lp
	rts

ws8_copy_seam:
	ldy #$F0
	jsr ws8_card3_p79
	stz <zp_p0
	lda #$60
	sta <zp_p0+1
	ldx #128
	jmp ws8_xfer

ws8_copy_snap:
	ldy ws8_snap_hi
	jsr ws8_card3_p79
	lda #BK_COLD
	tam #4
	ldy #0
.wcs_lp:
	lda ws8_blk_lo,y
	sta <zp_p0
	lda ws8_blk_hi,y
	sta <zp_p0+1
	ldx ws8_blk_cnt,y
	phy
	jsr ws8_xfer
	ply
	iny
	cpy #5
	bcc .wcs_lp
	rts

ws8_run_cached_setup:
	ldx #$A4
	ldy #$20
	lda s_sc
	cmp #SC_SLOPE46
	bne .w8_sc47
	lda #$80
	bra .w8_s1
.w8_sc47:
	lda #$B8
	ldx #$DC
	ldy #$40
.w8_s1:
	sta vis_tbl_vhi
	stx ws8_snap_hi
	sty ws8_tag_lo

	lda n_cloud_q
	beq .w8_gmiss
	jsr ws8_build_gtag
	ldx #0
	ldy #13
	jsr ws8_chk_tag
	bne .w8_gmiss

	lda #1
	sta sfb_saved
	lda stock_row_buf+14
	cmp stock_row_buf+30
	bne .w8_rseam
	lda stock_row_buf+15
	cmp stock_row_buf+31
	beq .w8_seam_ok
.w8_rseam:
	lda #1
	jsr ws8_copy_seam
.w8_seam_ok:
	jsr ws8_build_stag
	ldx ws8_tag_lo
	ldy #14
	jsr ws8_chk_tag
	bne .w8_smiss

	lda vram_saved
	bne .w8_vok
	lda #2
	sta ws8_mode
	lda #COLD_SETUP
	jsr call_cold
.w8_vok:
	lda #1
	jsr ws8_copy_snap
	inc cnt_cache_hit
	bne .w8_ret
	inc cnt_cache_hit+1
.w8_ret:
	rts

.w8_gmiss:
	stz ws8_mode
	lda #COLD_SETUP
	jsr call_cold
	cla
	jsr ws8_copy_seam
	jsr ws8_build_gtag
	ldx #0
	jsr ws8_wr_tag
	bra .w8_save_slot

.w8_smiss:
	lda #1
	sta ws8_mode
	lda #COLD_SETUP
	jsr call_cold
.w8_save_slot:
	cla
	jsr ws8_copy_snap
	jsr ws8_build_stag
	ldx ws8_tag_lo
	jmp ws8_wr_tag

; ============================================================================
; Hot-Bank Resident Lookup & Staging Buffers ($7A)
; ============================================================================
NEAR_HI:        .ds 128     ; 128-entry Near BAT high byte LUT ($80 if BG)
CLOUD_IBAT:     .ds 396
VIS_SEAM:       .ds 33      ; 1 if bc on br=6 uncovered this pass (+ 32-B restore scratch)
VIS_FMASK:      .ds 8       ; 64-bit visible Far pair mask for current (nc0, nr0)
VIS_CMASK:      .ds 8       ; 48-bit visible Cloud quad mask (+ 2-B pad) for current (nc0, nr0)
LOADED_FMASK:   .ds 16
LOADED_CMASK:   .ds 12
stock_row_buf   = VIS_SEAM  ; 66-B disengage-only buffer aliased over VIS_SEAM..LOADED_CMASK (77 B)

bank0_end:
	.if (* > $C000)
	.fail "bank0_end overflowed $C000"
	.endif

	.bank 1
	.org $C000

	jmp cold_setup          ; $00 COLD_SETUP
	jmp cold_seam_prep      ; $03 COLD_SEAM_PREP
	jmp cold_seam_upload    ; $06 COLD_SEAM_UP
	jmp cold_pred_step      ; $09 COLD_PRED_STEP
	.db "ILB32XYB"

; BG1 -> BG3 pixel remap table for Cloud row 5 ({0->0, 3->9, 6->10, 7->11, 8->12, 9->13})
c5_pal_remap:
	.db 0, 0, 0, 9, 0, 0, 10, 11, 12, 13, 0, 0, 0, 0, 0, 0

dx_to_xsh:
	.db 0, 6, 4, 2          ; dx_idx = 0..3 (dx=0,2,4,6) -> horizontal shift of (L, R)

cold_setup:
	lda #$FF
	sta c_cur_c5_st

	lda vram_saved
	bne .skip_vsave
	stz $1A02
	lda #$40
	sta $1A03
	lda #$01
	sta $1A04
	stz <zp_t0              ; MARR lo = $00
	lda #$74
	sta <zp_t1              ; MARR hi = $74
	ldx #50
.vs_lp:
	jsr cold_read_vram_tile
	tia c_tbuf0, $1A00, 32
	jsr cold_adv_vram_ptr
	dex
	bne .vs_lp

	lda #1
	sta vram_saved
.skip_vsave:
	lda ws8_mode
	beq .s1b_do
	cmp #2
	bne .skip_s1b
	rts
.s1b_do:

	lda s_mbl
	sta <zp_t0
	lda s_mbh
	and #$07
	sta <zp_t1
	jsr cold_tile_to_vaddr
	stz <zp_k
.mid_rd_lp:
	jsr cold_read_vram_tile
	lda <zp_k
	ldy #$50
	jsr cold_set_card_15k
	tia c_tbuf0, $1A00, 32
	jsr cold_remap_mid_tile
	lda <zp_k
	ldy #$58
	jsr cold_set_card_15k
	tia c_tbuf1, $1A00, 32
	jsr cold_adv_vram_ptr
	inc <zp_k
	lda <zp_k
	cmp #64
	bcc .mid_rd_lp

	lda sfb_saved
	bne .skip_sfb_save
	lda s_fbl
	sta <zp_t0
	lda s_fbh
	and #$07
	sta <zp_t1
	jsr cold_tile_to_vaddr
	stz $1A02
	lda #$D0
	sta $1A03
	lda #$01
	sta $1A04
	stz <zp_k
.far_rd_lp:
	jsr cold_read_vram_tile
	tia c_tbuf0, $1A00, 32
	jsr cold_adv_vram_ptr
	inc <zp_k
	lda <zp_k
	cmp #240
	bcc .far_rd_lp
	lda #1
	sta sfb_saved
.skip_sfb_save:
.skip_s1b:

	; --- S2A: Map s_pb ($83) to MPR4 -> build NEAR_LO/HI & 128 Far quads ---
	lda s_pb
	tam #4
	lda s_pl
	sta <zp_p0
	lda s_ph
	sta <zp_p0+1
	cly
.nb_lp:
	lda [zp_p0],y
	bmi .nb_bg
	tya
	clc
	adc s_nbl
	lda s_nbh
	adc #0
	and #$07
	sta NEAR_HI,y
	bra .nb_nx
.nb_bg:
	lda #$80
	sta NEAR_HI,y
.nb_nx:
	iny
	cpy #128
	bcc .nb_lp

	lda ws8_mode
	beq .s2a_far
	jmp .s2b_go
.s2a_far:

	lda #<FAR6_PTR
	sta <zp_p0
	lda #>FAR6_PTR
	sta <zp_p0+1
	lda #<c_far_map
	sta <zp_p1
	lda #>c_far_map
	sta <zp_p1+1
	ldx #10
	jsr cold_tii32_n

	stz n_far_q
	stz <zp_r               ; r_idx = 0..9
.fq_row:
	lda <zp_r
	asl a
	asl a
	asl a
	asl a
	asl a
	sta <zp_t0              ; r_idx * 32 (offset in c_far_map, <= 288 -> 2B!)
	; Compute 16-bit row pointers zp_p0 = c_far_map + r_idx*32, zp_p1 = c_far_map + min(9, r_idx+1)*32
	lda <zp_r
	jsr cold_far_row_ptr
	stx <zp_p0
	sta <zp_p0+1
	lda <zp_r
	cmp #9
	bcc .fq_rn
	lda #8
.fq_rn:	inc a
	jsr cold_far_row_ptr
	stx <zp_p1
	sta <zp_p1+1

	stz <zp_c
.fq_col:
	ldy <zp_c
	lda [zp_p0],y
	sta c_qkey+0
	lda [zp_p1],y
	sta c_qkey+2
	iny
	tya
	and #$0F
	tay
	lda [zp_p0],y
	sta c_qkey+1
	lda [zp_p1],y
	sta c_qkey+3

	lda c_qkey+0
	cmp #81
	bcc .fq_find
	cmp #111
	bcs .fq_find
	cmp c_qkey+1
	bne .fq_find
	cmp c_qkey+2
	bne .fq_find
	cmp c_qkey+3
	bne .fq_find
	jsr cold_is_far_uniform
	bcs .fq_find

	lda c_qkey+0
	clc
	adc s_fbl
	sta <zp_t2
	lda s_fbh
	adc #0
	and #$07
	ora #$20
	sta <zp_t3
	jsr cold_store_far_exp
	bra .fq_nx

.fq_find:
	ldx #0
.fq_srch:
	cpx n_far_q
	bcs .fq_new
	lda FQ_TL,x
	cmp c_qkey+0
	bne .fq_snx
	lda FQ_TR,x
	cmp c_qkey+1
	bne .fq_snx
	lda FQ_BL,x
	cmp c_qkey+2
	bne .fq_snx
	lda FQ_BR,x
	cmp c_qkey+3
	beq .fq_got
.fq_snx:
	inx
	bra .fq_srch

.fq_new:
	ldx n_far_q
	cpx #129
	bcc .fq_add
	ldx #128
	bra .fq_got
.fq_add:
	lda c_qkey+0
	sta FQ_TL,x
	lda c_qkey+1
	sta FQ_TR,x
	lda c_qkey+2
	sta FQ_BL,x
	lda c_qkey+3
	sta FQ_BR,x
	inc n_far_q

.fq_got:
	cpx #128
	bcc .fq_p0_127
	lda #$7F
	bra .fq_set_lo
.fq_p0_127:
	txa
	ora #$80
.fq_set_lo:
	sta <zp_t2
	lda #$27
	sta <zp_t3
	jsr cold_store_far_exp

.fq_nx:
	inc <zp_c
	lda <zp_c
	cmp #16
	bcs .fq_row_nx
	jmp .fq_col
.fq_row_nx:
	inc <zp_r
	lda <zp_r
	cmp #10
	beq .s2b_go
	jmp .fq_row

.s2b_go:
	; --- S2B: Map s_mb ($87) to MPR4 -> precompute 8-bucket ROW_NMIN/NMAX, Cloud/C5 dicts & 16x16 VIS_TBL ---
	lda s_mb
	tam #4

	stz <zp_k               ; b = 0..7 (nc0 >> 2 clamped to 7)
.b_grid_lp:
	lda <zp_k
	asl a
	asl a
	sta <zp_fsub            ; base_c = b * 4 (0, 4, ..., 28)
	asl a
	asl a
	asl a
	sta <zp_t3              ; bofs = b << 5 ($00, $20, ..., $E0)
	lda #4
	ldx <zp_k
	cpx #7
	bcc .bw_ok
	lda #5
.bw_ok:
	sta <zp_mvar            ; w = 4 or 5

	stz <zp_p0
	lda #$80
	sta <zp_p0+1
	stz <zp_r
.mr_bg_lp:
	lda #33
	sta <zp_t0              ; nmin = 33
	stz <zp_t1              ; nmax = 0
	stz <zp_c
.mr_bc_lp:
	lda <zp_fsub
	clc
	adc <zp_c
	tay                     ; y = base_c + bc
	lda <zp_mvar
	sta <zp_t2              ; k = w
.mr_w_lp:
	lda [zp_p0],y
	and #$7F
	tax
	lda NEAR_HI,x
	bmi .mr_w_nx
	lda <zp_t0
	cmp #33
	bne .mr_nmin_ok
	lda <zp_c
	sta <zp_t0
.mr_nmin_ok:
	lda <zp_c
	inc a
	sta <zp_t1
.mr_w_nx:
	iny
	dec <zp_t2
	bne .mr_w_lp

	inc <zp_c
	lda <zp_c
	cmp #33
	bcc .mr_bc_lp

	lda <zp_t3
	ora <zp_r
	tax
	lda <zp_t0
	sta ROW_NMIN_M6,x
	lda <zp_t1
	sta ROW_NMAX_M6,x

	lda <zp_p0
	clc
	adc #64
	sta <zp_p0
	bcc .mr_p_ok
	inc <zp_p0+1
.mr_p_ok:
	inc <zp_r
	lda <zp_r
	cmp #32
	bcc .mr_bg_lp

	inc <zp_k
	lda <zp_k
	cmp #8
	bcs .b_grid_done
	jmp .b_grid_lp
.b_grid_done:

	lda ws8_mode
	beq .s2b_mid
	jmp .s3_cloud_go
.s2b_mid:
	stz <zp_p0
	lda #$90
	sta <zp_p0+1
	lda #<c_mid_map
	sta <zp_p1
	lda #>c_mid_map
	sta <zp_p1+1
	ldy #6
.cm_lp:	ldx #4
	jsr cold_tii32_n
	inc <zp_p0+1
	lda <zp_p1
	clc
	adc #128
	sta <zp_p1
	bcc .cm_nx
	inc <zp_p1+1
.cm_nx:	dey
	bne .cm_lp

	; 2-Pass Cloud quad ordering: Pass 0 = mvar-animated quads (0..n_anim_cq-1), Pass 1 = static + CLOUD_BAT_LO!
	stz n_cloud_q
	stz <zp_yidx            ; pass = 0 (animated only), 1 (all + write CLOUD_BAT_LO)
.cq_pass:
	stz <zp_r               ; br = 0..5
.cq_row:
	lda <zp_r
	tax
	lda CLOUD_ROW_LO,x
	sta <zp_p1
	lda CLOUD_ROW_HI,x
	sta <zp_p1+1

	stz <zp_c
.cq_col:
	jsr cold_fill_ckey16
	lda <zp_yidx
	bne .cq_do_srch
	ldy #0
.cq_chk_an:
	lda c_ckey,y
	cmp c_ckey+4,y
	bne .cq_do_srch
	iny
	cpy #12
	bcc .cq_chk_an
	bra .cq_col_nx          ; static across all 4 mvar variants -> defer to Pass 1!
.cq_do_srch:
	ldx #0
.cq_srch:
	cpx n_cloud_q
	bcs .cq_new
	jsr cold_cmp_ckey16
	beq .cq_got
	inx
	bra .cq_srch
.cq_new:
	ldx n_cloud_q
	cpx #47
	bcc .cq_add
	ldx #46
	bra .cq_got
.cq_add:
	jsr cold_store_ckey16
	inc n_cloud_q
.cq_got:
	lda <zp_yidx
	beq .cq_col_nx
	lda <zp_c
	asl a
	tay
	txa
	clc
	adc #$40
	sta [zp_p1],y
	iny
	lda #$17
	sta [zp_p1],y
.cq_col_nx:
	inc <zp_c
	lda <zp_c
	cmp #33
	bcc .cq_col
	inc <zp_r
	lda <zp_r
	cmp #6
	bcc .cq_row
	lda <zp_yidx
	bne .cq_both_done
	inc <zp_yidx
	bra .cq_pass
.cq_both_done:

	stz n_c5_pairs
	stz <zp_c
.c5_col:
	jsr cold_fill_c5key8    ; fills c_ckey[0..7] for row 5, bc = <zp_c>
	ldx #0
.c5_srch:
	cpx n_c5_pairs
	bcs .c5_new
	jsr cold_cmp_c5key8
	beq .c5_got
	inx
	bra .c5_srch
.c5_new:
	ldx n_c5_pairs
	cpx #19
	bcc .c5_add
	ldx #18
	bra .c5_got
.c5_add:
	jsr cold_store_c5key8
	inc n_c5_pairs
.c5_got:
	ldy <zp_c
	txa
	sta MR5_PAIR_BC,y
	inc <zp_c
	lda <zp_c
	cmp #33
	bcc .c5_col

.s3_cloud_go:
	lda #$79
	tam #3
	stz <zp_p0
	lda #$80
	sta <zp_p0+1
	stz <zp_p1
	lda #$70
	sta <zp_p1+1
	lda #16
	sta <zp_k
.n79_hp:
	cly
.n79_lp:
	lda [zp_p0],y
	and #$7F
	tax
	clc
	adc s_nbl
	pha
	tya
	asl a
	tay
	pla
	sta [zp_p1],y
	iny
	lda NEAR_HI,x
	sta [zp_p1],y
	tya
	lsr a
	tay
	iny
	bpl .n79_lp
	lda <zp_p0
	eor #$80
	sta <zp_p0
	bne .n79_p0_ok
	inc <zp_p0+1
.n79_p0_ok:
	inc <zp_p1+1
	dec <zp_k
	bne .n79_hp

	stz zero_w
	stz zero_w+1
	stz .zs_t+3
	lda #$DC
	sta .zs_t+4
	ldx #8
.zs_lp:
.zs_t:	tai zero_w, $DC00, 32
	lda .zs_t+3
	clc
	adc #32
	sta .zs_t+3
	dex
	bne .zs_lp
	stz <zp_k               ; b = 0..7
.sol_b_lp:
	lda <zp_k
	asl a
	asl a
	sta <zp_fsub
	asl a
	asl a
	asl a
	sta <zp_t3              ; b << 5 ($00..$E0)
	lda #3
	ldx <zp_k
	cpx #7
	bcc .sol_w_ok
	lda #4
.sol_w_ok:
	sta <zp_tmp
	stz <zp_p0
	lda #$80
	sta <zp_p0+1
	stz <zp_r
.sol_nr_lp:
	ldy <zp_fsub
	stz <zp_t2              ; s = 0 consecutive solid cols from base_c
.sol_c_lp:
	lda [zp_p0],y
	and #$7F
	tax
	lda NEAR_HI,x
	bmi .sol_cnt_dn
	inc <zp_t2
	iny
	lda <zp_t2
	cmp #36
	bcc .sol_c_lp
.sol_cnt_dn:
	lda <zp_t2
	sec
	sbc <zp_tmp
	bcc .sol_not_all
	beq .sol_not_all
	asl a
	pha
	lda <zp_t3
	ora <zp_r
	tax
	pla
	sta $DC00,x
.sol_not_all:
	lda <zp_p0
	clc
	adc #64
	sta <zp_p0
	bcc .sol_p_ok
	inc <zp_p0+1
.sol_p_ok:
	inc <zp_r
	lda <zp_r
	cmp #32
	bcc .sol_nr_lp
	inc <zp_k
	lda <zp_k
	cmp #8
	bcc .sol_b_lp

	lda ws8_mode
	beq .s3_cq_go
	jmp cold_init_far_vis
.s3_cq_go:

	stz <zp_k
.b_cq_lp:
	lda <zp_k
	cmp n_cloud_q
	bcc .b_cq_go
	jmp .s4_seam_prebuild
.b_cq_go:
	stz <zp_mvar            ; mvar = 0..3
.b_cmv_lp:
	jsr cold_load_cq_4tiles

	stz <zp_dx
.b_cdx_lp:
	ldx <zp_dx
	bne .b_cdx_sh
	; dx == 0 -> whole right tiles (TR, BR)
	tii c_tr, c_htop, 32
	tii c_br, c_hbot, 32
	bra .b_cdy_init
.b_cdx_sh:
	lda dx_to_xsh,x
	sta <zp_xsh
	tii c_tl, c_sh_l, 32
	tii c_tr, c_sh_r, 32
	jsr cold_shift_hpair
	tii c_tbuf0, c_htop, 32
	tii c_bl, c_sh_l, 32
	tii c_br, c_sh_r, 32
	jsr cold_shift_hpair
	tii c_tbuf0, c_hbot, 32

.b_cdy_init:
	stz <zp_dy              ; dy_idx = 0..3 (dy = 0, 2, 4, 6)
.b_cdy_lp:
	lda <zp_dy
	bne .b_cdy_sp
	tii c_hbot, c_tbuf1, 32
	bra .b_c_wr
.b_cdy_sp:
	asl a                   ; dy = 2, 4, 6
	jsr cold_vsplice_tbuf1  ; bottom `dy` rows of c_htop + top `8-dy` rows of c_hbot -> c_tbuf1

.b_c_wr:
	lda <zp_mvar
	asl a
	asl a
	ora <zp_dy
	asl a
	asl a
	ora <zp_dx
	sta <zp_t0
	asl a
	clc
	adc <zp_t0
	asl a                   ; (6 * cstate) & $FF, C = (6 * cstate) >> 8
	sta <zp_t1
	lda #$02
	adc #0
	sta <zp_t2
	lda <zp_k
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02               ; (cq & 7) * 32
	lda <zp_k
	lsr a
	lsr a
	lsr a                   ; cq >> 3 (0..5)
	clc
	adc <zp_t1
	sta $1A03
	lda <zp_t2
	adc #0
	sta $1A04
	tia c_tbuf1, $1A00, 32

	inc <zp_dy
	lda <zp_dy
	cmp #4
	bcc .b_cdy_lp

	inc <zp_dx
	lda <zp_dx
	cmp #4
	beq .b_cmv_nx
	jmp .b_cdx_lp
.b_cmv_nx:
	inc <zp_mvar
	lda <zp_mvar
	cmp #4
	beq .b_cq_nx
	jmp .b_cmv_lp
.b_cq_nx:
	inc <zp_k
	jmp .b_cq_lp

.s4_seam_prebuild:
	stz <zp_k               ; sp = 0 .. n_c5_pairs-1
.b_sp_lp:
	lda <zp_k
	cmp n_c5_pairs
	bcs .s5_far_prebuild
	stz <zp_mvar
.b_smv_lp:
	jsr cold_load_c5_2tiles
	stz <zp_dx
.b_sdx_lp:
	ldx <zp_dx
	bne .b_sdx_sh
	tii c_tr, c_tbuf0, 32
	bra .b_sp_wr
.b_sdx_sh:
	lda dx_to_xsh,x
	sta <zp_xsh
	tii c_tl, c_sh_l, 32
	tii c_tr, c_sh_r, 32
	jsr cold_shift_hpair
.b_sp_wr:
	lda <zp_mvar
	asl a
	asl a
	ora <zp_dx
	asl a
	asl a
	ora #$80
	sta <zp_t1              ; $80 + state16 * 4
	lda <zp_k
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02               ; (sp & 7) * 32
	lda <zp_k
	lsr a
	lsr a
	lsr a
	ora <zp_t1
	sta $1A03
	lda #$01
	sta $1A04
	tia c_tbuf0, $1A00, 32

	inc <zp_dx
	lda <zp_dx
	cmp #4
	bcc .b_sdx_lp
	inc <zp_mvar
	lda <zp_mvar
	cmp #4
	bcc .b_smv_lp
	inc <zp_k
	bra .b_sp_lp

.s5_far_prebuild:
	stz <zp_fsub            ; fsub = 0..7
.b_fr0_fs:
	stz <zp_c
.b_fr0_fc:
	ldy <zp_c
	lda c_far_map,y
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_sh_l, 32
	ldy <zp_c
	iny
	tya
	and #$0F
	tay
	lda c_far_map,y
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_sh_r, 32

	lda <zp_fsub
	bne .b_fr0_sh
	tii c_sh_l, c_tbuf0, 32
	bra .b_fr0_wr
.b_fr0_sh:
	sta <zp_xsh
	jsr cold_shift_hpair
.b_fr0_wr:
	lda <zp_c
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02               ; (fc & 7) * 32
	lda <zp_fsub
	asl a                   ; fsub * 2
	sta <zp_t1
	lda <zp_c
	lsr a
	lsr a
	lsr a                   ; fc >> 3 (0 or 1)
	ora <zp_t1
	ora #$C0
	sta $1A03               ; $C0 + fsub*2 + (fc>>3)
	lda #$01
	sta $1A04
	tia c_tbuf0, $1A00, 32

	inc <zp_c
	lda <zp_c
	cmp #16
	bcc .b_fr0_fc
	inc <zp_fsub
	lda <zp_fsub
	cmp #8
	bcc .b_fr0_fs

	; --- S5: Prebuild n_far_q (128) x 32 (y_idx, fsub) states -> SCD $69..$78 ---
	stz <zp_k               ; fq = 0 .. n_far_q-1
.b_fq_lp:
	lda <zp_k
	cmp n_far_q
	bcc .b_fq_go
	jmp .s6_seam_d0_prebuild
.b_fq_go:
	ldx <zp_k
	jsr cold_load_fq_4tiles

	stz <zp_fsub
.b_ffs_lp:
	lda <zp_fsub
	bne .b_ffs_sh
	tii c_tl, c_htop, 32
	tii c_bl, c_hbot, 32
	bra .b_fyi_init
.b_ffs_sh:
	sta <zp_xsh
	tii c_tl, c_sh_l, 32
	tii c_tr, c_sh_r, 32
	jsr cold_shift_hpair
	tii c_tbuf0, c_htop, 32
	tii c_bl, c_sh_l, 32
	tii c_br, c_sh_r, 32
	jsr cold_shift_hpair
	tii c_tbuf0, c_hbot, 32

.b_fyi_init:
	stz <zp_yidx            ; y_idx = 0..3 (dy = 0, 2, 4, 6)
.b_fyi_lp:
	lda <zp_yidx
	bne .b_fyi_sp
	tii c_hbot, c_tbuf1, 32 ; dy == 0 -> br shows far0[br-6] = bot_row (c_hbot)!
	bra .b_f_wr
.b_fyi_sp:
	asl a                   ; dy = 2, 4, 6
	jsr cold_vsplice_tbuf1  ; bottom `dy` rows of c_htop (br-7) + top `8-dy` rows of c_hbot (br-6) -> c_tbuf1

.b_f_wr:
	lda <zp_yidx
	asl a
	asl a
	asl a
	ora <zp_fsub
	tay
	ldx <zp_k
	cpx #128
	bcc .b_f_scd
	jsr cold_wr_fq128_card
	bra .b_f_wrdone
.b_f_scd:
	lsr a
	clc
	adc #BK_FAR_BASE
	tam #4
	lda #$80
	tya
	and #1
	beq .b_feven
	lda #$90
	bra .b_fsetp
.b_feven:
	lda #$80
.b_fsetp:
	sta <zp_t1
	lda <zp_k
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .b_ftii+3
	lda <zp_k
	lsr a
	lsr a
	lsr a
	clc
	adc <zp_t1
	sta .b_ftii+4
.b_ftii:
	tii c_tbuf1, $8000, 32
.b_f_wrdone:

	inc <zp_yidx
	lda <zp_yidx
	cmp #4
	bcc .b_fyi_lp

	inc <zp_fsub
	lda <zp_fsub
	cmp #8
	beq .b_fq_nx
	jmp .b_ffs_lp
.b_fq_nx:
	inc <zp_k
	jmp .b_fq_lp

.s6_seam_d0_prebuild:
	lda #$79
	tam #3
	stz $1A02
	lda #$C0
	sta $1A03
	lda #$01
	sta $1A04
	stz .s6_t+3
	lda #$60
	sta .s6_t+4
	ldy #16
.s6_pg:	ldx #8
.s6_lp:
.s6_t:	tai $1A00, $6000, 32
	lda .s6_t+3
	clc
	adc #32
	sta .s6_t+3
	dex
	bne .s6_lp
	inc .s6_t+4
	dey
	bne .s6_pg
	jsr cold_init_far_vis
	stz want_seam_c5
	jmp cold_do_c5_load

SEAM_VADDR_LO:
	.db $F0,$00,$10,$20,$30,$40,$50,$60,$70,$80,$90,$A0,$B0,$C0,$D0,$E0
	.db $70,$80,$90,$A0,$B0,$C0,$D0,$E0,$F0
	.db $80,$90,$A0,$B0,$C0,$D0,$E0,$F0
SEAM_VADDR_HI:
	.db $76,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77
	.db $6F,$6F,$6F,$6F,$6F,$6F,$6F,$6F,$6F
	.db $6B,$6B,$6B,$6B,$6B,$6B,$6B,$6B
FR0_LO_TBL:
	.db $00,$20,$40,$60,$80,$A0,$C0,$E0,$00,$20,$40,$60,$80,$A0,$C0,$E0
FR0_OFS_HI:
	.db 0,0,0,0,0,0,0,0, 1,1,1,1,1,1,1,1
C5_LO_TBL:
	.db $00,$20,$40,$60,$80,$A0,$C0,$E0,$00,$20,$40,$60,$80,$A0,$C0,$E0
	.db $00,$20,$40,$60,$80,$A0,$C0
C5_HI_TBL:
	.db $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DE,$DE,$DE,$DE,$DE,$DE,$DE,$DE
	.db $DF,$DF,$DF,$DF,$DF,$DF,$DF

cold_seam_prep:
	lda want_seam_dy
	beq cold_prep_done
cold_do_c5_load:
	lda want_seam_c5
	cmp c_cur_c5_st
	beq cold_prep_done
	sta c_cur_c5_st
	lda n_c5_pairs
	beq cold_prep_done
	stz $1A02
	lda want_seam_c5
	asl a
	asl a
	ora #$80
	sta $1A03
	lda #$01
	sta $1A04
	clx
.cs_c5_lp:
	lda C5_LO_TBL,x
	sta .cs_c5_tai0+3
	ora #$10
	sta .cs_c5_tai1+3
	lda C5_HI_TBL,x
	sta .cs_c5_tai0+4
	sta .cs_c5_tai1+4
.cs_c5_tai0:
	tai $1A00, c_c5_stage, 16
.cs_c5_tai1:
	tai $1A00, c_c5_stage+16, 16
	inx
	cpx n_c5_pairs
	bcc .cs_c5_lp
cold_prep_done:
	rts

cold_seam_upload:
	tma #3
	pha
	lda #$79
	tam #3
	lda want_fsub
	asl a
	ora #$60
	sta <zp_t1              ; $60 | (want_fsub << 1) in SCD $79!
	vsel 2
	lda want_seam_dy
	beq .csu_d0_go
	jmp .csu_dy_nz
.csu_d0_go:
	lda FRAMES
	sta vbl_chk
	stz <zp_k
	ldy #0
.csu_d0_lp:
	cpy #16
	beq .csu_d0_rk
	cpy #25
	bne .csu_d0_chk
.csu_d0_rk:
	stz <zp_k
.csu_d0_chk:
	lda VIS_SEAM,y
	bne .csu_d0_vis
	stz <zp_k
	jmp .csu_d0_nx
.csu_d0_vis:
	tya
	clc
	adc want_fc0
	and #$0F
	tax
	lda FR0_OFS_HI,x
	ora <zp_t1
	sta .csu_d0_t16a+2
	lda FR0_LO_TBL,x
	sta .csu_d0_t16a+1
.csu_d0_redo:
	lda FRAMES
	cmp vbl_chk
	beq .csu_d0_vcok
	sta vbl_chk
	stz <zp_k
.csu_d0_vcok:
	lda <zp_k
	bne .csu_d0_go0
	jsr set_seam_mawr_y
	inc <zp_k
.csu_d0_go0:
.csu_d0_t16a:
	tia $6000, $0002, 32
	lda FRAMES
	cmp vbl_chk
	beq .csu_d0_nx
	stz <zp_k
	bra .csu_d0_redo
.csu_d0_nx:
	iny
	cpy #33
	bcc .csu_d0_lp
.csu_d0_done:
	lda #2
	sta <VDCREG
	pla
	tam #3
	rts

.csu_dy_nz:
	asl a                   ; top_len = 2 * dy (4, 8, or 12)
	sta .csu_f_t0+5
	sta .csu_f_t1+5
	lda #16
	sec
	sbc .csu_f_t0+5         ; bot_len = 16 - 2*dy (12, 8, or 4) = top0 src row offset!
	sta <zp_t0
	sta .csu_f_b0+5
	sta .csu_f_b1+5
	lda FRAMES
	sta vbl_chk
	stz <zp_k               ; 1 = MAWR contiguous with previous column
	ldy #0
.csu_dy_lp:
	lda target_pool
	bne .csu_chk_vis
	cpy #16
	beq .csu_dy_rk
	cpy #25
	bne .csu_chk_vis
.csu_dy_rk:
	stz <zp_k
.csu_chk_vis:
	lda VIS_SEAM,y
	bne .csu_dy_vis
	stz <zp_k
	bra .csu_dy_nx
.csu_dy_vis:

	ldx MR5_PAIR_BC,y
	lda C5_HI_TBL,x
	sta .csu_f_t0+2
	sta .csu_f_t1+2
	lda C5_LO_TBL,x
	ora <zp_t0
	sta .csu_f_t0+1
	ora #$10
	sta .csu_f_t1+1

	tya
	clc
	adc want_fc0
	and #$0F
	tax
	lda FR0_OFS_HI,x
	ora <zp_t1
	sta .csu_f_b0+2
	sta .csu_f_b1+2
	lda FR0_LO_TBL,x
	sta .csu_f_b0+1
	ora #$10
	sta .csu_f_b1+1

.csu_dy_redo:
	lda FRAMES
	cmp vbl_chk
	beq .csu_dy_vcok
	sta vbl_chk
	stz <zp_k
.csu_dy_vcok:
	lda <zp_k
	bne .csu_go_t0
	jsr set_seam_mawr_y
	inc <zp_k
.csu_go_t0:
.csu_f_t0:
	tia c_c5_stage, $0002, 4
.csu_f_b0:
	tia $6000, $0002, 12
.csu_f_t1:
	tia c_c5_stage, $0002, 4
.csu_f_b1:
	tia $6000, $0002, 12
	lda FRAMES
	cmp vbl_chk
	beq .csu_dy_nx
	stz <zp_k
	bra .csu_dy_redo
.csu_dy_nx:
	iny
	cpy #33
	bcs .csu_dy_done
	jmp .csu_dy_lp
.csu_dy_done:
	pla
	tam #3
	rts

; ============================================================================
; Cold Setup Helper Subroutines (Bank 1)
; ============================================================================

; Convert tile index zp_t1:zp_t0 -> word address (<< 4) in zp_t1:zp_t0
cold_tile_to_vaddr:
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	rts

cold_adv_vram_ptr:
	lda <zp_t0
	clc
	adc #16
	sta <zp_t0
	bcc .x
	inc <zp_t1
.x:	rts

cold_read_vram_tile:
	php
	sei
	st0 #1
	lda <zp_t0
	sta $0002
	lda <zp_t1
	sta $0003
	st0 #2
	tai $0002, c_tbuf0, 32
	lda <VDCREG
	sta $0000
	plp
	rts

cold_set_card_15k:
	sty <zp_tmp
	pha
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02
	pla
	lsr a
	lsr a
	lsr a
	clc
	adc <zp_tmp
	sta $1A03
	lda #$01
	sta $1A04
	rts

; Remap 8x8 4bpp tile in c_tbuf0 -> c_tbuf1 through c5_pal_remap[16]
cold_remap_mid_tile:
	ldx #0
.row_lp:
	lda c_tbuf0,x
	sta <zp_t2              ; bp0
	lda c_tbuf0+1,x
	sta <zp_t3              ; bp1
	lda c_tbuf0+16,x
	sta <zp_p0              ; bp2
	lda c_tbuf0+17,x
	sta <zp_p0+1            ; bp3

	stz <zp_p1              ; out bp0
	stz <zp_p1+1            ; out bp1
	stz c_rm_bp2
	stz c_rm_bp3

	ldy #8
.px_lp:
	cla
	asl <zp_p0+1
	rol a
	asl <zp_p0
	rol a
	asl <zp_t3
	rol a
	asl <zp_t2
	rol a
	phx
	tax
	lda c5_pal_remap,x
	plx
	lsr a
	rol <zp_p1
	lsr a
	rol <zp_p1+1
	lsr a
	rol c_rm_bp2
	lsr a
	rol c_rm_bp3
	dey
	bne .px_lp

	lda <zp_p1
	sta c_tbuf1,x
	lda <zp_p1+1
	sta c_tbuf1+1,x
	lda c_rm_bp2
	sta c_tbuf1+16,x
	lda c_rm_bp3
	sta c_tbuf1+17,x
	inx
	inx
	cpx #16
	bcc .row_lp
	rts

; Copy X * 32 bytes from (zp_p0) to (zp_p1) in <=32-B TII chunks (preserves Y, zp_p0..1)
cold_tii32_n:
	lda <zp_p0
	sta .ct_t+1
	lda <zp_p0+1
	sta .ct_t+2
	lda <zp_p1
	sta .ct_t+3
	lda <zp_p1+1
	sta .ct_t+4
.ct_lp:
.ct_t:	tii $8000, $D000, 32
	lda .ct_t+1
	clc
	adc #32
	sta .ct_t+1
	bcc .ct_s
	inc .ct_t+2
.ct_s:	lda .ct_t+3
	clc
	adc #32
	sta .ct_t+3
	bcc .ct_d
	inc .ct_t+4
.ct_d:	dex
	bne .ct_lp
	rts

; Return X(lo), A(hi) = c_far_map + A * 32 (A in 0..9)
cold_far_row_ptr:
	stz <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	clc
	adc #<c_far_map
	tax
	lda <zp_tmp
	adc #>c_far_map
	rts

cold_is_far_uniform:
	jsr cold_read_far_card_tbuf0
	ldx #0
.chk_ff:
	lda c_tbuf0,x
	beq .chk_ok
	cmp #$FF
	bne .not_u
.chk_ok:
	inx
	cpx #32
	bcc .chk_ff
	ldx #2
.cmp_rows:
	lda c_tbuf0,x
	cmp c_tbuf0
	bne .not_u
	lda c_tbuf0+1,x
	cmp c_tbuf0+1
	bne .not_u
	lda c_tbuf0+16,x
	cmp c_tbuf0+16
	bne .not_u
	lda c_tbuf0+17,x
	cmp c_tbuf0+17
	bne .not_u
	inx
	inx
	cpx #16
	bcc .cmp_rows
	clc
	rts
.not_u:
	sec
	rts

cold_read_far_card_tbuf0:
	stz <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	sta $1A02
	lda <zp_tmp
	clc
	adc #$D0
	sta $1A03
	lda #$01
	sta $1A04
	tai $1A00, c_tbuf0, 32
	rts

cold_fill_ckey16:
	lda <zp_r
	beq .rt0
	dec a
.rt0:
	jsr cold_mid_row_ptr    ; X:A = c_mid_map + rt * 128
	stx <zp_p0
	sta <zp_p0+1
	lda <zp_r
	jsr cold_mid_row_ptr    ; X:A = c_mid_map + br * 128
	stx c_mp_bot
	sta c_mp_bot+1

	lda <zp_c
	dec a
	and #$1F
	sta c_col_l
	lda <zp_c
	and #$1F
	sta c_col_r

	stz <zp_t2              ; v = 0..3
	ldx #0
.v_lp:
	lda <zp_t2
	asl a
	asl a
	asl a
	asl a
	asl a                   ; v * 32
	sta <zp_t3
	ora c_col_l
	tay
	lda [zp_p0],y
	sta c_ckey,x
	inx
	lda <zp_t3
	ora c_col_r
	tay
	lda [zp_p0],y
	sta c_ckey,x
	inx

	lda c_mp_bot
	sta .rd_bl+1
	sta .rd_br+1
	lda c_mp_bot+1
	sta .rd_bl+2
	sta .rd_br+2
	lda <zp_t3
	ora c_col_l
	tay
.rd_bl:	lda c_mid_map,y
	sta c_ckey,x
	inx
	lda <zp_t3
	ora c_col_r
	tay
.rd_br:	lda c_mid_map,y
	sta c_ckey,x
	inx

	inc <zp_t2
	lda <zp_t2
	cmp #4
	bcc .v_lp
	rts

cold_mid_row_ptr:
	stz <zp_tmp
	lsr a
	ror <zp_tmp
	clc
	adc #>c_mid_map
	pha
	lda <zp_tmp
	clc
	adc #<c_mid_map
	tax
	pla
	adc #0
	rts

cold_cmp_ckey16:
	jsr cold_set_cq_card
	tai $1A00, c_tbuf0, 16
	ldy #15
.lp:	lda c_tbuf0,y
	cmp c_ckey,y
	bne .out
	dey
	bpl .lp
	lda #0
.out:	rts

cold_store_ckey16:
	jsr cold_set_cq_card
	tia c_ckey, $1A00, 16
	rts

cold_set_cq_card:
	stz <zp_tmp
	txa
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	asl a
	rol <zp_tmp
	sta $1A02
	lda <zp_tmp
	clc
	adc #$EE
	sta $1A03
	lda #$01
	sta $1A04
	rts

; Fill c_ckey[0..7] for Cloud row 5 at bc = <zp_c>: 4 variants x (L, R)
cold_fill_c5key8:
	lda <zp_c
	dec a
	and #$1F
	sta c_col_l
	lda <zp_c
	and #$1F
	sta c_col_r
	ldx #0
	stz <zp_t2
.lp:	lda <zp_t2
	asl a
	asl a
	asl a
	asl a
	asl a
	sta <zp_t3
	ora c_col_l
	tay
	lda c_mid_map + 5*128,y
	sta c_ckey,x
	inx
	lda <zp_t3
	ora c_col_r
	tay
	lda c_mid_map + 5*128,y
	sta c_ckey,x
	inx
	inc <zp_t2
	lda <zp_t2
	cmp #4
	bcc .lp
	rts

cold_cmp_c5key8:
	jsr cold_set_c5_card
	tai $1A00, c_tbuf0, 8
	ldy #7
.lp:	lda c_tbuf0,y
	cmp c_ckey,y
	bne .out
	dey
	bpl .lp
	lda #0
.out:	rts

cold_store_c5key8:
	jsr cold_set_c5_card
	tia c_ckey, $1A00, 8
	rts

cold_set_c5_card:
	txa
	asl a
	asl a
	asl a
	sta $1A02
	lda #$F1
	sta $1A03
	lda #$01
	sta $1A04
	rts

cold_load_cq_4tiles:
	ldx <zp_k
	jsr cold_set_cq_card
	tai $1A00, c_tbuf0, 16
	lda <zp_mvar
	asl a
	asl a
	tay
	lda c_tbuf0,y
	sty c_sv_y
	ldy #$50
	jsr cold_set_card_15k
	tai $1A00, c_tl, 32

	ldy c_sv_y
	iny
	lda c_tbuf0,y
	sty c_sv_y
	ldy #$50
	jsr cold_set_card_15k
	tai $1A00, c_tr, 32

	ldy c_sv_y
	iny
	lda c_tbuf0,y
	sty c_sv_y
	ldy #$50
	jsr cold_set_card_15k
	tai $1A00, c_bl, 32

	ldy c_sv_y
	iny
	lda c_tbuf0,y
	ldy #$50
	jsr cold_set_card_15k
	tai $1A00, c_br, 32
	rts

cold_load_c5_2tiles:
	ldx <zp_k
	jsr cold_set_c5_card
	tai $1A00, c_tbuf0, 8
	lda <zp_mvar
	asl a
	tay
	lda c_tbuf0,y
	sty c_sv_y
	ldy #$58
	jsr cold_set_card_15k
	tai $1A00, c_tl, 32

	ldy c_sv_y
	iny
	lda c_tbuf0,y
	ldy #$58
	jsr cold_set_card_15k
	tai $1A00, c_tr, 32
	rts

cold_load_fq_4tiles:
	lda FQ_TL,x
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_tl, 32
	ldx <zp_k
	lda FQ_TR,x
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_tr, 32
	ldx <zp_k
	lda FQ_BL,x
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_bl, 32
	ldx <zp_k
	lda FQ_BR,x
	jsr cold_read_far_card_tbuf0
	tii c_tbuf0, c_br, 32
	rts

; Shift horizontal pair (c_sh_l[32], c_sh_r[32]) left by <zp_xsh> (1..7) -> c_tbuf0[32]
cold_shift_hpair:
	ldx #31
.lp:	lda c_sh_r,x
	sta <zp_tmp
	lda c_sh_l,x
	ldy <zp_xsh
.sh:	asl <zp_tmp
	rol a
	dey
	bne .sh
	sta c_tbuf0,x
	dex
	bpl .lp
	rts

; Splice bottom A (dy = 2, 4, 6) rows of c_htop + top (8 - A) rows of c_hbot -> c_tbuf1[32]
cold_vsplice_tbuf1:
	asl a                   ; 2 * dy (4, 8, or 12 bytes)
	sta <zp_t2
	lda #16
	sec
	sbc <zp_t2
	tay                     ; src offset in c_htop (12, 8, or 4)
	ldx #0
.top_lp:
	lda c_htop,y
	sta c_tbuf1,x
	lda c_htop+16,y
	sta c_tbuf1+16,x
	iny
	inx
	cpx <zp_t2
	bcc .top_lp

	cly
.bot_lp:
	lda c_hbot,y
	sta c_tbuf1,x
	lda c_hbot+16,y
	sta c_tbuf1+16,x
	iny
	inx
	cpx #16
	bcc .bot_lp
	rts

; Store (<zp_t2> = lo, <zp_t3> = hi) into all 3 periodic copies (fc, fc+16, fc+32) of FAR_IBAT row <zp_r>
; Preserves zp_p0, zp_p1, zp_r, zp_c!
cold_store_far_exp:
	ldx <zp_r
	lda FAR_IBAT_ROW_LO_M6,x
	sta .fe_l0+1
	clc
	adc #1
	sta .fe_h0+1
	lda FAR_IBAT_ROW_HI_M6,x
	ora #$40
	sta .fe_l0+2
	sta .fe_h0+2
	lda <zp_c
	asl a
	tay
	jsr .fe_wr
	tya
	clc
	adc #32
	tay
	jsr .fe_wr
	tya
	clc
	adc #32
	tay
.fe_wr:
	lda <zp_t2
.fe_l0:	sta FAR_IBAT,y
	lda <zp_t3
.fe_h0:	sta FAR_IBAT+1,y
	rts

; ============================================================================
; Cold-Bank Scratch & Dictionary Buffers ($7B)
; ============================================================================
c_cur_c5_st:    .db $FF
c_rm_bp2:       .db 0
c_rm_bp3:       .db 0
c_col_l:        .db 0
c_col_r:        .db 0
c_sv_y:         .db 0
c_mp_bot:       .dw 0
c_qkey:         .ds 4
c_ckey:         .ds 16

c_tbuf0:        .ds 32
c_tbuf1:        .ds 32
c_tl            = c_c5_stage
c_tr            = c_c5_stage + 32
c_bl            = c_c5_stage + 64
c_br            = c_c5_stage + 96
c_htop          = c_c5_stage + 128
c_hbot          = c_c5_stage + 160
c_sh_l          = c_c5_stage + 192
c_sh_r          = c_c5_stage + 224
c_ifv_mask      = c_c5_stage + 256 ; 320 B ($DE00..$DF3F) during cold_init_far_vis before c_c5_stage
MR5_PAIR_BC:    .ds 33
cold_wr_fq128_card:
	tya
	asl a
	asl a
	asl a
	asl a
	asl a
	sta $1A02
	tya
	lsr a
	lsr a
	lsr a
	ora #$4C
	sta $1A03
	lda #$01
	sta $1A04
	tia c_tbuf1, $1A00, 32
	rts

bit8_tbl:
	.db $01,$02,$04,$08,$10,$20,$40,$80

cold_init_far_vis:
	lda s_mb
	tam #4
	stz <zp_r
cold_ifv_lut_r:
	ldx <zp_r
	lda FAR_IBAT_ROW_LO_M6,x
	sta cold_ifv_fl+1
	clc
	adc #1
	sta cold_ifv_fh+1
	lda FAR_IBAT_ROW_HI_M6,x
	ora #$40
	sta cold_ifv_fl+2
	sta cold_ifv_fh+2
	txa
	asl a
	asl a
	asl a
	asl a
	sta <zp_k
	ldy #0
cold_ifv_lut_c:
	tya
	lsr a
	ora <zp_k
	tax
	stz c_ifv_mask,x
cold_ifv_fh:
	lda FAR_IBAT+1,y
	cmp #$27
	bne cold_ifv_lut_nx
cold_ifv_fl:
	lda FAR_IBAT,y
	bpl cold_ifv_lut_nx
	jmp cold_ifv_lut_hit
cold_ifv_lut_nx:
	iny
	iny
	cpy #32
	bcc cold_ifv_lut_c
	inc <zp_r
	lda <zp_r
	cmp #10
	bcc cold_ifv_lut_r
	jmp cold_ifv_part2

cold_prep_cmask_lut:
	stz <zp_r
	ldx #0
.cpcl_r:
	ldy <zp_r
	lda CLOUD_ROW_LO,y
	sta <zp_p0
	lda CLOUD_ROW_HI,y
	sta <zp_p0+1
	ldy #0
.cpcl_c:
	lda [zp_p0],y
	sec
	sbc #$40
	pha
	lsr a
	lsr a
	lsr a
	sta c_mid_map+256,x
	pla
	and #7
	phx
	tax
	lda bit8_tbl,x
	plx
	sta c_mid_map,x
	inx
	iny
	iny
	cpy #66
	bcc .cpcl_c
	inc <zp_r
	lda <zp_r
	cmp #6
	bcc .cpcl_r
	rts

SEAM_IBAT_M6:
	.dw $376F,$3770,$3771,$3772,$3773,$3774,$3775,$3776
	.dw $3777,$3778,$3779,$377A,$377B,$377C,$377D,$377E
	.dw $36F7,$36F8,$36F9,$36FA,$36FB,$36FC,$36FD,$36FE,$36FF
	.dw $36B8,$36B9,$36BA,$36BB,$36BC,$36BD,$36BE,$36BF
CLOUD_P1_ROW_LO_M6:
	.db <(CLOUD_IBAT_P1 + 0*66), <(CLOUD_IBAT_P1 + 1*66), <(CLOUD_IBAT_P1 + 2*66)
	.db <(CLOUD_IBAT_P1 + 3*66), <(CLOUD_IBAT_P1 + 4*66), <(CLOUD_IBAT_P1 + 5*66)
CLOUD_P1_ROW_HI_M6:
	.db >(CLOUD_IBAT_P1 + 0*66), >(CLOUD_IBAT_P1 + 1*66), >(CLOUD_IBAT_P1 + 2*66)
	.db >(CLOUD_IBAT_P1 + 3*66), >(CLOUD_IBAT_P1 + 4*66), >(CLOUD_IBAT_P1 + 5*66)
FAR_P1_ROW_LO_M6:
	.db <(FAR_IBAT_P1 + 0*96), <(FAR_IBAT_P1 + 1*96), <(FAR_IBAT_P1 + 2*96), <(FAR_IBAT_P1 + 3*96), <(FAR_IBAT_P1 + 4*96)
	.db <(FAR_IBAT_P1 + 5*96), <(FAR_IBAT_P1 + 6*96), <(FAR_IBAT_P1 + 7*96), <(FAR_IBAT_P1 + 8*96), <(FAR_IBAT_P1 + 9*96)
FAR_P1_ROW_HI_M6:
	.db >(FAR_IBAT_P1 + 0*96), >(FAR_IBAT_P1 + 1*96), >(FAR_IBAT_P1 + 2*96), >(FAR_IBAT_P1 + 3*96), >(FAR_IBAT_P1 + 4*96)
	.db >(FAR_IBAT_P1 + 5*96), >(FAR_IBAT_P1 + 6*96), >(FAR_IBAT_P1 + 7*96), >(FAR_IBAT_P1 + 8*96), >(FAR_IBAT_P1 + 9*96)
FAR_IBAT_ROW_LO_M6:
	.db <(FAR_IBAT_M4 + 0*96), <(FAR_IBAT_M4 + 1*96), <(FAR_IBAT_M4 + 2*96), <(FAR_IBAT_M4 + 3*96), <(FAR_IBAT_M4 + 4*96)
	.db <(FAR_IBAT_M4 + 5*96), <(FAR_IBAT_M4 + 6*96), <(FAR_IBAT_M4 + 7*96), <(FAR_IBAT_M4 + 8*96), <(FAR_IBAT_M4 + 9*96)
FAR_IBAT_ROW_HI_M6:
	.db >(FAR_IBAT_M4 + 0*96), >(FAR_IBAT_M4 + 1*96), >(FAR_IBAT_M4 + 2*96), >(FAR_IBAT_M4 + 3*96), >(FAR_IBAT_M4 + 4*96)
	.db >(FAR_IBAT_M4 + 5*96), >(FAR_IBAT_M4 + 6*96), >(FAR_IBAT_M4 + 7*96), >(FAR_IBAT_M4 + 8*96), >(FAR_IBAT_M4 + 9*96)

cold_pred_step:
	clx
	cly
.psh_lp:
	phy
	lda cam_dx,y
	bmi .psh_n
	ldy #0
	bra .psh_p
.psh_n:
	ldy #$FF
.psh_p:
	clc
	adc CAMX,x
	sta in_cx,x
	tya
	adc CAMX+1,x
	sta in_cx+1,x
	ply
	inx
	inx
	iny
	cpy #2
	bcc .psh_lp
	jmp cold_pred_part2

cold_ifv_part2:
	jsr cold_prep_cmask_lut
	jsr ac_p0_init
	stz $1A02
	lda vis_tbl_vhi
	sta $1A03
	lda #$03
	sta $1A04

	stz <zp_nr0
cold_ifv_nr:
	stz <zp_nc0
cold_ifv_nc:
	ldx #7
.ifv_clr:
	stz VIS_FMASK,x
	dex
	bpl .ifv_clr

	lda <zp_nc0
	jsr nc0_to_bofs
	sta <zp_t3

	lda <zp_nc0
	asl a
	asl a
	tay
	sec
	sbc #8
	and #$7F
	lsr a
	lsr a
	lsr a
	sta <zp_fc0
	tya
	sec
	sbc #11
	and #$7F
	lsr a
	lsr a
	lsr a
	sta <zp_fsub

	stz <zp_r
	stz <zp_k
	jmp cold_ifv_r

SEAM_IBAT       = SEAM_IBAT_M6 - $4000
CLOUD_P1_ROW_LO = CLOUD_P1_ROW_LO_M6 - $4000
CLOUD_P1_ROW_HI = CLOUD_P1_ROW_HI_M6 - $4000
FAR_P1_ROW_LO   = FAR_P1_ROW_LO_M6 - $4000
FAR_P1_ROW_HI   = FAR_P1_ROW_HI_M6 - $4000
FAR_IBAT_ROW_LO = FAR_IBAT_ROW_LO_M6 - $4000
FAR_IBAT_ROW_HI = FAR_IBAT_ROW_HI_M6 - $4000

c_pre_cbat_end:
	.if (* > $CF80)
	.fail "c_pre_cbat_end overflowed $CF80"
	.endif

	.org $CF80
ROW_NMIN_BUF:   .ds 256

	.org $D080
c_bat_cache_m6:
FQ_TL:          .ds 129
FQ_TR:          .ds 129
FQ_BL:          .ds 129
FQ_BR:          .ds 129

c_far_map:      .ds 320     ; 10 rows x 32 cols of far0
c_mid_map:      .ds 768     ; 6 rows x 128 B of mid_map
FAR_IBAT:       .ds 960
FAR_IBAT_M4     = FAR_IBAT - $4000
cold_ifv_lut_hit:
	.if (* < $D690)
	.fail "cold_ifv_lut_hit overlaps SEAM_IBAT_P1 ($D68D)"
	.endif
	and #$7F
	lsr a
	pha
	lsr a
	lsr a
	lsr a
	sta c_ifv_mask+160,x
	pla
	and #7
	phx
	tax
	lda bit8_tbl,x
	plx
	sta c_ifv_mask,x
	jmp cold_ifv_lut_nx

cold_ifv_r:
	lda <zp_r
	clc
	adc #7
	adc <zp_nr0
	cmp #32
	bcc .ifv_rn
	lda #31
.ifv_rn:
	tax
	ora <zp_t3
	tay
	lda $DC00,y
	cmp #66
	bne .ifv_do_p3
	jmp cold_ifv_rnx
.ifv_do_p3:
	txa
	stz cold_ifv_nrd+1
	lsr a
	ror cold_ifv_nrd+1
	lsr a
	ror cold_ifv_nrd+1
	ora #$80
	sta cold_ifv_nrd+2
	lda cold_ifv_nrd+1
	clc
	adc <zp_nc0
	sta cold_ifv_nrd+1
	bcc .ifv_np_ok
	inc cold_ifv_nrd+2
.ifv_np_ok:
	jmp cold_ifv_part3

c_pre_da00_end:
	.if (* > $DB00)
	.fail "c_pre_da00_end overflowed $DB00"
	.endif

	.org $DB00
ROW_NMAX_BUF:   .ds 256
	.org $DC00
ROW_ALL_SOL_BUF:.ds 256
	.org $DD00
c_c5_stage:     .ds 608

cold_ifv_part3:
	ldy #32
cold_ifv_nrd:
	lda $8000,y
	and #$7F
	tax
	lda NEAR_HI,x
	bpl .ifv_bcnx

	tya
	clc
	adc <zp_fc0
	and #$0F
	ora <zp_k
	tax
	lda c_ifv_mask,x
	beq .ifv_chk2
	phy
	ldy c_ifv_mask+160,x
	ora VIS_FMASK,y
	sta VIS_FMASK,y
	ply

.ifv_chk2:
	lda <zp_fsub
	cmp <zp_fc0
	beq .ifv_bcnx
	tya
	clc
	adc <zp_fsub
	and #$0F
	ora <zp_k
	tax
	lda c_ifv_mask,x
	beq .ifv_bcnx
	phy
	ldy c_ifv_mask+160,x
	ora VIS_FMASK,y
	sta VIS_FMASK,y
	ply

.ifv_bcnx:
	dey
	bpl cold_ifv_nrd

cold_ifv_rnx:
	lda <zp_k
	clc
	adc #$10
	sta <zp_k
	inc <zp_r
	lda <zp_r
	cmp #10
	bcs .ifv_r_done
	jmp cold_ifv_r
.ifv_r_done:
	tia VIS_FMASK, $1A00, 8
	jsr cold_emit_cmask
	inc <zp_nc0
	lda <zp_nc0
	cmp #33
	bcs .ifv_nc_done
	jmp cold_ifv_nc
.ifv_nc_done:
	inc <zp_nr0
	lda <zp_nr0
	cmp #17
	bcs .ifv_nr_done
	jmp cold_ifv_nr
.ifv_nr_done:
	rts

cold_pred_part2:
	lda active_pool
	eor #1
	sta target_pool
	stz bat_defer
	jsr compute_scroll_wants
	jmp pred_finish_bat

bank1_end:
	.if (* > $DFFF)
	.fail "bank1_end overflowed $DFFF"
	.endif
