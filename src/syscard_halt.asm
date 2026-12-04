; The boot test, and the screen shown when the required card RAM ($68 / $1AFF) is absent. Our own code, and our own font (font.inc).
; The stub's bootchk reads it into RAM at $A000 at the card's handover. With the required hardware present it copies stub bank parts and hands over;
; without it, it shows the message and never returns: it needs only the VDC, the VCE and RAM, interrupts masked, the sound off, the CPU in a loop.

BAT_SP   = $0100        ; BAT word of a space: palette 0, tile $100 (VRAM $1000)
P        = $F8          ; (zero page, the card's CD arguments: nothing reads them again)
Q        = $FA          ; (zero page, scratch pointer before cmload/preload)
	.ifndef AUTOPLAY
AUTOPLAY = 0
APSEC    = 0
APN      = 0
	.endif
	.include "haltsyms.inc"  ; (mkdisc, from the stub's symbols) SBOK: sbok's address; SBANK; SBGO: the stub bank's sbgo

	.bank 0
	.org $A000
	jmp boot                ; (the stub tests this JMP: it arrived)

boot:	lda #$68
	tam #6
	lda #$A5
.t:	sta $C000
	cmp $C000
	bne halt
	eor #$FF
	bpl .t
	jmp splash_boot

halt:	sei
	csh
	lda #$07
	sta $1402
	stz $0C01
	lda $0000               ; (any VDC status flag read away)
	ldx #5                  ; the six sound channels off
.psg:	stx $0800
	stz $0804
	stz $0805
	dex
	bpl .psg
	stz $0801
	st0 #5                  ; the display off while VRAM is written
	st1 #0
	st2 #0
	lda #$04
	sta $0400
	cly                     ; the registers, from the table
.reg:	lda vdcregs,y
	bmi .regx
	sta $0000
	lda vdcregs + 1,y
	sta $0002
	lda vdcregs + 2,y
	sta $0003
	iny
	iny
	iny
	bra .reg
.regx:
	stz $0402               ; the colours: 0 black, 1 white; the border (sprite colour 0) black
	stz $0403
	stz $0404
	stz $0405
	lda #$FF
	sta $0404
	lda #$01
	sta $0405
	stz $0402
	sta $0403
	stz $0404
	stz $0405
	stz <P                  ; the BAT, all spaces
	stz <P + 1
	jsr mawr
	ldx #4                  ; 4 x 256 words
	cly
.bat:	st1 #LOW(BAT_SP)
	st2 #HIGH(BAT_SP)
	dey
	bne .bat
	dex
	bne .bat
	stz <P                  ; the font at tile $100: plane 0 from the glyph, the other three empty
	lda #$10
	sta <P + 1
	jsr mawr
	lda #LOW(font)
	sta <P
	lda #HIGH(font)
	sta <P + 1
	ldx #64
.gl:	ldy #8
.row:	lda [P]
	sta $0002
	st2 #0
	inc <P
	bne .r1
	inc <P + 1
.r1:	dey
	bne .row
	ldy #8
.pad:	st1 #0
	st2 #0
	dey
	bne .pad
	dex
	bne .gl
	clx
.ln:	lda text,x
	cmp #$FF
	beq .show
	sta <P
	lda text + 1,x
	sta <P + 1
	jsr mawr
	inx
	inx
.ch:	lda text,x
	beq .eol
	sec
	sbc #$20
	sta $0002
	st2 #HIGH(BAT_SP)
	inx
	bra .ch
.eol:	inx
	bra .ln
.show:	st0 #5                  ; background only: no interrupt sources
	st1 #$80
	st2 #0
.h:	bra .h

mawr:	st0 #0                  ; VRAM write address = P; register select left on the data port
	lda <P
	sta $0002
	lda <P + 1
	sta $0003
	st0 #2
	rts

vdcregs:	.db $06, $00, $00       ; RCR off
	.db $07, $00, $00       ; BXR
	.db $08, $00, $00       ; BYR
	.db $09, $00, $00       ; MWR: 32 x 32
	.db $0A, $02, $02       ; HSR
	.db $0B, $1F, $04       ; HDR: 256 wide
	.db $0C, $02, $0F       ; VPR
	.db $0D, $EF, $00       ; VDW: 240 lines
	.db $0E, $F6, $00       ; VCR
	.db $0F, $00, $00       ; DCR
	.db $FF

; row r, column c: VRAM word r * 32 + c
LINE	.macro
	.dw \1 * 32 + \2
	.db \3, 0
	.endm

text:	LINE 11, 1, "SUPER SYSTEM CARD 3.0 REQUIRED"
	LINE 13, 3, "(OR DUO / ARCADE CARD PRO)"
	LINE 17, 7, "PLEASE SWITCH OFF"
	.db $FF

font:	.include "font.inc"

; ---------------------------------------------------------------- the preload (mkdisc PRELOAD, the quarry's "preload": quarry-entry-black)
	.if PRELOAD
	.org $A800
preload:	lda #$AC                ; (the quarry's resident area of the stub bank, the slot's $C00-$FFF: mkdisc SBRA; MPR6 = SBANK)
	ldx #$C0
	ldy #$04
	jsr cp_tii
	.if C6SEC
	jsr cdet
	.endif
	stz .e
	tma #3
	pha
	tma #4
	pha
	stz <$FC
	lda #>QSEC
	sta <$FD
	lda #<QSEC
	sta <$FE
	lda #3
	sta <$FF
	lda #$69
	sta <$FA
	lda #MSEC + 4 - QSEC
	sta <$F8
	jsr $E009
	ora .e
	sta .e
	lda #$69                ; the quarry's: bank $69 whole
	tam #3
	lda #QBANK
	tam #4
	lda #$60
	ldx #$80
	ldy #$20
	jsr cp_tii
	lda #MBANK              ; the mine's: from (MSEC - QSEC) * 2 KB on
	tam #4
	lda #$69 + (MSEC - QSEC) / 4
	tam #3
	lda #$60 + ((MSEC - QSEC) & 3) * 8
	ldx #$80
	ldy #$20 - ((MSEC - QSEC) & 3) * 8
	jsr cp_tii
	.if ((MSEC - QSEC) & 3)
	lda #$69 + (MSEC - QSEC) / 4 + 1
	tam #3
	lda #$60
	ldx #$80 + $20 - ((MSEC - QSEC) & 3) * 8
	ldy #((MSEC - QSEC) & 3) * 8
	jsr cp_tii
	.endif
	lda #$69
	tam #3
	lda #$6A
	tam #4
	lda #<CSEC
	ldx #>CSEC
	ldy #6
	.if C6SEC
	lda CTIER
	beq .r6
	ldy #8
.r6:	lda #<CSEC
	.endif
	jsr .rd6
	lda #CBK
	tam #6
	lda #$60
	ldx #$D0
	ldy #$10
	jsr cp_tii
	lda #C4BK
	tam #6
	lda #$70
	ldx #$D0
	ldy #$10
	jsr cp_tii
	lda #C5BK
	tam #6
	lda #$80
	ldx #$D0
	ldy #$10
	jsr cp_tii
	lda #SBANK
	tam #6
	.if C6SEC
	lda CTIER
	beq .nc
	lda .e
	bne .nc0
	stz $1A35
	stz $1A36
	.if (C6LEN & 255)
	.fail
	.endif
	lda #$90
	ldy #HIGH(C6LEN)
	jsr cp_tia3
	.if C7SEC
	lda #<C7SEC
	ldx #>C7SEC
	ldy #2
	jsr .rd
	lda .e
	bne .nc0
	stz $1A35
	lda #$10
	sta $1A36
	.if (C7LEN & 255)
	.fail
	.endif
	lda #$80
	ldy #HIGH(C7LEN)
	jsr cp_tia3
	.endif
	.if C8SEC
	lda #<C8SEC             ; (quarry-bridge-setup: the third overlay, the bridge's set-up and builder, to C6CH:2000)
	ldx #>C8SEC
	ldy #2
	jsr .rd
	lda .e
	bne .nc0
	stz $1A35
	lda #$20
	sta $1A36
	.if (C8LEN & 255)
	.fail
	.endif
	lda #$80
	ldy #HIGH(C8LEN)
	jsr cp_tia3
	.endif
	.if PGSEC
	lda PGFLAG
	beq *+5
	jsr .pgl
	.endif
	bra .nc
.nc0:	stz CTIER
.nc:
	.endif
	lda .e                  ; (a read failed: nothing marked, the stub reads them at the entry as before)
	bne .x
	lda #1
	sta DL + QROW
	sta DL + MROW
	lda #QBANK
	tam #4
	lda DGEN
	sta MGENA
.x:	pla
	tam #4
	pla
	tam #3
	rts
.rd:	pha
	lda #$80
	bra .r
.rd6:	pha
	lda #$60
.r:	sta <$FB
	pla
	sta <$FE
	stx <$FD
	sty <$F8
	stz <$FC
	stz <$FA
	lda #1
	sta <$FF
	jsr $E009
	ora .e
	sta .e
	rts
	.if PGSEC
.pgl:	lda #<PGDIR
	ldx #>PGDIR
	ldy #1
	jsr .rd
	lda .e
	beq *+5
	jmp .pgn
	ldx #6
.pm:	lda $8000,x
	cmp .pgm,x
	beq *+5
	jmp .pgn
	dex
	bpl .pm
	tii $8007, .pgd, 129
	lda #<(PGDIR + 1)
	sta .ps
	lda #>(PGDIR + 1)
	sta .ps + 1
	clx
.sg:	stx .pi
	lda .pgd + 1,x
	sta $1A02
	sta $1A12
	lda .pgd + 2,x
	sta $1A03
	sta $1A13
	lda .pgd + 3,x
	sta $1A04
	sta $1A14
	lda .pgd + 4,x
	sta .pn
	sta .pv
.ch:	lda .pn                 ; up to 56 sectors a read (one command: a drive pays a seek for each), into banks $69-$76 by cd_read's
	cmp #57                 ; bank mode (free at power-on: the modules' banks are filled, nothing else is yet), then each bank
	bcc .c4
	lda #56
.c4:	sta .pc
	sta .pk
	sta <$F8
	stz <$FC
	lda .ps + 1
	sta <$FD
	lda .ps
	sta <$FE
	lda #3
	sta <$FF
	lda #$69
	sta <$FA
	sta .pb
	jsr $E009
	ora .e
	sta .e
	beq *+5
	jmp .pgn
	jsr sp_tick             ; keep 16-bit VBlank count from wrapping during multi-chunk store reads
.wb:	lda .pb
	tam #4
	ldy #4
	lda .pk
	cmp #4
	bcs .w4
	tay
.w4:	sty .pt
	tya
	asl a
	asl a
	asl a
	tay
	jsr cp_tia0
	inc .pb
	lda .pk
	sec
	sbc .pt
	sta .pk
	bne .wb
	lda .ps
	clc
	adc .pc
	sta .ps
	bcc *+5
	inc .ps + 1
	lda .pn
	sec
	sbc .pc
	sta .pn
	bne .ch
	stz .s
	stz .s + 1
.sp:	lda #8
	sta .pc
.pg:	cla
	clc
	cly
.sb:	adc $1A10
	iny
	bne .sb
	adc #0
	clc
	adc .s
	sta .s
	clc
	adc .s + 1
	sta .s + 1
	dec .pc
	bne .pg
	dec .pv
	bne .sp
	ldx .pi
	lda .s
	cmp .pgd + 5,x
	beq *+5
	jmp .pgn
	lda .s + 1
	cmp .pgd + 6,x
	beq *+5
	jmp .pgn
	txa
	clc
	adc #8
	tax
	dec .pgd
	beq *+5
	jmp .sg
	lda #<PGSEC
	ldx #>PGSEC
	ldy #1
	jsr .rd
	lda .e
	beq *+5
	jmp .pgn
	tii $8000, PGA, PGALEN
	tii $8000 + PGALEN, PGB, PGBLEN
	lda #$80
	sta BS_P5
	lda #$10
	sta BS_PB
	stz BS_LK
.pgn:	stz .e                  ; (a failed read here marks nothing: the modules are in)
	rts
	.endif
PGFLAG     = $ABFF
.e:	.db 0
	.if PGSEC
.pgm:	.db 'Y', '3', 'P', 'G', 1, <PGKEY, >PGKEY
.pgd       = $A400
.ps:	.dw 0
.pi:	.db 0
.pn:	.db 0
.pv:	.db 0
.pc:	.db 0
.pk:	.db 0
.pb:	.db 0
.pt:	.db 0
.s:	.dw 0
	.endif
	.if C6SEC
cdet:	stz CTIER
	lda $1AFF
	cmp #$51
	bne .n
	lda #$5A
	sta $1A32
	cmp $1A32
	bne .n
	lda #$A5
	sta $1A32
	cmp $1A32
	bne .n
	ldx #$30
.p:	stz $1A02,x
	stz $1A03,x
	stz $1A04,x
	stz $1A05,x
	stz $1A06,x
	lda #1
	sta $1A07,x
	stz $1A08,x
	lda #$11
	sta $1A09,x
	txa
	sec
	sbc #$10
	tax
	bpl .p
	lda #C6CH
	sta $1A34
	lda #3
	sta $1A39
	inc CTIER
.n:	rts
cp_tia3:
	sta .t3 + 2
.t3:	tia $8000, $1A30, $0100
	inc .t3 + 2
	dey
	bne .t3
	rts
	.endif
; Y pages ($100 bytes each, ~3.4 lines: VBlank IRQ never delayed into active display) from A:$00 to X:$00
cp_tii:	sta .ti + 2
	stx .ti + 4
.ti:	tii $6000, $8000, $0100
	inc .ti + 2
	inc .ti + 4
	dey
	bne .ti
	rts
	.endif

	.if CMSEC
	.if PRELOAD = 0
	.org $A800
	.endif
cmload:	lda $1AFF
	cmp #$51
	bne .x
	lda #$5A
	sta $1A02
	cmp $1A02
	bne .x
	tma #3
	pha
	tma #4
	pha
	stz <$FC
	lda #HIGH(CMSEC)
	sta <$FD
	lda #LOW(CMSEC)
	sta <$FE
	lda #3
	sta <$FF
	lda #CMSTG
	sta <$FA
	lda #CMN * 4
	sta <$F8
	jsr $E009
	cmp #0
	bne .r
	stz $1A02
	stz $1A03
	lda #CMADDR
	sta $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	lda #CMSTG
	ldx #CMN
.w:	tam #4
	ldy #$20
	jsr cp_tia0
	inc a
	dex
	bne .w
.r:	pla
	tam #4
	pla
	tam #3
.x:	rts
	.endif
	.if PRELOAD | CMSEC | AUTOPLAY
cp_tia0:
	pha
	lda #$80
	sta .t0 + 2
.t0:	tia $8000, $1A00, $0100
	inc .t0 + 2
	dey
	bne .t0
	pla
	rts
	.endif

	.org $B400
SP_HOLD  = 150          ; minimum splash display duration in VBlanks (~2.5 s at 60 Hz)
FRAMES   = $2241        ; System Card VBlank counter (incremented by BIOS IRQ1)

SPLINE	.macro
	.dw \1 * 64 + \2
	.db \3, 0
	.endm

splash_boot:
	stz AP_EN
	stz sp_arc
	.if AUTOPLAY
	stz sp_ap_req
	.endif
	lda $1AFF
	cmp #$51
	bne .noarc
	lda #$5A
	sta $1A32
	cmp $1A32
	bne .noarc
	eor #$FF
	sta $1A32
	cmp $1A32
	bne .noarc
	inc sp_arc
.noarc:
	lda #SBANK              ; copy stub bank parts in 256B pages so VBlank IRQ is never delayed
	tam #6
	lda #$A4
	ldx #$C4
	jsr sp_cp4
	lda #$B0
	ldx #$C8
	jsr sp_cp4
	lda #1
	sta SBOK

	; Wait for VBlank, blank display (keeping VBlank IRQ enabled), switch to 320x240 40-col
	jsr sp_wvbl
	sei
	lda #$08                ; BG off, sprites off, VBlank IRQ on
	jsr sp_setcr
	lda #$01
	sta $0400
	ldx #LOW(vdcregs320)
	ldy #HIGH(vdcregs320)
	jsr sp_vdc
	stz $0402
	stz $0403
	stz $0404
	stz $0405
	lda #$FF
	sta $0404
	lda #$01
	sta $0405
	stz $0402
	sta $0403
	stz $0404
	stz $0405
	cli

	jsr sp_clrbat

	; Upload font at tile $100: 64 glyphs ($20-$5F from devfont.inc), 1 blank ($60), 26 lowercase ($61-$7A)
	stz <P
	lda #$10
	sta <P + 1
	jsr sp_mawr
	lda #LOW(font)
	sta <P
	lda #HIGH(font)
	sta <P + 1
	ldx #64
	jsr sp_glyphs
	sei
	ldy #16                 ; blank tile $140 for ASCII $60 (`)
.g60:	st1 #0
	st2 #0
	dey
	bne .g60
	cli
	lda #LOW(font_lc)
	sta <P
	lda #HIGH(font_lc)
	sta <P + 1
	ldx #26
	jsr sp_glyphs

	lda sp_arc
	bne .tfull
	lda #LOW(sp_txt_lim)
	sta <Q
	lda #HIGH(sp_txt_lim)
	sta <Q + 1
	bra .tdraw
.tfull:	lda #LOW(sp_txt_full)
	sta <Q
	lda #HIGH(sp_txt_full)
	sta <Q + 1
.tdraw:	jsr sp_text

	; Show splash on next VBlank (BXR = 4 for Found so both odd-length lines center to the pixel)
	jsr sp_wvbl
	sei
	lda #7
	sta <$F7
	sta $0000
	lda sp_arc
	beq .bx0
	lda #4
.bx0:	sta $0002
	stz $0003
	lda #$88                ; BG on, sprites off, VBlank IRQ on
	jsr sp_setcr
	lda #2
	sta <$F7
	sta $0000
	lda FRAMES
	sta sp_last
	stz sp_el
	stz sp_el + 1
	cli

	.if CMSEC
	lda sp_arc
	beq .nocm
	jsr cmload
	jsr sp_tick
.nocm:
	.endif
	.if PRELOAD
	jsr preload
	jsr sp_tick
	.endif

	; Hold splash until SP_HOLD (150) VBlanks (~2.5 s) have elapsed; SELECT+II arms hidden Autoplay
.hold:	jsr sp_tick
	.if AUTOPLAY
	lda sp_arc
	beq .noap
	bit AP_EN
	bmi .noap
	lda sp_ap_req
	beq .noap
	lda #$80
	sta AP_EN               ; arm hidden Autoplay + Virtual BRAM for this session
	jsr apload
	jsr sp_tick
	lda #LOW(sp_txt_ap)
	sta <Q
	lda #HIGH(sp_txt_ap)
	sta <Q + 1
	jsr sp_text
	lda sp_el + 1
	bne .ap_ext
	lda sp_el
	cmp #(SP_HOLD - 60)
	bcc .noap
.ap_ext:
	stz sp_el + 1
	lda #(SP_HOLD - 60)
	sta sp_el
.noap:
	.endif
	lda sp_el + 1
	bne .hdone
	lda sp_el
	cmp #SP_HOLD
	bcc .hold
.hdone:

	jsr sp_wvbl
	sei
	lda #$08                ; BG off, sprites off, VBlank IRQ on
	jsr sp_setcr
	stz $0402
	stz $0403
	stz $0404
	stz $0405
	stz $0404
	stz $0405
	stz $0402
	lda #$01
	sta $0403
	stz $0404
	stz $0405
	lda #$04
	sta $0400
	ldx #LOW(vdcregs)
	ldy #HIGH(vdcregs)
	jsr sp_vdc
	cli

	jsr sp_clrbat
	stz <P
	lda #$10
	sta <P + 1
	jsr sp_mawr
	ldx #91
.clrf:	sei
	ldy #16
.clrf1:	st1 #0
	st2 #0
	dey
	bne .clrf1
	cli
	dex
	bne .clrf

	jsr sp_wvbl
	sei
	lda #$88
	jsr sp_setcr
	lda #2
	sta <$F7
	sta $0000
	cli
	lda #$40                ; the execute address, as the untouched disc's
	sta <$08
	stz <$07
	lda #$53
	sta <$F8
	lda #$40
	sta <$F9
	sta <$FC
	lda #$4C
	sta <$FA
	stz <$FB
	lda #$84
	jmp SBGO

; Copy 4 pages (1024B) from A:$00 to X:$00 in 256B chunks
sp_cp4:	sta .t + 2
	stx .t + 4
	ldy #4
.t:	tii $A400, $C400, $0100
	inc .t + 2
	inc .t + 4
	dey
	bne .t
	rts

	.if AUTOPLAY
apload:	tma #3
	pha
	tma #4
	pha
	stz $1A09
	stz $1A02
	lda #$C0
	sta $1A03
	stz $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	lda #LOW(APSEC)
	sta ap_sec
	lda #HIGH(APSEC)
	sta ap_sec + 1
	lda #APN
	sta ap_rem
.lp:	lda ap_rem
	beq .r
	cmp #4
	bcc .c1
	lda #4
.c1:	sta ap_chk
	stz <$FC
	lda ap_sec + 1
	sta <$FD
	lda ap_sec
	sta <$FE
	lda #3
	sta <$FF
	lda #$69
	sta <$FA
	lda ap_chk
	sta <$F8
	jsr $E009
	cmp #0
	bne .r
	lda #$69
	tam #4
	lda ap_chk
	asl a
	asl a
	asl a
	tay
	jsr cp_tia0
	lda ap_sec
	clc
	adc ap_chk
	sta ap_sec
	bcc .s1
	inc ap_sec + 1
.s1:	lda ap_rem
	sec
	sbc ap_chk
	sta ap_rem
	bra .lp
.r:	pla
	tam #4
	pla
	tam #3
	rts
ap_sec:	.dw 0
ap_rem:	.db 0
ap_chk:	.db 0
	.endif

sp_wvbl:
	lda FRAMES
.w:	cmp FRAMES
	beq .w
	rts

; Accumulate elapsed VBlanks since sp_last into 16-bit sp_el
sp_tick:
	.if AUTOPLAY
	lda $2228               ; latch SELECT ($04) + II ($02) at any point during splash / preload
	and #$06
	cmp #$06
	bne .no_rq
	lda #1
	sta sp_ap_req
.no_rq:
	.endif
	lda FRAMES
	tax
	sec
	sbc sp_last
	beq .x
	stx sp_last
	clc
	adc sp_el
	sta sp_el
	bcc .x
	inc sp_el + 1
.x:	rts

sp_setcr:
	sta <$F3
	stz <$F4
	ldx #5
	stx <$F7
	stx $0000
	sta $0002
	stz $0003
	rts

; Load (reg, lo, hi) VDC register table at X/Y until $FF, updating <$F7 (caller holds SEI)
sp_vdc:	stx <P
	sty <P + 1
	cly
.l:	lda [P],y
	bmi .x
	sta <$F7
	sta $0000
	iny
	lda [P],y
	sta $0002
	iny
	lda [P],y
	sta $0003
	iny
	bra .l
.x:	rts

; IRQ-safe MAWR = P, register select left on VWR (#2) with <$F7 synced
sp_mawr:
	sei
	stz <$F7
	stz $0000
	lda <P
	sta $0002
	lda <P + 1
	sta $0003
	lda #2
	sta <$F7
	sta $0000
	cli
	rts

sp_clrbat:
	stz <P
	stz <P + 1
	jsr sp_mawr
	ldx #32
.r:	sei
	ldy #64
.c:	st1 #LOW(BAT_SP)
	st2 #HIGH(BAT_SP)
	dey
	bne .c
	cli
	dex
	bne .r
	rts

; Upload X 1bpp 8x8 glyphs from [P] into VRAM (plane 0 set, planes 1-3 zero), 1 glyph per atomic slice
sp_glyphs:
.g:	sei
	ldy #8
.row:	lda [P]
	sta $0002
	st2 #0
	inc <P
	bne .r1
	inc <P + 1
.r1:	dey
	bne .row
	ldy #8
.pad:	st1 #0
	st2 #0
	dey
	bne .pad
	cli
	dex
	bne .g
	rts

; Write list of SPLINE entries at [Q] (ending with $FF) into BAT
sp_text:
	cly
.ln:	lda [Q],y
	cmp #$FF
	beq .done
	sta <P
	iny
	lda [Q],y
	sta <P + 1
	iny
	jsr sp_mawr
	sei
.ch:	lda [Q],y
	beq .eol
	sec
	sbc #$20
	sta $0002
	st2 #HIGH(BAT_SP)
	iny
	bra .ch
.eol:	cli
	iny
	bra .ln
.done:	rts

sp_arc:	.db 0
	.if AUTOPLAY
sp_ap_req:	.db 0
	.endif
sp_last:	.db 0
sp_el:	.dw 0

vdcregs320:
	.db $06, $00, $00       ; own: RCR off
	.db $07, $00, $00       ; own: BXR
	.db $08, $00, $00       ; own: BYR
	.db $09, $10, $00       ; own: MWR 64 x 32
	.db $0A, $03, $04       ; own: HSR HSW=3 (4 chars), HDS=4 (5 chars)
	.db $0B, $27, $06       ; own: HDR HDW=$27 (40 chars = 320px), HDE=6 (7 chars)
	.db $0C, $02, $0F       ; own: VPR
	.db $0D, $EF, $00       ; own: VDW 240 lines
	.db $0E, $F6, $00       ; own: VCR
	.db $0F, $00, $00       ; own: DCR
	.db $FF

sp_txt_full:
	SPLINE 13, 11, "Arcade Card Found -"
	SPLINE 15,  5, "FULL Parallax Smoothing ENABLED"
	.db $FF

sp_txt_lim:
	SPLINE 13,  8, "Arcade Card NOT Found -"
	SPLINE 15,  7, "LIMITED Parallax Smoothing"
	.db $FF
	.if AUTOPLAY
sp_txt_ap:
	SPLINE 18,  6, "Autoplay Mode (Virtual BRAM)"
	.db $FF
	.endif

; own: 5x7 lowercase 'a'-'z' glyphs (ASCII $61-$7A), 8 rows per glyph, matching devfont.inc
font_lc:
	.db $00, $00, $38, $04, $3C, $44, $3C, $00	; own: a
	.db $40, $40, $78, $44, $44, $44, $78, $00	; own: b
	.db $00, $00, $38, $44, $40, $44, $38, $00	; own: c
	.db $04, $04, $3C, $44, $44, $44, $3C, $00	; own: d
	.db $00, $00, $38, $44, $7C, $40, $38, $00	; own: e
	.db $18, $20, $78, $20, $20, $20, $20, $00	; own: f
	.db $00, $00, $3C, $44, $44, $3C, $04, $38	; own: g
	.db $40, $40, $78, $44, $44, $44, $44, $00	; own: h
	.db $10, $00, $30, $10, $10, $10, $38, $00	; own: i
	.db $08, $00, $18, $08, $08, $08, $48, $30	; own: j
	.db $40, $40, $48, $50, $60, $50, $48, $00	; own: k
	.db $30, $10, $10, $10, $10, $10, $38, $00	; own: l
	.db $00, $00, $68, $54, $54, $54, $54, $00	; own: m
	.db $00, $00, $78, $44, $44, $44, $44, $00	; own: n
	.db $00, $00, $38, $44, $44, $44, $38, $00	; own: o
	.db $00, $00, $78, $44, $44, $78, $40, $40	; own: p
	.db $00, $00, $3C, $44, $44, $3C, $04, $04	; own: q
	.db $00, $00, $58, $64, $40, $40, $40, $00	; own: r
	.db $00, $00, $3C, $40, $38, $04, $78, $00	; own: s
	.db $20, $20, $78, $20, $20, $24, $18, $00	; own: t
	.db $00, $00, $44, $44, $44, $44, $3C, $00	; own: u
	.db $00, $00, $44, $44, $44, $28, $10, $00	; own: v
	.db $00, $00, $44, $44, $54, $54, $28, $00	; own: w
	.db $00, $00, $44, $28, $10, $28, $44, $00	; own: x
	.db $00, $00, $44, $44, $44, $3C, $04, $38	; own: y
	.db $00, $00, $7C, $08, $10, $20, $7C, $00	; own: z
