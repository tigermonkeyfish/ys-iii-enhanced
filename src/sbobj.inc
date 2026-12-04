

SB_AREA   = $2F9C
SB_SCENE  = $207C
SB_LOCK   = $2025
SB_WIN    = $36D6
SB_MENUST = $3799
SB_PASS   = $339F
SB_CAMX   = $2D0C
SB_CAMY   = $2D0E
SB_ENTSL  = $2736
SB_ENTFL  = $29D6
SB_ENTST  = $2B56
SB_OFR    = $3053
SB_OCLS   = $3097
SB_OXL    = $30DB
SB_OXH    = $311F
SB_OYL    = $3163
SB_OYH    = $31A7

P2_RUN    = $C800               ; 2-byte sig ($A5, $5A) + jmp p2_pass ($C802) + p2_clr ($C805)
P2_ENT    = $C802
P2_CLR    = $C805
P2_QBAK1  = $9A00               ; $6A:$1A00..$1BFF mapped at MPR4 (512 B)
P2_QBAK2A = $8780               ; $6F:$0780/$0F80/$1780/$1F80 mapped at MPR4 (4 x 128 = 512 B)
P2_QBAK2B = $8F80
P2_QBAK2C = $9780
P2_QBAK2D = $9F80

SB_BSS    = $CC00
O_WL      = $CC00               ; $88: prev world lo (+0 X, +$44 Y)
O_WH      = $CC88               ; $88: prev world hi
O_LAG     = $CD10               ; $88: signed Q5.2 lag clamped [-127..+127] (1/4 px units)
O_RATE    = $CD98
O_DT      = $CE20
O_LEAD    = $CEA8               ; $88: signed centered lead [-3..+3] px
O_OFF     = $CF30               ; $88: published signed px shift (O_OX = +0, O_OY = +$44)
S_FR      = $CFB8               ; $10: Dulan sword last $3053,x (0 = uninit)
S_DT      = $CFC8               ; $10: passes since $3053,x changed
O_VFR     = $CFD8

SB_DP     = $CFE8
SB_DXL    = $CFE9
SB_DXH    = $CFEA
SB_DYL    = $CFEB
SB_DYH    = $CFEC
SB_TMP    = $CFED
SB_PREVDT = $CFEE
SB_AHIT   = $CFEF
SB_K      = $CFF0
SB_DW     = $CFF1
SB_ADW    = $CFF2
SB_SIGN   = $CFF3

; --- Persistent scalars inside SBPART (survive tai BSS reset; Quarry never writes SBPART; smon lives in disc_boot RUN2) ---
in_17:	.db 0
last_sc:	.db $FF
last_ar:	.db $FF
last_ps:	.db 0

; Check Part B signature ($A5, $5A)
p2_ok:	lda P2_RUN
	cmp #$A5
	bne .p2n
	lda P2_RUN+1
	cmp #$5A
.p2n:	rts

; Called at top of xl / xd and qho handoff via XR (MPR6 = SBANK, preserves X and Y)
sb_sync:
	lda in_17
	bne sb_rest
	jsr p2_ok
	bne sb_rest
	rts

sb_enter17:
	lda in_17
	bne .s17x
	jsr p2_ok
	beq sb_mkbak
	inc in_17
.s17x:	rts

sb_mkbak:
	lda #2
	bra sb_cp
sb_rest:
	cla
sb_cp:	sta in_17
	phx
	phy
	tax                     ; X = 2 (bak at .t+3..4) for backup, 0 (bak at .t+1..2) for restore
	tma #4
	pha
	txa
	eor #2
	tay                     ; Y = run ptr offset (0 for backup, 2 for restore)
	stz .t + 1
	stz .t + 3
	lda #>P2_QBAK1
	sta .t + 2,x
	lda #>P2_RUN
	sta .t + 2,y
	lda #$6A
	tam #4
	ldy #16
	jsr .chunks
	lda #$6F
	tam #4
	lda #>P2_QBAK2A
	sta .t + 2,x
.fblk:	lda #$80
	sta .t + 1,x
	ldy #4
	jsr .chunks
	lda .t + 2,x
	clc
	adc #7
	sta .t + 2,x
	cmp #$A5
	bcc .fblk
	pla
	tam #4
	ply
	plx
	rts

.chunks:
.t:	tii $FFFF, $FFFF, 32
	phx
	ldx #2
.ca:	lda .t + 1,x
	clc
	adc #32
	sta .t + 1,x
	bcc .c1
	inc .t + 2,x
.c1:	dex
	dex
	bpl .ca
	plx
	dey
	bne .chunks
	rts

sbobj_pass:
	phx
	phy
	lda curmod
	cmp #WIDE
	bne .not17
	jsr sb_enter17
	bra .off

.not17:	jsr sb_sync

	lda SB_LOCK
	bit #$08
	bne .off
	lda SB_MENUST
	bne .off
	lda SB_AREA
	ldy SB_SCENE
	cmp #32
	bcc .lo
	cmp #40
	bcc .act
	cmp #46
	beq .act
	bne .off
.lo:	cmp #16
	bne .chk18
	tya
	beq .act
	bne .off
.chk18:	cmp #18
	beq .act
	cmp #24
	beq .sc
	cmp #26
	bne .off
.sc:	cpy #18
	bcc .off
	cpy #19
	bne .sc19ok
	ldx curmod
	cpx #$73
	bne .off
.sc19ok:
	cpy #28
	bcc .act
	cpy #30
	bcc .off
	cpy #34
	bcc .act
.off:	stz smon
	stz smact
.done:	ply
	plx
	rts

.act:	ldx smon
	beq .rst
	cmp last_ar
	bne .rst
	cpy last_sc
	beq .same
.rst:	sta last_ar
	sty last_sc
	lda #1
	sta smon
	jsr P2_CLR
	lda SB_PASS
	dec a
	sta last_ps
.same:	lda SB_PASS
	tay
	sec
	sbc last_ps
	beq .done
	sty last_ps
	cmp #5
	bcc .dpok
	lda #4
.dpok:	sta SB_DP
	lda FRAMES
	jsr sb_df1
	bcc .do_p2
	ldx smact
	bne .do_p2
	ldx SB_WIN
	bne .done
.do_p2:	jsr P2_ENT
	bra .done

; ---------------------------------------------------------------- per-slot emit offset (X = slot, preserves X and Y, writes frame to sfr)
sbobj_slot:
	php
	lda SB_OFR,x
	sta sfr
	lda O_OFF,x
	beq .sy
	bpl .sxp
	dec <$05
.sxp:	clc
	adc <$04
	sta <$04
	bcc .sy
	inc <$05
.sy:	lda O_OFF+$44,x
	beq .sfr
	bpl .syp
	dec <$07
.syp:	clc
	adc <$06
	sta <$06
	bcc .sfr
	inc <$07
.sfr:	cpx #16
	bcs .srts
	lda O_VFR,x
	beq .srts
	sta sfr
.srts:	plp
	rts

