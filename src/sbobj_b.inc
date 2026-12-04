
	.db $A5, $5A
	jmp p2_pass
p2_clr:	clx
.plp:	stz SB_BSS,x
	stz SB_BSS+$100,x
	stz SB_BSS+$200,x
	stz SB_BSS+$300,x
	dex
	bne .plp
	rts
p2_pass:
	stz smact
	stz SB_AHIT
	lda SB_SCENE
	cmp #24
	beq .emapi
	cmp #32
	beq .emapi
	lda SB_WIN
	bne .ego
	ldy <$84
	cpy #24
	bcs .emapi
	lda SB_ENTST,y
	cmp #4
	bne .emapi
	inc SB_AHIT
.emapi:	ldy #23
.el:	ldx SB_ENTSL,y
	cpx #$44
	bcs .enx
	lda SB_ENTFL,y          ; bit 6 ($40) = non-combat NPC/item; bits 7|5 ($A0) = dying | sword-hit
	bit #$40
	bne .enx
	and #$A0
	beq .enx
	lda O_DT,x
	ora #$40
	sta O_DT,x
.enx:	dey
	bpl .el
	lda SB_SCENE
	ldx SB_ENTSL+9
	cmp #24
	beq .eboss
	cmp #32
	bne .ego
	ldx SB_ENTSL+12
.eboss:	cpx #$44
	bcs .ego
	lda O_DT,x
	ora #$80
	sta O_DT,x
.ego:

; Process all 68 object slots (67..0); empty slots exit on beq before masking
	ldx #67
.klp:	lda SB_OCLS,x
	beq .kskip
	and #$77                ; ignore bit 7 (active) and bit 3 (hidden/cutscene)
	cpx <$85
	bne .knad
	ldy SB_WIN
	beq .kskip
	eor #$04
.knad:	cmp #$24
	bne .kskip
.kchk:	lda SB_OXL,x            ; cull off-screen slots (screen X outside [-128..+383], Y outside [-256..+511])
	asl a
	lda SB_OXH,x
	adc #0
	cmp #2
	bcs .kskip
	lda SB_OYH,x
	inc a
	cmp #3
	bcs .kskip
	lda O_DT,x
	bpl .kact
.kskip:	lda O_DT,x
	beq .knx
	stz O_DT,x
	stz O_DT+$44,x
	stz O_OFF,x
	stz O_OFF+$44,x
	cpx #16
	bcs .knx
	stz O_VFR,x
.knx:	dex
	bpl .klp
	rts

.kact:
	stx SB_K
	; World X -> SB_DXH:SB_DXL
	lda SB_OXL,x
	clc
	adc SB_CAMX
	sta SB_DXL
	lda SB_OXH,x
	adc SB_CAMX+1
	sta SB_DXH
	; World Y -> SB_DYH:SB_DYL
	lda SB_OYL,x
	clc
	adc SB_CAMY
	sta SB_DYL
	lda SB_OYH,x
	adc SB_CAMY+1
	sta SB_DYH

	lda O_DT,x
	sta SB_SIGN
	and #$3F
	sta O_DT,x
	bne .kdelta
	lda #$40
	sta SB_SIGN

.kdelta:
	cly                     ; Y=0: X axis (O_WL/WH, SB_DXL/H); Y=2: Y axis (O_WL/WH+$44, SB_DYL/H)
.kdl:	lda SB_DXL,y
	pha
	sec
	sbc O_WL,x
	sta SB_DXL,y
	pla
	sta O_WL,x
	lda SB_DXH,y
	pha
	sbc O_WH,x
	sta SB_DXH,y
	pla
	sta O_WH,x
	tya
	bne .kd_done
	txa
	clc
	adc #$44
	tax
	ldy #2
	bra .kdl
.kd_done:
	ldx SB_K

	; Cross-axis snap checks
	lda SB_SIGN
	and #$40
	bne .go_snap
	lda SB_AHIT
	beq .rngx
	ldy <$85
	lda SB_OXL,x
	sec
	sbc SB_OXL,y
	pha
	lda SB_OXH,x
	sbc SB_OXH,y
	sta SB_TMP
	pla
	clc
	adc #23
	tay
	lda SB_TMP
	adc #0
	bne .rngx
	cpy #47
	bcs .rngx
.go_snap:
	jmp .ksnap

.rngx:	; dwx in [-32..+32] iff 0 <= (dwx + 32) < 65; |dwx|==32 also requires O_DT[x] <= 8
	lda SB_DXL
	clc
	adc #32
	tay
	lda SB_DXH
	adc #0
	bne .go_snap
	cpy #65
	bcs .go_snap
	tya
	bit #$3F
	bne .rngy
.chk32:	lda O_DT,x
	cmp #9
	bcs .go_snap

.rngy:	; dwy in [-16..+16] iff 0 <= (dwy + 16) < 33
	lda SB_DYL
	clc
	adc #16
	tay
	lda SB_DYH
	adc #0
	bne .go_snap
	cpy #33
	bcs .go_snap

	; Run shared 8-bit Q5.2 axis smoother for X (slot k) and Y (slot k+$44)
	lda SB_DXL
	jsr up_axis
	txa
	clc
	adc #$44
	tax
	lda SB_DYL
	jsr up_axis
	ldx SB_K

	cpx #16
	bcs .go_nx
	lda SB_SCENE
	cmp #24
	bne .go_nx
	lda SB_OYL,x
	eor #8
	ora SB_OYH,x
	bne .spclr
	lda SB_OFR,x
	cmp #16
	bcc .spclr
	cmp #24
	bcs .spclr

	lda S_FR,x
	bne .schk
	lda SB_OFR,x
	sta S_FR,x
.s7:	lda #7
	sta S_DT,x
	stz O_VFR,x
	bra .go_nx

.schk:	lda SB_OFR,x
	cmp S_FR,x
	beq .ssame
	sta S_FR,x
	stz S_DT,x
	ldy O_VFR,x
	bne .sstep              ; (S_DT was just cleared: an even count, so the frame advances)
	sta O_VFR,x             ; sync first frame cleanly without immediate double-advance
	bra .sinc
.ssame:	lda S_DT,x
	cmp #6
	bcs .s7
	lsr a                   ; odd counts hold the frame (30 Hz)
	bcs .sinc
.sstep:	lda O_VFR,x
	inc a
	and #7
	ora #16
	sta O_VFR,x
.sinc:	inc S_DT,x
	inc smact
	bra .go_nx
.spclr:	stz S_FR,x
	stz S_DT,x
	stz O_VFR,x
.go_nx:	jmp .knx
; Snap: drop all lag and lead, both axes, and restart the pass counters
.ksnap:	stz O_LAG,x
	stz O_LAG+$44,x
	stz O_LEAD,x
	stz O_LEAD+$44,x
	stz O_OFF,x
	stz O_OFF+$44,x
	lda #16
	sta O_DT,x
	sta O_DT+$44,x
	cpx #16
	bcs .go_nx
	bra .spclr

	.db 32
rtab:	.db 32, 16, 11, 8, 7, 6, 5, 4, 4, 4, 3, 3, 3, 3, 3, 2

; ---------------------------------------------------------------- shared axis update (X = axis slot, A = signed dw)
up_axis:
	sta SB_DW
	lda O_DT,x
	sta SB_PREVDT
	clc
	adc SB_DP
	cmp #25
	bcc .dtok
	lda #24
.dtok:	sta O_DT,x
	lda SB_DW
	bne .u_nz
	lda O_LAG,x
	ora O_LEAD,x
	bne .godec
.zoff:	stz O_OFF,x             ; no lag and no lead: no offset
	rts
.godec:	jmp .decay
.u_nz:	bpl .pos
	eor #$FF
	inc a
.pos:	sta SB_ADW
	cmp #6
	bcs .hop
	stz O_LAG,x             ; |dw| < 6: native fine step passes straight through
	stz O_LEAD,x
	bra .zoff

.hop:	lda SB_DP
	sta O_DT,x
	lda O_LAG,x
	beq .chkld
	eor SB_DW
	bmi .rev
.chkld:	lda O_LEAD,x
	beq .nudge
	eor SB_DW
	bpl .nudge
.rev:	stz O_LAG,x
	stz O_LEAD,x
	bra .rate

.nudge:	lda SB_PREVDT
	cmp #16
	bcs .rate
	lda O_LEAD,x
	ldy SB_DW
	bmi .nneg
	cmp #3
	beq .rate
	inc a
	bra .nset
.nneg:	cmp #$FD
	beq .rate
	dec a
.nset:	sta O_LEAD,x

.rate:	lda SB_PREVDT
	cmp #17
	bcc .dt2
	lda #16
.dt2:	tay
	lda rtab-1,y
	sta SB_TMP
	lda SB_ADW
	clc
	adc #4                  ; mult = (abs_dw + 4) >> 3 in [1..4]
	lsr a
	lsr a
	lsr a
	tay
	cla
.rmul:	clc
	adc SB_TMP
	dey
	bne .rmul
	cmp #65
	bcc .rset2
	lda #64
.rset2:	sta O_RATE,x

	; O_LAG,x = clamp(O_LAG,x + dw * 4, -127, +127); |dw| <= 32 so dw*4 high byte is 0 or $FF, sum in [-255..+255]
	cly
	lda O_LAG,x
	bpl .lp
	dey
.lp:	lda SB_DW
	asl a
	asl a
	clc
	adc O_LAG,x
	pha
	tya
	ldy SB_DW
	bpl .sp
	dec a
.sp:	adc #0
	bmi .chkmin
	pla
	bpl .lok
	lda #$7F
	bra .lok
.chkmin:
	pla
	cmp #$81
	bcs .lok
	lda #$81
.lok:	sta O_LAG,x

.decay:	ldy SB_DP
	lda O_LAG,x
	beq .dlead
	bmi .dneg
.dp_pos:
	sec
	sbc O_RATE,x
	bcc .zlag
	beq .zlag
	dey
	bne .dp_pos
	bra .slag
.dneg:	clc
	adc O_RATE,x
	bcs .zlag
	dey
	bne .dneg
	bra .slag
.zlag:	cla
.slag:	sta O_LAG,x

.dlead:	lda O_DT,x
	cmp #16
	bcc .pub
	lda O_LEAD,x
	beq .pub
	bmi .dlneg
	dec a
	bra .slead
.dlneg:	inc a
.slead:	sta O_LEAD,x

.pub:	lda O_LAG,x
	bpl .ppos
	eor #$FF
	inc a
.ppos:	clc
	adc #2                  ; nearest-pixel rounding: (abs_lag + 2) >> 2
	lsr a
	lsr a
	ldy O_LAG,x
	bmi .padd
	eor #$FF
	inc a
.padd:	clc
	adc O_LEAD,x
	sta O_OFF,x
	beq .prts
	inc smact
.prts:	rts
