
JOY         = $2228
JOYTRG      = $222D
LOCK        = $2025
WINDOW      = $36D6
PASS        = $339F
AREA        = $2F9C
SCENE       = $207C
RNG         = $20A0
ADOL_CLK    = $37AD
ADOL_CROUCH = $37AE
	.ifndef AP_EN
AP_EN       = $46E0     ; overridden by mkdisc.py from disc_boot.sym (bootchk + 10)
	.endif

	.bank 0
	.org $9F6C

; Fixed entry point called via MPR4=#$81 from disc_boot.asm (ap_joy)
ap_vblank_tramp:
	tma #3
	pha
	lda #$82
	tam #3
	jsr ap_vb
	bcs .sk
	sta JOY
	eor ap_prev
	and JOY
	sta JOYTRG
	lda JOY
	sta ap_prev
.sk:	pla
	tam #3
	rts

ap_next:
	tii $1A22, ap_sav, 8    ; save live Port 2 (base/off/inc/ctrl)
	stz $1A29
	tii ap_p0, $1A22, 8
	lda $1A20               ; read 1 script byte
	pha
	stz $1A29               ; clear ctrl before restoring caller's Port 2
	tii ap_sav, $1A22, 8    ; restore caller's exact Port 2 (ctrl last)
	inc ap_p0
	bne .nx
	inc ap_p0+1
.nx:	pla                     ; sets Z/N from returned byte (required by ap_vb beq .off)
	rts

ap_p0:		.db $60, $C1, 0, 0, 0, 1, 0, $11
ap_sav:		.ds 8
ap_prev:	.db 0
ap_btn:		.db 0
ap_lastp:	.db 0
ap_mode:	.db 0
ap_cnt:		.db 0
ap_wfl:		.db 0
ap_wrl:		.db 0
ap_wrh:		.db 0
ap_ws:		.db 0
ap_wa:		.db 0

end_ap_b0:
	.if (end_ap_b0 > $A000)
	.fail "autoplay bank 0 (sec 456) overflow"
	.endif

	.bank 1
	.org $7F50

ap_vb:	lda ap_active
	beq .inact
	bpl .go
	lda AREA
	beq .inact              ; Area 0: still loading, wait cleanly
	bit AP_EN
	bpl .off
	jsr ap_init
.go:	lda JOY
	ora #$F3                ; SELECT ($04) + RUN ($08) manual takeover -> $FF
	inc a
	beq .off
	lda ap_cnt
	beq .fetch
	bmi .chk_sync
	lda ap_mode
	bpl .dec
	ldx ap_lastp
	inx
	cpx PASS
	bne ap_emcur
	stx ap_lastp
.dec:	dec ap_cnt
	bne ap_emcur
	bra .fetch
.off:	stz ap_active
.inact:	sec
	rts

.op_ws:	sta ap_cnt              ; A == $80 -> WAIT_SYNC
	ldy #4
.ws_l:	jsr ap_next
	sta ap_wfl,y
	dey
	bpl .ws_l
.chk_sync:
	lda AREA
	cmp ap_wa
	bne ap_emcur
	lda <SCENE
	cmp ap_ws
	bne ap_emcur
	lda ap_wfl
	bmi .sklk               ; bit 7: allow lock bit3 != 0
	tst #$08, <LOCK
	bne .z
.sklk:	lsr a
	ldx WINDOW
	bcc .skwo               ; bit 0: require window != 0
	beq .z
.skwo:	lsr a
	bcc .sok
	cpx #0
	bne .z
	tax
	lsr a
	sta ADOL_CLK
	txa
.sok:	sta ADOL_CROUCH
	tii ap_wrl, RNG, 2
.fetch:	jsr ap_next
	beq .off                ; $00 = OP_EOF
	cmp #$80
	beq .op_ws
	sta ap_mode
	and #$7F
	sta ap_cnt
	jsr ap_next
	sta ap_btn
	lda PASS
	sta ap_lastp
	bra ap_emcur
.z:	cla
	clc
	rts

	.if (* > $7FF9)
	.fail "autoplay bank 1 ($7F50..$7FF9) overflow"
	.endif
	.org $7FF9
ap_active:	.db $FF         ; $FF=uninit, $7F=active, $00=stopped (Area 2 0x5FF9)
ap_emcur:
	lda ap_btn
	clc
	rts
end_ap_b1:
	.if (end_ap_b1 > $8000)
	.fail "autoplay bank 1 ($7FFA..$7FFF) overflow"
	.endif

	.bank 2
	.org $62FC

ap_init:
	jsr ap_next
	pha
	jsr ap_next
	pha
	jsr ap_next
	sta $2D69
	jsr ap_next
	sta $37B4
	pla
	sta ap_p0+1
	pla
	sta ap_p0
	lsr ap_active           ; $FF -> $7F
	rts

vbm14_cfg:
	.db 0, 0, 0, 1, 0, $11

vbm14_slot:
	lda $62FA
	sec
	sbc #$31
	cmp #5
	bcs .bad
	ror a
	ror a
	ror a
	ldy #$C0
	bcc .h
	iny
.h:	stz $1A09
	sta $1A02
	sty $1A03
	tii vbm14_cfg, $1A04, 6
	clc
.bad:	rts

vbm14_read:
	bit AP_EN
	bmi .vc
	jmp $E04E
.vc:	jsr vbm14_slot
	bcs vbm14_err
	lda $1A00
	cmp #1
	bne vbm14_err
	cly
.lp:	lda $1A00
	sta [$FA],y
	iny
	cpy #$30
	bne .lp
	cla
	rts
vbm14_err:
	lda #1
	rts

vbm14_write:
	bit AP_EN
	bmi .vc
	jmp $E051
.vc:	jsr vbm14_slot
	bcs vbm14_err
	lda #1
	sta $1A00
	cly
.lp:	lda [$FA],y
	sta $1A00
	iny
	cpy #$30
	bne .lp
	cla
	rts

end_ap_b2:
	.if (end_ap_b2 > $638A)
	.fail "autoplay bank 2 (sec 457) overflow"
	.endif

	.bank 3
	.org $4E00

vbm3_free:
	bit AP_EN
	bmi .vc
	jmp $E04B
.vc:	stz <$FC
	lda #$07
	sta <$FD
	cla
	rts

vbm3_read:
	bit AP_EN
	bmi .vc
	jmp $E04E
.vc:	jsr vbm3_slot
	bcs vbm3_err
	lda $1A00
	cmp #1
	bne vbm3_err
	lda <$FC
	beq vbm3_ok
	cly
.lp:	lda $1A00
	sta [$FA],y
	iny
	cpy <$FC
	bcc .lp
vbm3_ok:
	cla
	rts
vbm3_err:
	lda #1
	rts

vbm3_write:
	bit AP_EN
	bmi .vc
	jmp $E051
.vc:	jsr vbm3_slot
	bcs vbm3_err
	lda #1
	sta $1A00
	lda <$FC
	beq vbm3_ok
	cly
.lp:	lda [$FA],y
	sta $1A00
	iny
	cpy <$FC
	bcc .lp
	cla
	rts

vbm3_files:
	bit AP_EN
	bmi .vc
	jmp $E057
.vc:	lda <$F8
	cmp #$FF
	bne .idx
	cla                     ; formatted/ready -> caller enters 1..5 scan loop
	rts
.idx:	dec a
	cmp #5
	bcs vbm3_err
	pha
	jsr vbm3_p0slot
	lda $1A00
	cmp #1
	beq .occ
	pla
	cla
	ldy #11
.zf:	sta [$FA],y
	dey
	bpl .zf
	rts
.occ:	pla
	clc
	adc #$31
	ldy #11
	sta [$FA],y
	dey
.nm:	lda vbm3_hdr,y
	sta [$FA],y
	dey
	bpl .nm
	cla
	rts

vbm3_slot:
	ldy #11
	lda [$F8],y
	sec
	sbc #$31
	cmp #5
	bcc vbm3_p0slot
	rts
vbm3_p0slot:
	asl a
	asl a
	asl a
	asl a
	asl a
	asl a
	ldy #$C0
	bcc .h
	iny
.h:	stz $1A09
	sta $1A02
	sty $1A03
	stz $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	clc
	rts
.bad:	sec
	rts

vbm3_hdr:
	.db $00, $00, "YS3.DAT.0"

end_ap_b3:
	.if (end_ap_b3 > $5000)
	.fail "autoplay bank 3 (sec 3) overflow"
	.endif

	.bank 4
	.org $5E00

vbm6_free:
	bit AP_EN
	bmi .vc
	jmp $E04B
.vc:	stz <$FC
	lda #$07
	sta <$FD
	cla
	rts

vbm6_read:
	bit AP_EN
	bmi .vc
	jmp $E04E
.vc:	lda #$40
	ldy #$C1
	jsr vbm6_p0set
	lda $1A00
	ldx $1A00
	pha
	phx
	lda #$60
	ldy #$C1
	jsr vbm6_p0set
	plx
	pla
	sta $1A00
	stx $1A00
	stz $1A00
	stz $1A00
	jsr vbm6_slot
	bcs vbm6_err
	lda $1A00
	cmp #1
	bne vbm6_err
	lda <$FC
	beq vbm6_ok
	cly
.lp:	lda $1A00
	sta [$FA],y
	iny
	cpy <$FC
	bcc .lp
vbm6_ok:
	cla
	rts
vbm6_err:
	lda #1
	rts

vbm6_write:
	bit AP_EN
	bmi .vc
	jmp $E051
.vc:	jsr vbm6_slot
	bcs vbm6_err
	lda #1
	sta $1A00
	lda <$FC
	beq vbm6_ok
	cly
.lp:	lda [$FA],y
	sta $1A00
	iny
	cpy <$FC
	bcc .lp
	cla
	rts

vbm6_files:
	bit AP_EN
	bmi .vc
	jmp $E057
.vc:	lda <$F8
	dec a
	cmp #5
	bcs vbm6_err
	pha
	jsr vbm6_p0slot
	lda $1A00
	cmp #1
	beq .occ
	pla
	cla
	ldy #11
.zf:	sta [$FA],y
	dey
	bpl .zf
	rts
.occ:	pla
	clc
	adc #$31
	ldy #11
	sta [$FA],y
	dey
.nm:	lda vbm6_hdr,y
	sta [$FA],y
	dey
	bpl .nm
	cla
	rts

vbm6_slot:
	ldy #11
	lda [$F8],y
	sec
	sbc #$31
	cmp #5
	bcc vbm6_p0slot
	rts
vbm6_p0slot:
	clc
	ror a
	ror a
	ror a
	ldy #$C0
	bcc .h
	iny
.h:	jsr vbm6_p0set
	clc
	rts

vbm6_p0set:
	stz $1A09
	sta $1A02
	sty $1A03
	tii vbm6_cfg, $1A04, 6
	rts

vbm6_cfg:
	.db 0, 0, 0, 1, 0, $11
vbm6_hdr:
	.db $00, $00, "YS3.DAT.0"

end_ap_b4:
	.if (end_ap_b4 > $5F00)
	.fail "autoplay bank 4 (sec 196) overflow"
	.endif

	.bank 5
	.org $7E00

vbm74_free:
	bit AP_EN
	bmi .vc
	jmp $E04B
.vc:	stz <$FC
	lda #$07
	sta <$FD
	cla
	rts

vbm74_read:
	bit AP_EN
	bmi .vc
	jmp $E04E
.vc:	jsr vbm74_slot
	bcs vbm74_err
	phx                     ; push slot s (0..4) preserved in X by vbm74_slot
	lda $1A00
	cmp #1
	bne .errp
	lda <$FC
	beq .pt
	cly
.lp:	lda $1A00
	sta [$FA],y
	iny
	cpy <$FC
	bcc .lp
.pt:	pla
	inc a
	asl a
	asl a
	ora #$40
	ldy #$C1
	jsr vbm74_p0set
	ldy #3
.r4:	lda $1A00
	sta vbm74_tmp,y
	dey
	bpl .r4
	lda #$60
	ldy #$C1
	jsr vbm74_p0set
	ldy #3
.w4:	lda vbm74_tmp,y
	sta $1A00
	dey
	bpl .w4
	cla
	rts
.errp:	pla
vbm74_err:
	lda #1
	rts

vbm74_write:
	bit AP_EN
	bmi .vc
	jmp $E051
.vc:	jsr vbm74_slot
	bcs vbm74_err
	lda #1
	sta $1A00
	lda <$FC
	beq .ok
	cly
.lp:	lda [$FA],y
	sta $1A00
	iny
	cpy <$FC
	bcc .lp
.ok:	cla
	rts

vbm74_files:
	bit AP_EN
	bmi .vc
	jmp $E057
.vc:	lda <$F8
	dec a
	cmp #5
	bcs vbm74_err
	pha
	jsr vbm74_p0slot
	lda $1A00
	cmp #1
	beq .occ
	pla
	cla
	ldy #11
.zf:	sta [$FA],y
	dey
	bpl .zf
	rts
.occ:	pla
	clc
	adc #$31
	ldy #11
	sta [$FA],y
	dey
.nm:	lda vbm74_hdr,y
	sta [$FA],y
	dey
	bpl .nm
	cla
	rts

vbm74_slot:
	ldy #11
	lda [$F8],y
	sec
	sbc #$31
	cmp #5
	bcc vbm74_p0slot
	rts
vbm74_p0slot:
	tax
	ror a
	ror a
	ror a
	ldy #$C0
	bcc .h
	iny
.h:	jsr vbm74_p0set
	clc
.bad:	rts

vbm74_p0set:
	stz $1A09
	sta $1A02
	sty $1A03
	tii vbm74_cfg, $1A04, 6
	rts

vbm74_cfg:
	.db 0, 0, 0, 1, 0, $11
vbm74_hdr:
	.db $00, $00, "YS3.DAT.0"
vbm74_tmp:
	.ds 4

end_ap_b5:
	.if (end_ap_b5 > $7F00)
	.fail "autoplay bank 5 (sec 2380) overflow"
	.endif
