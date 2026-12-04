
PARTNER_BANK = 0            ; 0 standalone; $7E when paired with ilburns_caves in Block 34
SC_BALCONY   = 52
BLK_34       = 34
MODE_52      = $05
NPATS_CAP    = 112

; --- Hardware / VDC ---
VDC_SR     = $0000
VDC_DATA_L = $0002
VDC_DATA_H = $0003
VDCREG     = $F7
SPLITS     = $F3
LATCH      = $4AE0
SPLITN     = $4B4B
BYRLO      = $4AF6
BYRHI      = $4AF8

SCENE      = $207C
LOCKB      = $2025          ; bit 3: dark room transition
FRAMES     = $2241
CAMY       = $2D0E
MENUST     = $3799          ; non-zero on Select / Save-Load screen
MAPBANK_ZP = $34
ZPPROP     = $59
ZNBASE     = $66
ZMBASE     = $6A
ROWDRAW    = $6CD8
ROWCNT     = $6CCF
ROWGAME    = $5FFF
OP_MAWRLO  = $6C85
OP_MAWRHI  = $6C87
OP_STRLO   = $6C95
OP_STRHI   = $6C9E
OP_ROWS    = $6CD1
OP_NEAROFF = $6CE3
OP_NEARPTR = $6CE6
OP_MIDOFF  = $6D06

SMAIN      = $F7
SLOAD      = SMAIN - 4

; --- CD Data Banks ($69..$71) ---
BK_SH1     = $69            ; $69..$6F hold pre-baked shifts s=1..7 ($8000 + k*32)
BK_TBL     = $70            ; $8000..$9EFF tables & 82-tile VRAM backup
BK_RAW     = $71            ; $8000..$8FFF / $C000..$CFFF raw Mid tiles $0230..$02AF

NEAR_LO    = $8000
NEAR_HI    = $8100          ; 256 B ($FF if transparent)
CELL_B0_LO = $8200          ; 17 * 32 = 544 B
CELL_B0_HI = $8500          ; 544 B
CELL_B1_LO = $8800          ; 544 B
CELL_B1_HI = $8B00          ; 544 B
P1_BAT_LO  = $8F00          ; 112 B
P1_BAT_HI  = $8F80          ; 112 B
PROP_TMP   = $9000          ; 128 B
EVER_VIS   = $9100          ; 17 * 32 = 544 B ($9100..$931F)
BKUP_82    = $9400          ; 82 * 32 = 2,624 B ($9400..$9E3F)

	.include "stubsyms.inc"

vsel	.macro
	lda #\1
	sta <VDCREG
	sta VDC_SR
	.endm

	.bank 0
	.org $A000

; ================================================================ Module Entry Table
	jmp rowent              ; 0 row_draw
	jmp norts               ; 1 satb_req
	jmp modinit             ; 2 area load
	jmp idlework            ; 3 waitfix (vsync wait)
	jmp norts               ; 4 satwait
	jmp idlework            ; 5 waitfix late
	jmp leave               ; 6 leave
	jmp norts               ; 7 vacate

magic:	.db $5A, $A5
CLR_START:
eng:	.db 0
setok:	.db 0
mwr50:	.db 0
dirty:	.db 0
bk_saved: .db 0
ours:	.db 0
blk:	.db 0
n_slots: .db 0
pool_s:	.db $FF, $FF
buf_tag: .db $FF, $FF
buf_nl:	.db 0, 0
buf_nh:	.db 0, 0
ik_sc:	.db $FF
ik_mb:	.db 0
ik_pl:	.db 0
ik_ph:	.db 0
ik_nbl:	.db 0
ik_nbh:	.db 0
ik_mbl:	.db 0
ik_mbh:	.db 0
pend:	.db 0                   ; bit 0: pool upload, bit 1: BAT redraw deferred to the idle hook (buffer on screen)
CLR_END:
pend_buf: .db 0
pend_s:	.db 0

; Runtime temporaries
cur_buf: .db 0
cur_pool: .db 0
want_s:	.db 0
row0_nl: .db 0
row0_nh: .db 0
cur_strl: .db 0
cur_strh: .db 0
s_sc:	.db 0
s_mb:	.db 0
s_pl:	.db 0
s_ph:	.db 0
s_nbl:	.db 0
s_nbh:	.db 0
s_mbl:	.db 0
s_mbh:	.db 0
t_f0:	.db 0
t_cnt:	.db 0
t_s:	.db 0
t_2s:	.db 0
t_2rem:	.db 0
t_off:	.db 0
t_ml:	.db 0
t_mh:	.db 0
t_rem:	.db 0
t_slot:	.db 0
z_t0:	.db 0
z_t1:	.db 0
z_t2:	.db 0
z_t3:	.db 0
z_t4:	.db 0
z_src0:	.db 0
z_src1:	.db 0
z_dst0:	.db 0
z_dst1:	.db 0
z_nl:	.db 0
z_nh:	.db 0
z_ml:	.db 0
z_mh:	.db 0
z_clo:	.db 0
z_chi:	.db 0
z_clo2:	.db 0
z_chi2:	.db 0
z_row:	.db 0
z_mcol:	.db 0
z_u:	.db 0

tile_tmp: .ds 32
is_const: .ds 128
pair_u:	.ds NPATS_CAP
pair_l:	.ds NPATS_CAP

norts:	clc
	rts

; ================================================================ ZP Save / Restore (no-op: all locals in module RAM)
zp_enter:
zp_leave:
	rts

; ================================================================ VDC / RCR Helpers
mwr_set50:
	lda mwr50
	bne .x
	php
	sei
	st0 #9
	st1 #$50
	st2 #$00
	lda <VDCREG
	sta VDC_SR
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
	sta VDC_SR
	plp
	stz mwr50
.x:	rts

wait_s2:
	php
	pla
	bit #$04
	bne .x
	lda SPLITN
	cmp #2
	beq .x
	lda #2
	sta t_cnt
.f:	lda FRAMES
	sta t_f0
.lp:	lda SPLITN
	cmp #2
	beq .x
	lda FRAMES
	cmp t_f0
	beq .lp
	dec t_cnt
	bne .f
.x:	rts

restore_row_mawr:
	php
	sei
	st0 #0
	lda OP_MAWRLO
	sta VDC_DATA_L
	lda OP_MAWRHI
	sta VDC_DATA_H
	lda <VDCREG
	sta VDC_SR
	plp
	rts

poll_vdc_irq:
	tst #$02, $1403
	beq .no
	cli
	nop
	sei
.no:	rts

vram_to_mawr:
	ldx #4
.lp:	asl z_t0
	rol z_t1
	dex
	bne .lp
	rts

zero_pool:
	lda dirty
	beq .x
	php
	sei
	st0 #0
	st1 #$20
	st2 #$77
	st0 #2
	ldy #142
.lp:	lda #16
.w:	stz VDC_DATA_L
	stz VDC_DATA_H
	dec a
	bne .w
	jsr poll_vdc_irq
	dey
	bne .lp
	lda <VDCREG
	sta VDC_SR
	plp
	stz dirty
.x:	rts

xfer_82:
	sta z_t3
	tma #4
	pha
	lda #BK_TBL
	tam #4
	lda #<BKUP_82
	sta z_dst0
	lda #>BKUP_82
	sta z_dst1
	clx
.r_lp:	lda p1_runs+5,x
	bne .r_go
	jmp .done
.r_go:	sta t_cnt
	lda p1_runs+3,x
	sta z_t0
	lda p1_runs+4,x
	sta z_t1
	phx
	jsr vram_to_mawr
.t_lp:	lda z_t3
	beq .to_vr
	php
	sei
	st0 #1
	lda z_t0
	sta VDC_DATA_L
	lda z_t1
	sta VDC_DATA_H
	st0 #2
	tai VDC_DATA_L, tile_tmp, 32
	lda <VDCREG
	sta VDC_SR
	plp
	lda z_dst0
	sta .t_wr+3
	lda z_dst1
	sta .t_wr+4
.t_wr:	tii tile_tmp, BKUP_82, 32
	bra .t_nx
.to_vr:	lda z_dst0
	sta .t_rd+1
	lda z_dst1
	sta .t_rd+2
.t_rd:	tii BKUP_82, tile_tmp, 32
	php
	sei
	st0 #0
	lda z_t0
	sta VDC_DATA_L
	lda z_t1
	sta VDC_DATA_H
	st0 #2
	tia tile_tmp, VDC_DATA_L, 32
	lda <VDCREG
	sta VDC_SR
	plp
.t_nx:	lda z_t0
	clc
	adc #16
	sta z_t0
	bcc .nc0
	inc z_t1
.nc0:	lda z_dst0
	clc
	adc #32
	sta z_dst0
	bcc .nc1
	inc z_dst1
.nc1:	dec t_cnt
	beq .t_dn
	jmp .t_lp
.t_dn:	plx
	inx
	inx
	inx
	jmp .r_lp
.done:	pla
	tam #4
	rts

save_82:
	lda bk_saved
	bne .x
	lda #1
	jsr xfer_82
	lda #1
	sta bk_saved
.x:	rts

restore_82:
	lda bk_saved
	beq .x
	cla
	jsr xfer_82
	stz bk_saved
.x:	rts

; ================================================================ State Reset & Disengage
clr_mod_state:
	ldx #(CLR_END - CLR_START - 1)
.cl:	stz CLR_START,x
	dex
	bpl .cl
	lda #$FF
	sta pool_s
	sta pool_s+1
	sta buf_tag
	sta buf_tag+1
	sta ik_sc
	rts

disengage_full:
	jsr wait_s2
	jsr mwr_set5a
	jsr restore_82
	jsr zero_pool
	jmp clr_mod_state

chk_disengage:
	lda eng
	ora mwr50
	ora dirty
	ora bk_saved
	ora setok
	beq .no
	jsr zp_enter
	jsr disengage_full
	jsr zp_leave
.no:	rts

; ================================================================ modinit / leave / idlework
modinit:
	jmp clr_mod_state

leave:
	jsr chk_disengage
	stz ROWGAME
	rts

idlework:
	lda SCENE
	cmp #SC_BALCONY
	beq .in52
	jmp chk_disengage
.in52:
	lda MENUST
	beq .no_menu
	lda mwr50
	ora bk_saved
	ora dirty
	beq .x
	jsr zp_enter
	stz pend
	jsr wait_s2
	jsr mwr_set5a
	jsr restore_82
	jsr zero_pool
	lda #$FF
	sta pool_s
	sta pool_s+1
	sta buf_tag
	sta buf_tag+1
	jsr zp_leave
.x:	rts
.no_menu:
	jsr flush_pend
	lda blk
	beq .x
	jsr chk_scene52_ops
	bcc .x
	stz blk
	jsr zp_enter
	jsr setup_sync
	jsr zp_leave
	rts

; ================================================================ Validation Checks
chk_scene52_ops:
	lda SCENE
	cmp #SC_BALCONY
	bne .no
	lda <$55
	cmp #MODE_52
	bne .no
	tma #3
	pha
	lda #$81
	tam #3
	lda OP_ROWS
	tay
	ldx OP_MIDOFF
	pla
	tam #3
	tya
	cmp #17
	bne .no
	cpx #0
	bne .no
	lda <ZNBASE
	cmp #$E0
	bne .no
	lda <ZNBASE+1
	cmp #$01
	bne .no
	lda <ZMBASE
	cmp #$30
	bne .no
	lda <ZMBASE+1
	cmp #$02
	bne .no
	sec
	rts
.no:	clc
	rts

keys_match:
	lda SCENE
	sta s_sc
	lda <MAPBANK_ZP
	sta s_mb
	lda <ZPPROP
	sta s_pl
	lda <ZPPROP+1
	sta s_ph
	lda <ZNBASE
	sta s_nbl
	lda <ZNBASE+1
	sta s_nbh
	lda <ZMBASE
	sta s_mbl
	lda <ZMBASE+1
	sta s_mbh
	ldx #7
.lp:	lda s_sc,x
	cmp ik_sc,x
	bne .no
	dex
	bpl .lp
	sec
	rts
.no:	clc
	rts

commit_keys:
	ldx #7
.lp:	lda s_sc,x
	sta ik_sc,x
	dex
	bpl .lp
	rts

; ================================================================ rowent (entry 0)
rowent:
	lda ROWCNT
	beq .r0
	lda ours
	beq .r_gm
	clc
	rts
.r_gm:	sec
	rts

.r0:
	lda SCENE
	cmp #SC_BALCONY
	beq .in_52
	tsx
	cpx #SLOAD
	bne .not_sl_exit
	stz bk_saved
.not_sl_exit:
	jsr chk_disengage
	jsr restore_row_mawr
	.if PARTNER_BANK
	lda STUB_CURBLK
	cmp #BLK_34
	bne .pass_g0
	lda SCENE
	cmp #59
	bne .pass_g0
	stz ROWGAME
	lda #1
	sta STUB_T0OK
	lda #PARTNER_BANK
	sta STUB_CURMOD
	pla
	pla
	jmp STUB_ROWM
	.endif
.pass_g0:
.pass_game:
	stz STUB_T0OK
	lda #1
	sta ROWGAME
	stz ours
	sec
	rts

.in_52:
	lda MENUST
	beq .no_mst
	jsr zp_enter
	stz pend
	jsr wait_s2
	jsr mwr_set5a
	jsr restore_82
	jsr zero_pool
	lda #$FF
	sta pool_s
	sta pool_s+1
	sta buf_tag
	sta buf_tag+1
	jsr restore_row_mawr
	jsr zp_leave
	bra .pass_game

.no_mst:
	jsr chk_scene52_ops
	bcc .pass_game

	tsx
	cpx #SMAIN
	beq .in_smain
	cpx #SLOAD
	bne .sub_pass
	tst #$08, LOCKB
	beq .pass_game
	jsr keys_match
	bcc .do_sl_setup
	lda setok
	bne .ready
.do_sl_setup:
	jsr chk_disengage
	jsr zp_enter
	jsr setup_sync
	jsr restore_row_mawr
	jsr zp_leave
	lda setok
	beq .pass_game
	bra .ready

.sub_pass:
	lda setok
	beq .pass_game
	lda CAMY
	and #7
	beq .sub_s0
	lda #16
	sta ROWCNT
	lda #1
	sta ours
	stz ROWGAME
	clc
	rts
.sub_s0:
	ldx #0
	lda OP_MAWRHI
	cmp #4
	bcc .ss0_w
	inx
.ss0_w:	lda #$FF
	sta buf_tag,x
	jmp .pass_game

.in_smain:
	jsr keys_match
	bcc .need_blk
	lda setok
	bne .ready
.need_blk:
	lda #1
	sta blk
	jmp .pass_game

.ready:
	jsr flush_pend
	lda CAMY
	and #7
	sta want_s

	lda OP_MAWRHI
	cmp #4
	bcs .cb1
	stz cur_buf
	bra .cb_ok
.cb1:	lda #1
	sta cur_buf
.cb_ok:
	ldx cur_buf
	lda want_s
	bne .do_smooth
	lda #$FF
	sta buf_tag,x
	jsr restore_row_mawr
	jmp .pass_game

.do_smooth:
	jsr zp_enter
	lda bk_saved
	bne .bk_ok
	jsr wait_s2
	jsr save_82
.bk_ok:
	jsr mwr_set50
	lda #1
	sta dirty
	sta eng

	; Fixed 1:1 buffer-to-pool binding: cur_pool = cur_buf always
	lda cur_buf
	sta cur_pool

	lda OP_NEARPTR
	clc
	adc OP_NEAROFF
	sta row0_nl
	lda OP_NEARPTR+1
	adc #0
	sta row0_nh

	stz z_t2
	lda LATCH
	and #1
	cmp cur_buf
	bne .live_ok
	lda SPLITN
	cmp #2
	beq .live_ok
	inc z_t2
.live_ok:

	ldx cur_buf
	lda buf_tag,x
	cmp #$FF
	bne .has_tag

	; buf_tag == $FF: buffer holds stock s=0 tiles, so pool[cur_buf] is NOT on screen
	lda pool_s,x
	cmp want_s
	beq .do_draw
	lda cur_pool
	jsr upload_pool
	ldx cur_buf
	lda want_s
	sta pool_s,x
	bra .do_draw

.has_tag:
	; buf_tag == cur_buf: pool[cur_buf] IS referenced by this buffer
	lda pool_s,x
	cmp want_s
	beq .chk_row0
	lda want_s
	sta pool_s,x
	lda z_t2
	beq .up_now
	lda cur_pool
	sta pend_buf
	lda want_s
	sta pend_s
	lda #1
	tsb pend
	bra .chk_row0
.up_now:
	lda cur_pool
	jsr upload_pool
	ldx cur_buf

.chk_row0:
	lda buf_nl,x
	cmp row0_nl
	bne .do_draw
	lda buf_nh,x
	cmp row0_nh
	beq .bat_skip

.do_draw:
	ldx cur_buf
	lda cur_buf
	sta buf_tag,x
	lda row0_nl
	sta buf_nl,x
	sta z_nl
	lda row0_nh
	sta buf_nh,x
	and #$1F
	ora #$C0
	sta z_nh
	lda OP_MAWRLO
	sta z_ml
	lda OP_MAWRHI
	sta z_mh
	lda OP_STRLO
	sta cur_strl
	lda OP_STRHI
	sta cur_strh
	lda z_t2
	beq .draw_now
	; Buffer on screen: the redraw waits for the idle hook too
	lda cur_pool
	sta pend_buf
	lda want_s
	sta pend_s
	lda #2
	tsb pend
	bra .bat_skip
.draw_now:
	jsr draw_all_rows
.bat_skip:
	jsr zp_leave
	lda #16
	sta ROWCNT
	lda #1
	sta ours
	stz ROWGAME
	clc
	rts

flush_pend:
	lda pend
	beq .x
	jsr wait_s2
	lda pend_s
	sta want_s
	lda pend_buf
	sta cur_pool
	lda pend
	lsr a
	bcc .nup
	lda pend_buf
	jsr upload_pool
.nup:	lda pend
	and #2
	beq .ndr
	jsr draw_all_rows
.ndr:	stz pend
.x:	rts

upload_pool:
	tax
	tma #4
	pha
	lda #BK_SH1 - 1
	clc
	adc want_s
	tam #4

	lda #$00
	sta .up_tia+1
	lda #$80
	sta .up_tia+2
	lda n_slots
	sta t_rem
	beq .dn

	cpx #0
	bne .up_p1

	php
	sei
	st0 #0
	st1 #$20
	st2 #$77
	lda #2
	sta <VDCREG
	sta VDC_SR
	plp

	ldy t_rem
.p0_lp:
.up_tia: tia $8000, VDC_DATA_L, 32
	lda .up_tia+1
	clc
	adc #32
	sta .up_tia+1
	bcc .p0_nc
	inc .up_tia+2
.p0_nc:	dey
	bne .p0_lp

	php
	sei
	stz <VDCREG
	stz VDC_SR
	plp
.dn:	pla
	tam #4
	rts

.up_p1:
	lda #$00
	sta .p1_tia+1
	lda #$80
	sta .p1_tia+2
	clx
.p1_r:	lda t_rem
	beq .p1_dn
	lda p1_runs+2,x
	beq .p1_dn
	cmp t_rem
	bcc .p1_ck
	lda t_rem
.p1_ck:	sta t_cnt
	lda p1_runs,x
	sta z_t0
	lda p1_runs+1,x
	sta z_t1
	phx
	jsr vram_to_mawr
	php
	sei
	st0 #0
	lda z_t0
	sta VDC_DATA_L
	lda z_t1
	sta VDC_DATA_H
	lda #2
	sta <VDCREG
	sta VDC_SR
	plp
	ldy t_cnt
.p1_lp:
.p1_tia: tia $8000, VDC_DATA_L, 32
	lda .p1_tia+1
	clc
	adc #32
	sta .p1_tia+1
	bcc .p1_nc
	inc .p1_tia+2
.p1_nc:	dey
	bne .p1_lp
	plx
	lda t_rem
	sec
	sbc t_cnt
	sta t_rem
	inx
	inx
	inx
	bra .p1_r
.p1_dn:
	php
	sei
	stz <VDCREG
	stz VDC_SR
	plp
	pla
	tam #4
	rts

; ================================================================ Draw 17x33 BAT Rows
draw_all_rows:
	tma #4
	pha
	tma #6
	pha
	lda #BK_TBL
	tam #4
	lda <MAPBANK_ZP
	tam #6
	stz z_row

	lda cur_pool
	bne .set_b1
	lda #<CELL_B0_LO
	sta z_clo2
	lda #>CELL_B0_LO
	sta z_chi2
	bra .r_lp
.set_b1:
	lda #<CELL_B1_LO
	sta z_clo2
	lda #>CELL_B1_LO
	sta z_chi2

.r_lp:	ldx z_row
	lda row_off_lo,x
	clc
	adc z_clo2
	sta z_clo
	sta .mlo0+1
	sta .mlo1+1
	sta .m32l+1
	lda row_off_hi,x
	adc z_chi2
	sta z_chi
	sta .mlo0+2
	sta .mlo1+2
	sta .m32l+2
	clc
	adc #$03
	sta .mhi0+2
	sta .mhi1+2
	sta .m32h+2
	lda z_clo
	sta .mhi0+1
	sta .mhi1+1
	sta .m32h+1
	lda z_nl
	sta .nrd0+1
	sta .nrd1+1
	sta .nrd32+1
	lda z_nh
	sta .nrd0+2
	sta .nrd1+2
	sta .nrd32+2

	php
	sei
	vsel 0
	lda z_ml
	sta VDC_DATA_L
	lda z_mh
	sta VDC_DATA_H
	vsel 2
	plp

	cly
.col:
.nrd0:	ldx $FFFF,y
	lda NEAR_HI,x
	bmi .mid0
	lda NEAR_LO,x
	sta VDC_DATA_L
	lda NEAR_HI,x
	sta VDC_DATA_H
.nx0:	iny

.nrd1:	ldx $FFFF,y
	lda NEAR_HI,x
	bmi .mid1
	lda NEAR_LO,x
	sta VDC_DATA_L
	lda NEAR_HI,x
	sta VDC_DATA_H
.nx1:	iny
	cpy #32
	bne .col

.col32:
.nrd32:	ldx $FFFF,y
	lda NEAR_HI,x
	bmi .mid32
	lda NEAR_LO,x
	sta VDC_DATA_L
	lda NEAR_HI,x
	sta VDC_DATA_H

.nx_row:
	inc z_row
	lda z_row
	cmp #17
	bcs .done
	lda z_nl
	clc
	adc cur_strl
	sta z_nl
	lda z_nh
	adc cur_strh
	sta z_nh
	lda z_ml
	clc
	adc #64
	sta z_ml
	bcc .r_go
	inc z_mh
.r_go:	jmp .r_lp

.mid0:
.mlo0:	lda $FFFF,y
	sta VDC_DATA_L
.mhi0:	lda $FFFF,y
	sta VDC_DATA_H
	bra .nx0
.mid1:
.mlo1:	lda $FFFF,y
	sta VDC_DATA_L
.mhi1:	lda $FFFF,y
	sta VDC_DATA_H
	bra .nx1
.mid32:
.m32l:	lda $FFFF
	sta VDC_DATA_L
.m32h:	lda $FFFF
	sta VDC_DATA_H
	bra .nx_row

.done:	php
	sei
	stz <VDCREG
	stz VDC_SR
	plp
	pla
	tam #6
	pla
	tam #4
	rts

; ================================================================ Setup & Pre-Bake
setup_sync:
	jsr keys_match
	jsr commit_keys
	tma #4
	pha
	tma #6
	pha

	; 1. Save 82 borrowed Pool-1 VRAM tiles before anything touches VRAM
	jsr save_82

	lda #BK_TBL
	tam #4
	lda #$83
	tam #6
	lda s_pl
	sta .cp_pr+1
	lda s_ph
	and #$1F
	ora #$C0
	sta .cp_pr+2
	clx
.cp_pr:	lda $FFFF,x
	sta PROP_TMP,x
	inx
	bpl .cp_pr

	clx
.nb_lp:	txa
	clc
	adc #$E0
	sta NEAR_LO,x
	sta NEAR_LO+128,x
	lda #$01
	adc #0
	ldy PROP_TMP,x
	bpl .nb_vis
	lda #$FF
.nb_vis:
	sta NEAR_HI,x
	sta NEAR_HI+128,x
	inx
	bpl .nb_lp

	; Expand Pool 1 BAT words (112 tiles from p1_runs)
	cly
	clx
.p1b_r:	lda p1_runs+2,x
	beq .p1b_dn
	sta t_cnt
	lda p1_runs,x
	sta z_t0
	lda p1_runs+1,x
	sta z_t1
.p1b_w:	lda z_t0
	sta P1_BAT_LO,y
	lda z_t1
	ora #$10
	sta P1_BAT_HI,y
	inc z_t0
	bne .p1b_nc
	inc z_t1
.p1b_nc:
	iny
	cpy #NPATS_CAP
	bcs .p1b_dn
	dec t_cnt
	bne .p1b_w
	inx
	inx
	inx
	bra .p1b_r
.p1b_dn:

	lda #BK_RAW
	tam #4
	stz z_t0
	lda #$23
	sta z_t1
	stz z_dst0
	lda #$80
	sta z_dst1
	stz t_slot
.rm_lp:	php
	sei
	st0 #1
	lda z_t0
	sta VDC_DATA_L
	lda z_t1
	sta VDC_DATA_H
	st0 #2
	tai VDC_DATA_L, tile_tmp, 32
	lda <VDCREG
	sta VDC_SR
	plp

	; Check if all 8 lines in plane 01 & plane 23 are equal (vertical constant tile)
	ldx #1
	ldy #2
.ic_lp:	lda tile_tmp,y
	cmp tile_tmp
	bne .ic_0
	lda tile_tmp+1,y
	cmp tile_tmp+1
	bne .ic_0
	lda tile_tmp+16,y
	cmp tile_tmp+16
	bne .ic_0
	lda tile_tmp+17,y
	cmp tile_tmp+17
	bne .ic_0
	iny
	iny
	cpy #16
	bne .ic_lp
	bra .ic_st
.ic_0:	clx
.ic_st:	ldy t_slot
	txa
	sta is_const,y

	lda z_dst0
	sta .rm_cp+3
	lda z_dst1
	sta .rm_cp+4
.rm_cp:	tii tile_tmp, $8000, 32

	lda z_t0
	clc
	adc #16
	sta z_t0
	bcc .rm_nc0
	inc z_t1
.rm_nc0:
	lda z_dst0
	clc
	adc #32
	sta z_dst0
	bcc .rm_nc1
	inc z_dst1
.rm_nc1:
	inc t_slot
	lda t_slot
	cmp #128
	beq .rm_dn
	jmp .rm_lp
.rm_dn:

	lda #BK_TBL
	tam #4
	lda s_mb
	tam #6

	clx
.ev_clr:
	stz EVER_VIS,x
	stz EVER_VIS+$100,x
	stz EVER_VIS+$200,x
	inx
	bne .ev_clr

	stz t_s
.ev_wr0:
	stz z_row
.ev_sr:
	ldx z_row
	lda row_off_lo,x
	clc
	adc #<EVER_VIS
	sta .ev_w+1
	sta .ev_w32+1
	lda row_off_hi,x
	adc #>EVER_VIS
	sta .ev_w+2
	sta .ev_w32+2

	lda t_s
	clc
	adc z_row
	and #31
	sta z_t1
	stz z_t0
	lsr z_t1
	ror z_t0
	lsr z_t1
	ror z_t0
	lda z_t0
	sta .ev_r+1
	sta .ev_r32+1
	lda z_t1
	ora #$C0
	sta .ev_r+2
	sta .ev_r32+2

	cly
.ev_c:
.ev_r:	lda $FFFF,y
	tax
	lda NEAR_HI,x
	bpl .ev_cnx
	lda #1
.ev_w:	sta $FFFF,y
.ev_cnx:
	iny
	cpy #32
	bne .ev_c
.ev_r32: lda $FFFF,y
	tax
	lda NEAR_HI,x
	bpl .ev_srnx
	lda #1
.ev_w32: sta $FFFF
.ev_srnx:
	inc z_row
	lda z_row
	cmp #17
	bcc .ev_sr
	inc t_s
	lda t_s
	cmp #17
	bcs .ev_dn
	jmp .ev_wr0
.ev_dn:

	stz n_slots
	stz z_row

.m_row:	ldx z_row
	stz .rd_u+1
	stz .rd_l+1
	txa
	beq .mr0
	dec a
	clc
	adc #$D0
	sta .rd_u+2
	cpx #16
	bcc .mrn
	lda #$DF
	bra .mrw
.mr0:	lda #$D0
	sta .rd_u+2
.mrn:	lda z_row
	clc
	adc #$D0
.mrw:	sta .rd_l+2

	lda row_off_lo,x
	clc
	adc #<EVER_VIS
	sta .ev_chk+1
	lda row_off_hi,x
	adc #>EVER_VIS
	sta .ev_chk+2

	lda row_off_lo,x
	clc
	adc #<CELL_B0_LO
	sta .wb0l+1
	sta .wb0s+1
	sta .wb0h+1
	lda row_off_hi,x
	adc #>CELL_B0_LO
	sta .wb0l+2
	sta .wb0s+2
	clc
	adc #$03
	sta .wb0h+2

	lda row_off_lo,x
	clc
	adc #<CELL_B1_LO
	sta .wb1l+1
	sta .wb1s+1
	sta .wb1h+1
	lda row_off_hi,x
	adc #>CELL_B1_LO
	sta .wb1l+2
	sta .wb1s+2
	clc
	adc #$03
	sta .wb1h+2

	stz z_mcol
.m_col:	ldy z_mcol
.rd_u:	lda $FFFF,y
	sta z_u
.rd_l:	lda $FFFF,y
	tax
	sta z_t0                ; l
.ev_chk: lda $FFFF,y
	beq .static_l
	txa
	cmp z_u
	bne .need_slot
	lda is_const,x
	beq .need_slot
.static_l:
	txa
	clc
	adc #$30
.wb0l:	sta $FFFF,y
.wb1l:	sta $FFFF,y
	lda #$12
	adc #0
	sta t_cnt
	bra .w_hi_eq

.need_slot:
	clx
.f_lp:	cpx n_slots
	beq .add_slot
	lda pair_u,x
	cmp z_u
	bne .f_nx
	lda pair_l,x
	cmp z_t0
	beq .got_slot
.f_nx:	inx
	bra .f_lp
.add_slot:
	cpx #NPATS_CAP
	bcc .a_ok
	ldx #0
	bra .got_slot
.a_ok:	lda z_u
	sta pair_u,x
	lda z_t0
	sta pair_l,x
	inc n_slots
.got_slot:
	txa
	clc
	adc #$72
.wb0s:	sta $FFFF,y
	lda P1_BAT_LO,x
.wb1s:	sta $FFFF,y
	lda P1_BAT_HI,x
	sta t_cnt
	lda #$17
.w_hi_eq:
.wb0h:	sta $FFFF,y
	lda t_cnt
.wb1h:	sta $FFFF,y

	inc z_mcol
	lda z_mcol
	cmp #32
	beq .m_rnx
	jmp .m_col
.m_rnx:	inc z_row
	lda z_row
	cmp #17
	beq .bake
	jmp .m_row

.bake:
	lda #BK_RAW
	tam #6
	lda #1
	sta t_s
.bk_s:	lda #BK_SH1 - 1
	clc
	adc t_s
	tam #4
	lda t_s
	asl a
	sta t_2s                ; 2 * s bytes from bottom of u -> top of output tile
	lda #16
	sec
	sbc t_2s
	sta t_2rem              ; 16 - 2 * s bytes from top of l -> bottom of output tile
	sta t_off               ; offset inside u (= 16 - 2 * s)

	stz t_slot
	stz z_dst0
	lda #$80
	sta z_dst1

.bk_k:	ldx t_slot
	cpx n_slots
	bcc .bk_go
	jmp .bk_snx
.bk_go:	lda pair_u,x
	jsr mid_tile_cptr
	lda z_src0
	clc
	adc t_off
	sta z_src0
	bcc .b1
	inc z_src1
.b1:	lda pair_l,x
	jsr mid_tile_lptr

	; Plane 01 top (2*s B from u) + Plane 01 bot (2*(8-s) B from l)
	lda z_src0
	sta .ru01+1
	lda z_src1
	sta .ru01+2
	lda z_dst0
	sta .wu01+1
	clc
	adc t_2s
	sta z_clo
	sta .wl01+1
	lda z_dst1
	sta .wu01+2
	adc #0
	sta z_chi
	sta .wl01+2
	lda z_nl
	sta .rl01+1
	lda z_nh
	sta .rl01+2

	cly
	ldx t_2s
.c_u01:
.ru01:	lda $FFFF,y
.wu01:	sta $FFFF,y
	iny
	dex
	bne .c_u01
	cly
	ldx t_2rem
.c_l01:
.rl01:	lda $FFFF,y
.wl01:	sta $FFFF,y
	iny
	dex
	bne .c_l01

	; Advance z_src += 16, z_nl += 16, z_dst += 16, z_clo += 16 for Plane 23
	lda z_src0
	clc
	adc #16
	sta z_src0
	sta .ru23+1
	lda z_src1
	adc #0
	sta z_src1
	sta .ru23+2
	lda z_nl
	clc
	adc #16
	sta z_nl
	sta .rl23+1
	lda z_nh
	adc #0
	sta z_nh
	sta .rl23+2
	lda z_dst0
	clc
	adc #16
	sta z_dst0
	sta .wu23+1
	lda z_dst1
	adc #0
	sta z_dst1
	sta .wu23+2
	lda z_clo
	clc
	adc #16
	sta z_clo
	sta .wl23+1
	lda z_chi
	adc #0
	sta z_chi
	sta .wl23+2

	cly
	ldx t_2s
.c_u23:
.ru23:	lda $FFFF,y
.wu23:	sta $FFFF,y
	iny
	dex
	bne .c_u23
	cly
	ldx t_2rem
.c_l23:
.rl23:	lda $FFFF,y
.wl23:	sta $FFFF,y
	iny
	dex
	bne .c_l23

	lda z_dst0
	clc
	adc #16
	sta z_dst0
	bcc .bk_knx
	inc z_dst1
.bk_knx:
	inc t_slot
	jmp .bk_k

.bk_snx:
	inc t_s
	lda t_s
	cmp #8
	bcc .bk_s_go
	bra .done_setup
.bk_s_go:
	jmp .bk_s

.done_setup:
	pla
	tam #6
	pla
	tam #4
	lda #$FF
	sta pool_s
	sta pool_s+1
	sta buf_tag
	sta buf_tag+1
	lda #1
	sta setok
	sta eng
	rts

mid_tile_cptr:
	sta z_src0
	stz z_src1
	ldy #5
.lp:	asl z_src0
	rol z_src1
	dey
	bne .lp
	lda z_src1
	ora #$C0
	sta z_src1
	rts

mid_tile_lptr:
	sta z_nl
	stz z_nh
	ldy #5
.lp:	asl z_nl
	rol z_nh
	dey
	bne .lp
	lda z_nh
	ora #$C0
	sta z_nh
	rts

; ================================================================ Tables
row_off_lo:
	.db $00, $20, $40, $60, $80, $A0, $C0, $E0
	.db $00, $20, $40, $60, $80, $A0, $C0, $E0
	.db $00
row_off_hi:
	.db $00, $00, $00, $00, $00, $00, $00, $00
	.db $01, $01, $01, $01, $01, $01, $01, $01
	.db $02

p1_runs:
	.db $E2, $07, 30
	.db $F4, $06, 12
	.db $EC, $06, 4
	.db $B8, $06, 8
	.db $78, $06, 8
	.db $F8, $03, 8
	.db $B8, $03, 8
	.db $78, $03, 8
	.db $1C, $03, 4
	.db $14, $03, 4
	.db $A8, $01, 5
	.db $33, $03, 5
	.db $DC, $01, 4
	.db $D4, $01, 4
	.db 0, 0, 0
