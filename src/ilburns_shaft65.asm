
FRAMES     = $2241
SCENE      = $207C
AREA       = $2F9C
LOCKB      = $2025      ; bit 3: room-change DARK span
CAMY       = $2D0E      ; camera Y (s16)
NEXTY      = $2D0A      ; native BYR operand copied to $2D06 by vblank (0 in Scene 65)
PASS       = $339F      ; renderer pass counter
LATCH      = $4AE0      ; vblank-latched PASS parity immediate
BYRLO      = $4AF6      ; flip table low bytes [parity 0, 1]
BYRHI      = $4AF8      ; flip table high bytes
ROWCNT     = $6CCF      ; renderer row counter operand: 0 on first row
ROWGAME    = $5FFF
WINDOW     = $36D6      ; 1 while menu, text box, or scripted cutscene is active
TXTPAGE    = $2BFD      ; non-zero when a dialogue/item/equip text window has allocated VRAM
MENUST     = $3799      ; non-zero on Select top menu or Save/Load screen
MENUPG     = $379B      ; $17 in play/cutscene, $21 inside Select menu & submenus
ALLOCEND   = $40B3
PHC        = $37B6      ; renderer pass counter for animation
PHASE      = $37B5      ; lava animation phase counter (+1 when PHC & 3 == 0)
CULLY      = $4D87      ; sprite bottom cull operand ($D8 at $80:4D86)
FINEOP     = $4CEC
MAPZP      = $34        ; ZP: map bank (MPR6)
PROPZP     = $59
ROOM       = 65         ; Block 38 Scene 65
MODE       = $0D        ; ZP $55 in Scene 65
PARTNER_BANK = 0        ; 0 standalone / disjoint; $7E when joined with ilburns_caves in Block 38
B0         = $FFFF      ; flip table defaults: buffer 0 (row 0), buffer 1 (row 18)
B1         = $008F
TIMER      = $0C00
VDCREG     = $F7        ; VDC register-select shadow
SPLITS     = $F3
SPLITN     = $4B4B
SATF       = $B1        ; ZP bit 1: pending SATB DMA & buffer latch
OP_NEARPTR = $6CE6      ; compositor operands (bank $81 at MPR3)
OP_NEARCOL = $6CE3
OP_NEARLO  = $6CF2
OP_NEARH0  = $6CF7
OP_NEARHI  = $6CF9
OP_MIDOFF  = $6D06
OP_MIDMASK = $6D08
OP_MIDPTR  = $6D0B
OP_MIDLO   = $6D11
OP_MIDHI   = $6D18
OP_MAWRLO  = $6C85
OP_MAWRHI  = $6C87
OP_ROWS    = $6CD1
SPROW      = $6E74      ; special-row operands ($FF none)
SMAIN      = $F7        ; stack pointer at rowent on main loop pass
SLOAD      = SMAIN - 4  ; stack pointer on room-change thread pass

POOL       = $772       ; primary contiguous VRAM pool ($772-$7FF, up to 142 tiles)
POOLN      = 141
STMAX      = 51         ; max preloaded 3-shift static classes (153 disjoint zero tiles in st_vruns)
POOLH1     = $17        ; high word of pool tile ($1000 | $0700) before carry
NMAX       = 192        ; total non-zero 4-phase classes supported (Scene 65 uses 192)
CMAPOFF    = $80        ; class map column offset in mid map rows ($80-$9F)
IMG0       = $6B        ; shifted pair images: $6B/$6C (s=2), $6D/$6E (s=4), $6F/$70 (s=6)
TSRC       = $71
WBANK      = $72        ; work bank
LBANK      = $73        ; setup+runtime: L_RUNS ($0000) & dynamic s=6 ($1000..$1FFF)

; WBANK ($72) layout
W_MMAP     = $0000      ; 2048 B: mid map copy (stages 1..3)
W_PAIRL    = $0000      ; 512 B: pair_id u (stage 4)
W_PAIRH    = $0200      ; 512 B: pair_id l (stage 4)
W_PNEXTL   = $0400      ; 512 B: hash chain next low (stage 4)
W_PNEXTH   = $0600      ; 512 B: hash chain next high (stage 4)
W_BATBUF   = $0000      ; 1088 B: 17 * 64 B fast BAT buffer (runtime)
W_T2L      = $0440      ; 74 B: preloaded static class BAT word lo (s=2)
W_T2H      = $048A      ; 74 B: preloaded static class BAT word hi (s=2)
W_T4L      = $04D4      ; 74 B: preloaded static class BAT word lo (s=4)
W_T4H      = $051E      ; 74 B: preloaded static class BAT word hi (s=4)
W_T6L      = $0568      ; 74 B: preloaded static class BAT word lo (s=6)
W_T6H      = $05B2      ; 74 B: preloaded static class BAT word hi (s=6)
W_PTL      = $0600      ; 142 B: shared pool class BAT word lo ($772+slot)
W_PTH      = $0690      ; 142 B: shared pool class BAT word hi ($17/$18)
W_SPL      = $0800      ; 256 B: static patch list BATBUF byte lo (runtime)
W_SPH      = $0900      ; 256 B: static patch list BATBUF byte hi (runtime, $60..$64)
W_SPK      = $0A00
W_TUP      = $0800      ; 1536 B: 192 * 8-byte 4-phase tuples (stages 3..5)
W_CMAP     = $0E00      ; 544 B: 17 * 32 remapped slot IDs ($FF = zero)
W_CMAP16   = $1000      ; 32 B: row 16 of W_CMAP
W_SAVE     = $1100      ; 512 B: saved mapbank $1080..$1F9F bytes
W_HEAD     = $1300      ; 256 B: class chain heads (stage 3..4); W_CLSMAP (stage 5)
W_NEXT     = $1400      ; 256 B: class chain next (stage 3..4); W_S2ORIG (stage 5)
W_CLSMAP   = $1300      ; 192 B: original class -> remapped slot ID (stage 5)
W_S2ORIG   = $1400      ; 192 B: remapped slot ID -> original class (stage 5)
W_MASK     = $1500      ; 1536 B: 48 * 32-byte class visibility masks (stage 6)
W_LOG      = $1E00      ; 256 B: 32 * 8 B upload log

; LBANK ($73) layout
L_RUNS     = $0000      ; 3072 B: 48 * 64 B upload run lists (stride 64)
L_DYN6     = $1000      ; 4096 B: s=6 dynamic class images (4 phases * 32 * 32 B)

SRCL0      = $7500      ; 4 * 192 B: pair source low bytes per phase 0..3
SRCL1      = $75C0
SRCL2      = $7680
SRCL3      = $7740
SRCH0      = $7800      ; 4 * 192 B: pair source page bytes per phase 0..3 ($60..$9F)
SRCH1      = $78C0
SRCH2      = $7980
SRCH3      = $7A40
MAWRL      = $7B00      ; 142 B in WBANK ($1B00): VRAM MAWR low per shared class
MAWRH      = $7B8E      ; 142 B in WBANK ($1B8E): VRAM MAWR high per shared class
LOG        = $6000 + W_LOG

ADOLYL     = $3163
ADOLYH     = $31A7
BHUD       = 56
HSET       = 28
HPRE       = 32

	.include "stubsyms.inc"

vsel	.macro
	lda #\1
	sta <VDCREG
	sta $0000
	.endm

	.bank 0
	.org $A000

	jmp rowent              ; 0 row_draw first row
	jmp satbody             ; 1 before satb_req (interrupts off)
	jmp modini              ; 2 modinit (area load)
	jmp idlework            ; 3 idlework (vsync_wait)
	jmp norts               ; 4 idlelate
	jmp norts               ; 5 lateup
	jmp leave
	jmp norts               ; 7 vacate (unused)

magic:	.db $5A, $A5
ok:	.db 0
own:	.db 0
wlo:	.db 0, 0
whi:	.db 0, 0
rok:	.db 0
jsc:	.db $FF
gap:	.db 0
sld:	.db 0
blk:	.db 0
dk:	.db 0
sbw:	.db 0
wo:	.db 0
cap:	.db 1
run:	.db 0
slw:	.db 0
rb4:	.db 0
rfr:	.db 0
sps:	.db 0
ours:	.db 0
cs:	.db 0
cp:	.db 0
cyl:	.db 0
cyh:	.db 0
live:	.db 0
pcyl:	.db 0
pcyh:	.db 0
pcv:	.db 0
pdir:	.db 2
setok:	.db 0
ss:	.db 0
sr:	.db 0
sc:	.db 0
sk:	.db 0
key:	.ds 10
nkey:	.ds 10
ncls:	.db 0
mapw:	.db 0
prq:	.db 0
ipass:	.db 0
ifr:	.db 0
upq:	.db 0
up:	.db 0
us:	.db 0
r16q:	.db 0
r16nl:	.db 0
r16nh:	.db 0
r16ml:	.db 0
r16mh:	.db 0
r0ml:	.db 0
r0mh:	.db 0
hp:	.db $FF
hsv:	.db $FF
hcy:	.db $FF
ucy:	.db 0
mr:	.db 0
mc:	.db 0
mrdy:	.ds 6
mdone:	.db 0
ones:	.ds 24, $FF
bours:	.db 0, 0
dirty:	.db 0
zpend:	.db 0
zi:	.db 0
t0:	.db 0
t1:	.db 0
t2:	.db 0
t3:	.db 0
tr0:	.db 0
hok:	.db 0
hst:	.db 0
lhs:	.db 0
lhf:	.db $80
ubad:	.db 0
ubs:	.db 0
ubn:	.db 0
sv3:	.db 0
sv4:	.db 0
sv6:	.db 0
ssb4:	.db 0
smap:	.db 0
nlo:	.db 0
nhi:	.db 0
mlo:	.db 0
mhi:	.db 0
mwr_on:	.db 0
ws_f:	.db 0
cut_sc:	.db 0
maxmid:	.db 0           ; highest mid tile id seen in s_map
npair:	.dw 0           ; distinct (u, l) pairs (pair 0 = all-zero)
ovfn:	.db 0
neng:	.dw 0
nupl:	.dw 0
npre:	.dw 0
nhit:	.dw 0
nunf:	.dw 0
nr16:	.dw 0
nr16x:	.dw 0
nset:	.db 0
nsetf:	.db 0
tset:	.db 0
tsetn:	.db 0
nleave:	.db 0
pxp:	.db 0
ndef:	.db 0
nlate:	.db 0
ndark:	.db 0
ndisp:	.dw 0
maxul:	.db 0
nrest:	.db 0
nshow:	.dw 0
nstep:	.dw 0
bp:	.db $FF, $FF
bs:	.db $FF, $FF
bcy:	.db $FF, $FF
hvy:	.db 1
hvv:	.db 0
hvp:	.db 0
hvcy:	.db 0
narm:	.dw 0

baselo:	.db <B0, <B1
basehi:	.db >B0, >B1
bit:	.db 1, 2
srcll:	.db <SRCL0, <SRCL1, <SRCL2, <SRCL3
srclh:	.db >SRCL0, >SRCL1, >SRCL2, >SRCL3
srchl:	.db <SRCH0, <SRCH1, <SRCH2, <SRCH3
srchh:	.db >SRCH0, >SRCH1, >SRCH2, >SRCH3
nsh:	.db 0
dyn_base: .db 0
nstat_pre: .db 0
ndyn:	.db 0
zi_st:	.db 0
sp_cnt:	.db 0
bat_s:	.db 0
dyn_hi:	.db 0

mwr50:	lda mwr_on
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
	sta mwr_on
.x:	rts

mwr5a:	lda mwr_on
	beq .x
	php
	sei
	st0 #9
	st1 #$5A
	st2 #$00
	lda <VDCREG
	sta $0000
	plp
	stz mwr_on
.x:	rts

wait_s2:
	php
	pla
	bit #$04
	bne .wsx
	lda SPLITN
	cmp #2
	beq .wsx
	lda FRAMES
	sta ws_f
.wslp:	lda SPLITN
	cmp #2
	beq .wsx
	lda FRAMES
	sec
	sbc ws_f
	cmp #2
	bcc .wslp
.wsx:	rts

; ---------------------------------------------------------------- row 0 entry (bank $81 at MPR3)
rgx:	lda SCENE
	cmp #ROOM
	beq .g
	.if PARTNER_BANK
	jmp hoff
	.else
	lda mwr_on
	ora own
	beq .g
	jsr wait_s2
	jsr mwr5a
	jsr restore
	.endif
.g:	sec
	rts

rowent:	lda ROWCNT
	beq .r0
	jmp row_lat
.r0:	stz STUB_T0OK
	lda #1
	sta ROWGAME
	stz bat_done
	lda run
	bne .rn0
	jmp rgx
.rn0:	bpl .rn1
	jmp rslow
.rn1:	sta rok
	lda FRAMES
	sta rfr
	lda SCENE
	cmp key+9
	bne rgx
	lda CAMY+1
	sta cyh
	lda CAMY
	sta cyl
	and #6
	sta cs
	beq rz
	ldx live
	beq rgm
gchk:	cmp #$FF
	beq rgh
	lda OP_MIDPTR
	sta cp
	bit #$9F
	bne rsd
	lda #CMAPOFF
	sta OP_MIDPTR
	lda #<(POOL - 1)
	sta OP_MIDLO
	lda #>(POOL - 1)
	sta OP_MIDHI
	lda #$10
	sta FINEOP
	lda #$D8
	sec
	sbc cs
	sta CULLY
	lda #1
	sta ours
	sta sbw
	lda setok
	beq rgm
	jmp row_fast
rgm:	sec
	rts
rz:	ldx #0
	lda OP_MAWRHI
	cmp #4
	bcc .z0
	inx
.z0:	lda #$FF
	sta buf_ucy,x
	lda #1
	sta live
	sec
	rts
rgh:	inc nstep
	bne rgm
	inc nstep+1
	sec
	rts
rsd:	stz live
	sec
	rts
rslow:	tsx
	stx sps
	cpx #SLOAD
	bne .l
	stx sld
.l:	tma #4
	sta rb4
	sta slw
	cpx #SMAIN
	bne .k
	stz run
.k:	jmp rgx

; ---------------------------------------------------------------- slowidle
slowidle:
	stz slw
	stz live
	stz pcv
	lda ok
	bne .p
	jsr proof
	lda ok
	beq .x
.p:	lda SCENE
	cmp #ROOM
	beq .in
	jsr disengage
	stz pcv
	stz sld
.x:	rts
.in:	lda <$55
	cmp #MODE
	bne .x
	lda sld
	stz sld
	bne .ld
	lda sps
	cmp #SLOAD
	bne .ml
.ld:	tst #$08, LOCKB
	beq .ml1
	jsr disengage
	lda WINDOW
	sta cut_sc
	lda mapw
	beq .ml0
	jsr mapback
.ml0:	lda #1
	sta gap
	lda sps
	cmp #SMAIN
	beq .ml
	rts
.ml1:	lda sps
.ml:	cmp #SMAIN
	bne .x
	tst #$08, LOCKB
	beq .k
	lda gap
	beq .x
	stz gap
	lda #1
	sta blk
.k:	jsr keychk
	bcs .nk
	lda setok
	beq .x
	lda mapw
	ora ss
	bne .x
	lda #7
	sta ss
	stz sr
	stz setok
	rts
.nk:	jsr diseng0
	stz setok
	lda #1
	sta ss
	stz sr
	stz sc
	stz sk
	stz st_sub
	stz maxmid
	lda FRAMES
	sta tset
	rts

; ---------------------------------------------------------------- judge (idle time)
judge:	stz run
	lda ok
	beq .jx
	lda setok
	beq .jx
	lda mapw
	beq .jx
	lda SCENE
	cmp key+9
	bne .jx
	lda <$55
	cmp #MODE
	beq .okm
.jx:	jmp .x
.okm:	lda TXTPAGE
	ora MENUST
	bne .sd
	lda cut_sc
	bne .s0
	lda WINDOW
	bne .sd
.s0:	tst #$08, LOCKB
	beq .s1
	lda dk
	beq .sd
.s1:	lda NEXTY
	ora NEXTY+1
	bne .sd
	jsr allocchk
	bcs .sd
	tma #3
	pha
	lda #$81
	tam #3
	lda SPROW
	and SPROW + 4
	and SPROW + 8
	tax
	lda OP_MIDOFF
	sta t0
	pla
	tam #3
	cpx #$FF
	bne .sd
	lda t0
	bne .sd
	lda <MAPZP
	cmp key
	bne .sd
	lda <$6A
	cmp key+6
	bne .sd
	lda <$6B
	cmp key+7
	bne .sd
	jsr mwr50
	lda #1
	sta run
	sta ROWGAME
	rts
.sd:	stz live
	lda mwr_on
	ora own
	beq .x
	jsr wait_s2
	jsr mwr5a
	jsr restore
.x:	lda #1
	sta ROWGAME
	lda ss
	beq .c
	tst #$08, LOCKB
	bne .cd
	lda SCENE
	cmp key+9
	beq .r
	jsr setcut
	bra .c
.c:	lda SCENE
	cmp #ROOM
	beq .c1
	cmp jsc
	beq .r
.c1:	sta jsc
	lda #$80
	sta run
.r:	rts
.cd:	lda <$7C
	cmp key+9
	beq .c1
	jsr setcut
	bra .c

keychk:	lda <MAPZP
	sta nkey
	lda rb4
	sta nkey+1
	lda <PROPZP
	sta nkey+2
	lda <PROPZP+1
	sta nkey+3
	lda <$66
	sta nkey+4
	lda <$67
	sta nkey+5
	lda <$6A
	sta nkey+6
	lda <$6B
	sta nkey+7
	tma #3
	pha
	lda #$81
	tam #3
	lda OP_NEARH0
	sta nkey+8
	pla
	tam #3
	lda SCENE
	sta nkey+9
	ldx #9
.c:	lda nkey,x
	cmp key,x
	bne .d
	dex
	bpl .c
	clc
	rts
.d:	ldx #9
.s:	lda nkey,x
	sta key,x
	dex
	bpl .s
	lda nkey
	sta smap
	lda nkey+1
	sta ssb4
	lda nkey+4
	sta nlo
	lda nkey+5
	clc
	adc nkey+8
	sta nhi
	lda nkey+6
	sta mlo
	lda nkey+7
	sta mhi
	sec
	rts

; carry set if any VRAM allocation ends at page >= $62 ($618..$7FF)
allocchk:
	ldx #0
.l:	lda ALLOCEND,x
	beq .ok
	cmp #$62
	bcs .no
	inx
	cpx #48
	bne .l
.ok:	clc
	rts
.no:	sec
	rts

disengage:
	lda ss
	beq diseng0
	jsr setcut
diseng0:
	lda mwr_on
	ora own
	beq .d0
	jsr wait_s2
	jsr mwr5a
	jsr restore
.d0:	stz live
	stz ours
	stz upq
	stz r16q
	stz zi_st
	lda #$FF
	sta bat_ucy
	sta bat_want
	sta buf_ucy
	sta buf_ucy+1
	lda #17
	sta bat_bsr
	lda zpend
	bne .x
	lda dirty
	ora mapw
	beq .x
	lda #3
	sta zpend
	stz zi
.x:	rts
setcut:	stz ss
	stz setok
	lda #$FF
	sta key+9
	rts

; ---------------------------------------------------------------- satbody (interrupts off)
satbody:
	lda sbw
	bne .f
	rts
.f:	lda ours
	beq .g
	lda #$11
	sta FINEOP
	lda #$D8
	sta CULLY
.g:	lda rok
	bne .p
	lda ok
	beq .x
	jsr mwr5a
	jsr restore
	bra .x
.p:	stz rok
	lda #1
	sta prq
	lda ok
	beq .x
	lda PASS
	and #1
	tax
	eor LATCH
	and #1
	bne .w
	inc ndisp
	bne .x
	inc ndisp+1
.x:	lda own
	sta sbw
	rts
.w:	stx pxp
	lda ours
	bne .s
	lda own
	and bit,x
	beq .g0
	lda baselo,x
	sta BYRLO,x
	lda basehi,x
	sta BYRHI,x
	lda bit,x
	trb own
.g0:	stz bours,x
	bra .x
.s:	lda cs
	clc
	adc baselo,x
	sta wlo,x
	sta BYRLO,x
	lda basehi,x
	adc #0
	sta whi,x
	sta BYRHI,x
	lda bit,x
	tsb own
	lda #1
	sta bours,x
	bra .x

f8op:	lda #$11
	sta FINEOP
	lda #$D8
	sta CULLY
	rts

; ---------------------------------------------------------------- prep (idle time)
prep:	stz prq
	lda #1
	sta hvy
	stz hvv
	lda ours
	sta wo
	stz ours
	tax
	lda zpend
	cmp #2
	bcc .z
	txa
	bne .z
	dec zpend
.z:	txa
	bne .has
	jmp .gp
.has:	lda rok
	beq .f8
	jsr f8op
.f8:	inc neng
	bne .n
	inc neng+1
.n:	lda #1
	sta upq
	sta r16q
	sta dirty
	lda cyh
	lsr a
	lda cyl
	ror a
	lsr a
	lsr a
	sta ucy
	lda cp
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	and #3
	sta up
	lda cs
	sta us
	cmp #6
	bne .nbw
	lda ucy
	cmp #47
	bcs .nbw
	inc a
	sta bat_want
.nbw:	ldx pxp
	lda up
	sta bp,x
	lda us
	sta bs,x
	lda ucy
	sta bcy,x
	lda #$81
	tam #3
	lda OP_NEARPTR
	sec
	sbc #$40
	sta r16nl
	lda OP_NEARPTR+1
	sbc #0
	sta r16nh
	lda OP_MAWRLO
	sec
	sbc #$40
	sta r16ml
	sta r0ml
	lda OP_MAWRHI
	sbc #0
	sta r16mh
	sec
	sbc #$04
	sta r0mh
	jmp .q
.gp:	stz upq
	stz r16q
	lda live
	bne .g1
	jmp .q
.g1:	lda run
	beq .gq
	lda cs
	beq .g2
.gq:	jmp .q
.g2:	lda cyh                 ; at camY == 384, shaft bottom: no downward prediction needed
	beq .gd
	lda cyl
	cmp #<384
	bne .gd
	jmp .q
.gd:	lda #2
	sta t0
	clc
	adc cyl
	sta t1
	and #7
	sta us
	lda cyh
	adc #0
	lsr a
	lda t1
	ror a
	lsr a
	lsr a
	sta ucy
	sta bat_want
	lda PHC
	inc a
	and #3
	beq .p1
	cla
	bra .ph
.p1:	lda #1
.ph:	clc
	adc PHASE
	and #3
	sta up
	sta hvp
	lda cyh
	lsr a
	lda cyl
	ror a
	lsr a
	lsr a
	sta hvcy
	lda #1
	sta hvv
	lda #2
	sta upq
.q:	lda run
	beq .q2
	lda cs
	bne .h0
	lda cyl
	and #15
	beq .h1
.h0:	stz hvy
.h1:	lda cyl
	sta pcyl
	lda cyh
	sta pcyh
	lda SCENE
	cmp key+9
	bne .q2
	lda #1
	sta pcv
	rts
.q2:	stz pcv
	rts

proof:	ldx #1
.c:	lda own
	and bit,x
	beq .g
	lda BYRLO,x
	cmp wlo,x
	bne .x
	lda BYRHI,x
	cmp whi,x
	bne .x
	bra .n
.g:	lda BYRLO,x
	cmp baselo,x
	bne .x
	lda BYRHI,x
	cmp basehi,x
	bne .x
.n:	dex
	bpl .c
	inc ok
.x:	rts

restore:
	lda own
	beq .x
	inc nrest
	ldx #1
.r:	lda own
	and bit,x
	beq .n
	lda BYRLO,x
	cmp wlo,x
	bne .o
	lda BYRHI,x
	cmp whi,x
	bne .o
	lda baselo,x
	sta BYRLO,x
	lda basehi,x
	sta BYRHI,x
.o:	lda bit,x
	trb own
	stz bours,x
.n:	dex
	bpl .r
.x:	rts

rdtim:	lda TIMER
	and #$7F
	cmp #116
	bcc .x
	cla
.x:	rts

; ---------------------------------------------------------------- idlework
idlework:
	tma #3
	sta sv3
	tma #4
	sta sv4
	tma #6
	sta sv6
	lda <VDCREG
	pha
	lda FRAMES
	sta ifr
	lda slw
	beq .s
	jsr slowidle
.s:	lda PASS
	cmp ipass
	beq .j
	sta ipass
	jsr prep
.j:	jsr shown
	jsr judge
	lda blk
	beq .nb
	jsr setdark
.nb:	tst #$08, LOCKB
	bne .db
	stz dk
.db:	stz hok
	bbr6 <SPLITS, .nh
.pre:	bbr6 <SPLITS, .hud
	lda ss
	beq .p1
	jsr sstep
	bra .pre
.p1:	jsr bat_step
	bcs .pre
	ldx <$41
.p0:	bbr6 <SPLITS, .hud
	cpx FRAMES
	beq .p0
	lda FRAMES
	cmp ifr
	beq .px
	jmp .o
.px:	tax
	bra .p0
.hud:	jsr rdtim
	sta hst
	sta lhs
	stz hst_f
	lda FRAMES
	sta lhf
	lda #1
	sta hok
	bra .run
.nh:	lda FRAMES
	sec
	sbc lhf
	beq .nhok
	cmp #30
	bcs .run
	tax
	lda FRAMES
	sta lhf
.mu:	lda hst_f
	clc
	adc #215
	sta hst_f
	bcc .m0
	lda lhs
	dec a
	bpl .m1
	lda #115
.m1:	sta lhs
.m0:	dex
	bne .mu
.nhok:	lda lhs
	and #$7F
	sta hst
	lda #1
	sta hok
.run:	lda zpend
	cmp #1
	bne .r1
	jsr tleft
	bcc .o
	jsr release
	bra .run
.r1:	lda ss
	beq .u
.sl:	jsr tleft
	bcc .o
	lda ss
	beq .o
	jsr sstep
	bra .sl
.u:	stz r16q
.up:	lda upq
	beq .z
	jsr upload
.bt:	lda hok
	beq .o
	lda FRAMES
	sec
	sbc ifr
	cmp #2
	bcs .o
	bbs6 <SPLITS, .o
	lda hst
	jsr since
	cmp #52
	bcs .o
	jsr bat_step
	bcs .bt
	bra .o
.z:	lda zpend
	cmp #1
	bne .bt
	jsr tleft
	bcc .o
	jsr release
	bra .z
.o:	jsr arm
	pla
	sta <VDCREG
	sta $0000
	lda sv3
	tam #3
	lda sv4
	tam #4
	lda sv6
	tam #6
norts:	rts
hst_f:	.db 0

shown:	lda LATCH
	and #1
	tax
	lda bours,x
	beq .x
	lda bp,x
	cmp hp
	bne .b
	lda bs,x
	cmp hsv
	bne .b
	lda bcy,x
	cmp hcy
	beq .x
.b:	inc nshow
	bne .x
	inc nshow+1
.x:	rts

arm:	ldx #$FF
	stx gchk+1
	rts

setdark:
	stz blk
.l:	lda ss
	beq .e
	jsr sstep
	bra .l
.e:	lda setok
	beq .x
	lda #1
	sta live
	sta dk
	stz zpend
	inc ndark
.x:	jmp judge

upg:	lda wo
	beq .x
	ldx pxp
	lda bours,x
	beq .x
	lda us
	clc
	adc baselo,x
	sta wlo,x
	lda basehi,x
	adc #0
	sta whi,x
	php
	sei
	sta BYRHI,x
	lda wlo,x
	sta BYRLO,x
	plp
.x:	rts

tleft:	lda FRAMES
	cmp ifr
	bne .n
	lda SPLITN
	cmp #2
	bne .n
	lda hok
	beq .n
	lda hst
	jsr since
	cmp #HSET
	bcs .n
.y:	sec
	rts
.n:	clc
	rts

since:	and #$7F
	sta t0
	jsr rdtim
	and #$7F
	eor #$FF
	sec
	adc t0
	bcs .x
	adc #116
.x:	rts

; ---------------------------------------------------------------- upload
upload:	lda up
	cmp hp
	bne .go
	lda us
	cmp hsv
	bne .go
	lda ucy
	cmp hcy
	bne .go
	lda upq
	cmp #1
	bne .h
	jsr upg
.h:	stz upq
	inc nhit
	bne .x
	inc nhit+1
.x:	rts
.go:	lda upq
	cmp #2
	bne .g1
	lda hok
	bne .g1
	stz upq
	rts
.g1:	lda FRAMES
	sta t3
	stz pk0
	lda up
	cmp kp
	bne .w
	lda us
	cmp ks
	bne .w
	lda ucy
	cmp kcy
	bne .w
	lda kk
	sta pk0
.w:	bbr1 <SATF, .now
	lda LATCH
	and #1
	tax
	lda bours,x
	beq .now
	lda FRAMES
	cmp rfr
	bne .lt
.wh:	bbs6 <SPLITS, .wh
	bra .now
.lt:	bbs6 <SPLITS, .lp
	bbr1 <SATF, .now
	lda FRAMES
	sec
	sbc t3
	cmp #2
	bcc .lt
	lda #4
	jmp .bad
.lp:	bbs6 <SPLITS, .lp
.now:	lda #1
	sta dirty
	lda tr0
	jsr since
	sta lgs
	lda #$FF
	sta hp
	sta hsv
	lda up
	sta kp
	lda us
	sta ks
	lda ucy
	sta kcy
	lda FRAMES
	sta uf
	stz vseen
	bbs1 <SATF, .b
	lda hok
	bne .b1
	lda #1
	jmp .bad
.b1:	lda #1
	sta vseen
	jsr rdtim
	sta tv
.b:	; Copy LBANK ($73) run list into RAM buffer ulbuf in 2 x 32 B chunks (stride 64)
	lda #LBANK
	tam #6
	lda ucy
	and #3
	tax
	lda rlo_tab,x
	sta .cp+1
	ora #$20
	sta .cp2+1
	lda ucy
	lsr a
	lsr a
	clc
	adc #$C0
	sta .cp+2
	sta .cp2+2
.cp:	tii $FFFF, ulbuf, 32
.cp2:	tii $FFFF, ulbuf+32, 32
	; Map static shared cache ($6C/$6E/$70) at MPR6, dynamic bank ($71 s=2/4, $73 s=6) at MPR4, WBANK at MPR3
	lda us
	sec
	sbc #2
	clc
	adc #IMG0 + 1
	tam #6
	lda us
	cmp #6
	beq .d6
	lda #TSRC
	tam #4
	lda us
	cmp #4
	beq .dhi9
	lda #$80
	bra .dhi
.d6:	lda #LBANK
	tam #4
.dhi9:	lda #$90
.dhi:	sta t0
	lda up
	asl a
	asl a
	clc
	adc t0
	sta dyn_hi              ; $80/$84/$88/$8C or $90/$94/$98/$9C
	lda #WBANK
	tam #3
	lda pk0
	sta kk
.l:	ldy kk
	lda ulbuf,y
	bne .ck
	jmp .done
.ck:	bbr6 <SPLITS, .i1
	lda #3
	jmp .bd
.i1:	lda upq
	cmp #2
	bne .i3
	lda hst
	jsr since
	cmp #HPRE
	bcc .i3
	jmp .stop
.i3:	lda vseen
	bne .v
	lda FRAMES
	cmp uf
	beq .t
	lda upq
	cmp #2
	bne .i2
	jmp .stop
.i2:	lda #1
	sta vseen
	jsr rdtim
	sta tv
.v:	lda hok
	beq .vt
	lda hst
	jsr since
	sta ubs
	cmp #BHUD
	bra .vc
.vt:	lda tv
	jsr since
	sta ubs
	cmp #VBST
.vc:	lda #2
	bcc .t
	lda upq
	cmp #2
	bne .vc2
	jmp .stop
.vc2:	lda #2
	jmp .bd
.t:	ldy kk
	lda ulbuf,y
.t1:	and #$7F
	sta t0
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .ti+5
	lda t0
	lsr a
	lsr a
	lsr a
	sta .ti+6
	lda ulbuf+1,y           ; first slot (0..nsh-1)
	iny
	iny
	sty kk
	tax
	cmp dyn_base
	bcs .ds
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .ti+1
	txa
	lsr a
	lsr a
	lsr a
	clc
	adc #$C4
	sta .ti+2
	bra .go_ti
.ds:	sec
	sbc dyn_base
	sta t0
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .ti+1
	lda t0
	lsr a
	lsr a
	lsr a
	clc
	adc dyn_hi
	sta .ti+2
.go_ti:	sei
	st0 #0
	lda MAWRL,x
	sta $0002
	lda MAWRH,x
	sta $0003
	vsel 2
.ti:	tia $C400, $0002, 32
	cli
	ldy kk
	lda ulbuf,y
	bpl .lj
	jmp .t
.lj:	jmp .l
.stop:	vsel 2
	lda #2
	jsr ulog
	inc nstop
	bne .s1
	inc nstop+1
.s1:	stz upq
	rts
.done:	lda #1
	jsr ulog
	lda up
	sta hp
	lda us
	sta hsv
	lda ucy
	sta hcy
	lda #$FF
	sta kp
	lda upq
	cmp #2
	beq .p
	jsr upg
	bra .c
.p:	inc npre
	bne .c
	inc npre+1
.c:	stz upq
	inc nupl
	bne .m
	inc nupl+1
.m:	lda vseen
	beq .e
	lda tv
	jsr since
	cmp maxul
	bcc .e
	sta maxul
.e:	rts
.bd:	vsel 2
.bad:	sta ubad
	clc
	adc #8
	jsr ulog
	lda kk
	sta ubn
	lda #$FF
	sta kp
	stz upq
	inc nunf
	bne .e
	inc nunf+1
	rts

VBST       = 16

ulog:	pha
	tma #3
	pha
	lda #WBANK
	tam #3
	lda lgi
	asl a
	asl a
	asl a
	tax
	pla
	tay
	pla
	sta LOG + 2,x
	lda FRAMES
	sta LOG,x
	lda rfr
	sta LOG + 1,x
	lda kk
	sta LOG + 3,x
	lda lgs
	sta LOG + 4,x
	lda tr0
	jsr since
	sta LOG + 5,x
	lda vseen
	sta LOG + 6,x
	lda upq
	sta LOG + 7,x
	lda lgi
	inc a
	and #31
	sta lgi
	tya
	tam #3
	rts
lgi:	.db 0
lgs:	.db 0
uf:	.db 0
vseen:	.db 0
tv:	.db 0
pk0:	.db 0
kk:	.db 0
kp:	.db $FF
ks:	.db 0
kcy:	.db 0
ulbuf:	.ds 128
nstop:	.dw 0
bitk:	.db $01, $02, $04, $08, $10, $20, $40, $80

; ---------------------------------------------------------------- release & mapback
release:
	lda mapw
	beq .p
	jsr mapback
.p:	lda dirty
	bne .pgo
	jmp .d
.pgo:	lda #WBANK
	tam #3
	ldx zi
	cpx nsh
	bcs .rst
	ldy #16
.t:	cpx nsh
	bcs .tend
	php
	sei
	st0 #0
	lda MAWRL,x
	sta $0002
	lda MAWRH,x
	sta $0003
	vsel 2
	tia tz, $0002, 32
	plp
	inx
	dey
	bne .t
.tend:	stx zi
	rts
.rst:	ldx zi_st
	ldy #4
.rt:	lda st_vruns,x
	cmp #$FF
	bne .rgo
	lda st_vruns+1,x
	cmp #$FF
	beq .d
	lda st_vruns,x
.rgo:	sta t0                  ; tile lo
	lda st_vruns+1,x
	sta t1                  ; tile hi | ((cnt-1)<<4)
	inx
	inx
	and #$07
	asl t0
	rol a
	asl t0
	rol a
	asl t0
	rol a
	asl t0
	rol a
	sta t2                  ; MAWR hi
	lda t1
	lsr a
	lsr a
	lsr a
	lsr a
	inc a
	sta t1
.rzlp:	php
	sei
	st0 #0
	lda t0
	sta $0002
	lda t2
	sta $0003
	vsel 2
	tia tz, $0002, 32
	plp
	lda t0
	clc
	adc #16
	sta t0
	bcc .rznc
	inc t2
.rznc:	dec t1
	bne .rzlp
	dey
	bne .rt
	stx zi_st
	rts
.d:	stz dirty
	stz zpend
	stz zi
	stz zi_st
	stz setok
	lda #$FF
	sta key+9
	sta hp
	sta hsv
.x:	rts

relall:	lda dirty
	ora mapw
	beq .x
	jsr release
	bra relall
.x:	rts
tz:	.ds 32

mapback:
	lda smap
	tam #4
	lda #WBANK
	tam #3
	ldx #0
.r:	txa
	clc
	adc #$90
	sta .m+2
	lda #$80
	sta .m+1
	txa
	asl a
	asl a
	asl a
	asl a
	asl a
	clc
	adc #<($6000 + W_CMAP)
	sta .q+1
	txa
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_CMAP)
	sta .q+2
	lda #WBANK
	tam #3
	ldy #31
.q:	lda $FFFF,y
	cmp nsh
	bcc .p1
	cla
	bra .cmp
.p1:	inc a
.cmp:
.m:	cmp $FFFF,y
	bne .nx
	dey
	bpl .q
	txa
	clc
	adc #$90
	sta .d+4
	lda #$80
	sta .d+3
	txa
	asl a
	asl a
	asl a
	asl a
	asl a
	clc
	adc #<($6000 + W_SAVE)
	sta .d+1
	txa
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_SAVE)
	sta .d+2
.d:	tii $FFFF, $FFFF, 32
.nx:	inx
	cpx #16
	beq .e
	jmp .r
.e:	stz mapw
	rts

; ---------------------------------------------------------------- setup steps
sstep:	lda ss
	asl a
	tax
	jmp [sjt - 2,x]
sjt:	.dw s_map, s_tile, s_cls, s_img, s_tab, s_mask, s_end

sfail:	inc nsetf
	stz ss
	stz setok
	rts

; 1: mid map row sr -> WBANK W_MMAP + 128*sr, track maxmid
s_map:	lda smap
	tam #4
	lda #WBANK
	tam #3
	lda sr
	clc
	adc #$90
	sta .t+2
	stz .t+1
	lda sr
	lsr a
	ora #$60
	sta .t+4
	sta .mx+2
	cla
	ror a
	sta .t+3
	sta .mx+1
	ldx #4
.t:	tii $9000, $6000, 32
	lda .t+1
	clc
	adc #32
	sta .t+1
	lda .t+3
	clc
	adc #32
	sta .t+3
	dex
	bne .t
	ldy #127
.mx:	lda $FFFF,y
	cmp maxmid
	bcc .mn
	sta maxmid
.mn:	dey
	bpl .mx
	inc sr
	lda sr
	cmp #16
	bne .x
	inc ss
	stz sr
.x:	rts

s_tile:	lda #TSRC
	tam #3
	ldx #4
.t:	lda sr
	clc
	adc mlo
	sta t0
	lda mhi
	adc #0
	and #$0F
	ldy #4
.sh:	asl t0
	rol a
	dey
	bne .sh
	sta t1
	vsel 1
	lda t0
	sta $0002
	lda t1
	sta $0003
	vsel 2
	lda sr
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .d+3
	lda sr
	lsr a
	lsr a
	lsr a
	ora #$60
	sta .d+4
.d:	tai $0002, $6000, 32
	lda sr
	cmp maxmid
	bcs .n
	inc sr
	dex
	bne .t
	rts
.n:	inc ss
	stz sr
	stz sc
	lda #WBANK
	tam #3
	lda #$FF
	clx
.h:	sta $6000 + W_HEAD,x
	inx
	bne .h
	stz ncls
	stz mr
	stz mc
	stz mkon
	stz mkx
	stz tk
	stz mdone
	ldx #5
.mz:	stz mrdy,x
	dex
	bpl .mz
	rts

s_cls:	lda #WBANK
	tam #3
	lda sr
	beq .u0
	dec a
.u0:	sta t0
	lda sr
	cmp #16
	bcc .l0
	lda #15
.l0:	sta t1
	ldx #4
.c:	phx
	cly
	stz t3                  ; non-zero check across all 8 bytes
.p:	tya
	lsr a
	asl a
	asl a
	asl a
	asl a
	asl a
	ora sc
	sta t2
	lda t0
	jsr mmrd
	sta tup,y
	ora t3
	sta t3
	iny
	lda t1
	jsr mmrd
	sta tup,y
	ora t3
	sta t3
	iny
	cpy #8
	bne .p
	lda t3
	bne .nz
	lda #$FF                ; all-zero tuple -> $FF
	bra .st
.nz:	jsr clsof
	bcs .f
.st:	pha
	lda sr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_CMAP)
	sta .cm+2
	lda sr
	asl a
	asl a
	asl a
	asl a
	asl a
	ora sc
	sta .cm+1
	pla
.cm:	sta $FFFF
	plx
	inc sc
	lda sc
	cmp #32
	beq .r
	dex
	bne .c
	rts
.r:	stz sc
	inc sr
	lda sr
	cmp #17
	bne .x
	inc ss
	stz sr
	stz sk
	; Init pair hash table (reusing W_HEAD/W_NEXT as W_PHEADL/W_PHEADH, W_MMAP as W_PAIR/W_PNEXT)
	lda #$FF
	clx
.ph:	sta $6000 + W_HEAD,x
	sta $6000 + W_NEXT,x
	inx
	bne .ph
	lda #1
	sta npair
	stz npair+1
	ldx #5
.z0:	txa
	clc
	adc #IMG0
	tam #4
	tii tz, $8000, 32
	dex
	bpl .z0
.x:	rts
.f:	plx
	jmp sfail
tup:	.ds 8

mmrd:	lsr a
	sta .r+2
	cla
	ror a
	ora t2
	sta .r+1
	lda .r+2
	clc
	adc #>($6000 + W_MMAP)
	sta .r+2
.r:	lda $FFFF
	rts

clsof:	ldx tup
	lda $6000 + W_HEAD,x
cl_l:	cmp #$FF
	beq cl_new
	sta t3
	jsr tupad
	ldy #7
cl_cmp:	lda tup,y
cl_ta:	cmp $FFFF,y
	bne cl_nx
	dey
	bpl cl_cmp
	lda t3
	clc
	rts
cl_nx:	ldx t3
	lda $6000 + W_NEXT,x
	bra cl_l
cl_new:	lda ncls
	cmp #NMAX
	bcs cl_full
	sta t3
	jsr tupad
	ldy #7
cl_cp:	lda tup,y
cl_tb:	sta $FFFF,y
	dey
	bpl cl_cp
	ldx tup
	lda $6000 + W_HEAD,x
	ldx t3
	sta $6000 + W_NEXT,x
	lda t3
	ldx tup
	sta $6000 + W_HEAD,x
	inc ncls
	lda t3
	clc
	rts
cl_full:
	sec
	rts

tupad:	lda t3
	asl a
	asl a
	asl a
	sta cl_ta+1
	sta cl_tb+1
	lda t3
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_TUP)
	sta cl_ta+2
	sta cl_tb+2
	rts

; 4: deduplicated (ua, ub) pair images for s=2,4,6 (sk = class, sr = phase)
s_img:	lda #WBANK
	tam #3
	lda sk
	sta t3
	jsr tupad
	lda sr
	asl a
	tay
	lda cl_ta+1
	sta .g+1
	sta .h+1
	lda cl_ta+2
	sta .g+2
	sta .h+2
.g:	lda $FFFF,y
	sta ua
	iny
.h:	lda $FFFF,y
	sta ub
	ora ua
	bne .lk
	; (0, 0) -> pair 0
	stz pidl
	stz pidh
	jmp .rec
.lk:	; Search pair chain headed by ua (W_HEAD[ua], W_NEXT[ua])
	ldx ua
	lda $6000 + W_HEAD,x
	sta pidl
	lda $6000 + W_NEXT,x
	sta pidh
.pl:	lda pidl
	and pidh
	cmp #$FF
	beq .pnew
	; Check W_PAIRL/H[pid] (pidh is 0 or 1 -> high bytes $60|pidh, $62|pidh, $64|pidh, $66|pidh)
	ldy pidl
	lda pidh
	ora #$60
	sta .pu+2
	ora #2
	sta .pl2+2
.pu:	lda $6000,y
	cmp ua
	bne .pnx
.pl2:	lda $6200,y
	cmp ub
	bne .pnx
	jmp .rec
.pnx:	lda pidh
	ora #$64
	sta .n1+2
	ora #2
	sta .n2+2
.n1:	lda $6400,y
	tax
.n2:	lda $6600,y
	sta pidh
	stx pidl
	bra .pl
.pnew:	lda npair+1
	cmp #2                  ; max 512 pairs
	bcc .pok
	jmp sfail
.pok:	lda npair
	sta pidl
	lda npair+1
	sta pidh
	inc npair
	bne .p0
	inc npair+1
.p0:	; Store W_PAIRL/H[pid] = ua, ub and link into W_HEAD/W_NEXT[ua]
	ldy pidl
	lda pidh
	ora #$60
	sta .su+2
	ora #2
	sta .sl+2
	lda pidh
	ora #$64
	sta .nl+2
	ora #2
	sta .nh+2
	lda ua
.su:	sta $6000,y
	lda ub
.sl:	sta $6200,y
	ldx ua
	lda $6000 + W_HEAD,x
.nl:	sta $6400,y
	lda $6000 + W_NEXT,x
.nh:	sta $6600,y
	lda pidl
	sta $6000 + W_HEAD,x
	lda pidh
	sta $6000 + W_NEXT,x
	; Build 3 shifted tiles (s=2, 4, 6) into banks $6B..$70
	lda #TSRC
	tam #4
	lda ua
	jsr srcad
	sta ia
	stx ia+1
	lda ub
	jsr srcad
	sta ib
	stx ib+1
	stz t0
	lda #4                  ; 2s bytes from ua (4, 8, 12)
	sta t1
.mk:	lda t0
	clc
	adc #IMG0
	adc pidh
	tam #3
	lda pidl
	asl a
	asl a
	asl a
	asl a
	asl a
	sta id
	lda pidl
	lsr a
	lsr a
	lsr a
	ora #$60
	sta id+1
	lda #16
	sec
	sbc t1
	sta n2
	; Copy bitplanes 0-1 (pass 0) then bitplanes 2-3 (+16, pass 1)
	ldy #0
.p2:	lda ia
	clc
	adc n2
	adc .poff,y
	sta .c1+1
	lda ia+1
	sta .c1+2
	lda id
	clc
	adc .poff,y
	sta .c1+3
	lda id+1
	sta .c1+4
	lda t1
	sta .c1+5
.c1:	tii $0000, $0000, 4
	lda ib
	clc
	adc .poff,y
	sta .c2+1
	lda ib+1
	sta .c2+2
	lda id
	clc
	adc t1
	adc .poff,y
	sta .c2+3
	lda id+1
	sta .c2+4
	lda n2
	sta .c2+5
.c2:	tii $0000, $0000, 4
	iny
	cpy #2
	bcc .p2
	inc t0
	inc t0
	lda t1
	clc
	adc #4
	sta t1
	cmp #16
	bcs .rec
	jmp .mk
.poff:	.db 0, 16
.rec:	; Store SRCL/SRCH for (sr, sk) from (pidl, pidh) into WBANK
	lda #WBANK
	tam #3
	ldx sr
	lda srcll,x
	sta .wl+1
	lda srclh,x
	sta .wl+2
	lda srchl,x
	sta .wh+1
	lda srchh,x
	sta .wh+2
	lda pidl
	asl a
	asl a
	asl a
	asl a
	asl a
	ldy sk
.wl:	sta $FFFF,y
	lda pidl
	lsr a
	lsr a
	lsr a
	ora #$60
	ldx pidh
	beq .h0
	ora #$80                ; bit 7 = pidh ($E0..$FF; & $7F -> $60..$7F in IMG0+1)
.h0:
.wh:	sta $FFFF,y
	inc sr
	lda sr
	cmp #4
	bcc .x
	stz sr
	inc sk
	lda sk
	cmp ncls
	bcc .x
	inc ss
	stz tk
.x:	rts
ua:	.db 0
ub:	.db 0
pidl:	.db 0
pidh:	.db 0
ia:	.dw 0
ib:	.dw 0
id:	.dw 0
n2:	.db 0

srcad:	cmp #0
	bne .nz
	lda #<tz
	ldx #>tz
	rts
.nz:	pha
	lsr a
	lsr a
	lsr a
	ora #$80
	tax
	pla
	asl a
	asl a
	asl a
	asl a
	asl a
	rts

; 5: Partition static/dynamic, remap W_CMAP, preload 3*nstat_pre static tiles to st_vruns, build static/dynamic caches
; 56 disjoint verified-zero VRAM runs >= $100 outside BAT/SATB/near/mid/SAT/Select-submenus/$770..$7FF (153 tiles = 3 * 51)
st_vruns:
	.db $A8, $71, $C4, $31, $CC, $31, $D4, $31, $DC, $31, $18, $72, $58, $72, $98, $72
	.db $06, $13, $0D, $23, $54, $34, $5C, $34, $63, $04, $67, $04, $6B, $04, $6F, $04
	.db $73, $44, $7B, $04, $78, $26, $7D, $06, $7F, $06, $B8, $76, $EC, $16, $EF, $06
	.db $F4, $16, $F7, $46, $FD, $06, $FF, $06, $02, $17, $06, $17, $0A, $17, $0E, $17
	.db $12, $17, $16, $17, $1A, $17, $1E, $17, $22, $17, $26, $17, $2A, $17, $2E, $17
	.db $32, $27, $36, $17, $3A, $17, $3E, $17, $42, $17, $46, $17, $4A, $17, $4E, $17
	.db $52, $17, $56, $17, $5A, $17, $5E, $17, $62, $17, $66, $17, $6A, $17, $6E, $17
	.db $FF, $FF

st_sub:	.db 0
st_cnt:	.db 0
st_sl:	.db 0
st_sh:	.db 0
st_j:	.db 0
st_p:	.db 0
st_orig: .db 0
st_dhi:	.db 0
st_cur0: .db 0
st_cur1: .db 0
st_cur2: .db 0
vr_i:	.db 0
vr_tl:	.db 0
vr_th:	.db 0
vr_rem:	.db 0
st_tll:	.db <($6000+W_T2L), <($6000+W_T4L), <($6000+W_T6L)
st_tlh:	.db >($6000+W_T2L), >($6000+W_T4L), >($6000+W_T6L)
st_thl:	.db <($6000+W_T2H), <($6000+W_T4H), <($6000+W_T6H)
st_thh:	.db >($6000+W_T2H), >($6000+W_T4H), >($6000+W_T6H)
dy_bnk:	.db TSRC, TSRC, LBANK
dy_hi:	.db $80, $90, $90

pop_vr:	lda vr_rem
	bne .have
	ldx vr_i
	lda st_vruns,x
	sta vr_tl
	lda st_vruns+1,x
	cmp #$FF
	bne .ok
	lda vr_tl
	cmp #$FF
	bne .ok2
	sec
	rts
.ok2:	lda st_vruns+1,x
.ok:	inx
	inx
	stx vr_i
	sta t2
	and #$07
	sta vr_th
	lda t2
	lsr a
	lsr a
	lsr a
	lsr a
	inc a
	sta vr_rem
.have:	lda vr_tl
	sta t0
	lda vr_th
	sta t1
	inc vr_tl
	bne .nv
	inc vr_th
.nv:	dec vr_rem
	clc
	rts

s_tab:	lda st_sub
	beq .s0
	cmp #1
	bne .ck2
	jmp st_pre
.ck2:	cmp #2
	bne .ck3
	jmp st_ss
.ck3:	jmp st_dy

; substep 0: partition static/dynamic, build W_CLSMAP/W_S2ORIG, remap W_CMAP, fill MAWR/W_PT/W_T2/4/6
.s0:	lda #WBANK
	tam #3
	stz ndyn
	stz t0                  ; orig class c = 0..ncls-1
	stz st_cnt              ; nstat
.pa:	lda t0
	sta t3
	jsr tupad
	lda cl_ta+1
	sta .tr+1
	sta .tr2+1
	sta .tc1+1
	sta .tc2+1
	lda cl_ta+2
	sta .tr+2
	sta .tr2+2
	sta .tc1+2
	sta .tc2+2
	cly
.tr:	lda $FFFF,y
	sta t1                  ; u0
	iny
.tr2:	lda $FFFF,y
	sta t2                  ; l0
	iny
.tc:
.tc1:	lda $FFFF,y
	cmp t1
	bne .isd
	iny
.tc2:	lda $FFFF,y
	cmp t2
	bne .isd
	iny
	cpy #8
	bne .tc
	ldx t0
	stz $6000 + W_CLSMAP,x  ; 0 = static
	inc st_cnt
	bra .pnx
.isd:	ldx t0
	lda #1
	sta $6000 + W_CLSMAP,x  ; 1 = dynamic
	inc ndyn
.pnx:	inc t0
	lda t0
	cmp ncls
	bne .pa
	lda ndyn
	cmp #33
	bcc .dok
	jmp sfail
.dok:	lda st_cnt              ; nstat_pre = min(nstat, STMAX)
	cmp #STMAX
	bcc .sp1
	lda #STMAX
.sp1:	sta nstat_pre
	lda st_cnt
	sec
	sbc nstat_pre
	sta dyn_base
	clc
	adc ndyn
	sta nsh
	cmp #143
	bcc .shok
	jmp sfail
.shok:	; Pass B: assign slots (0..dyn_base-1 static shared, dyn_base..nsh-1 dynamic, nsh..ncls-1 static preloaded)
	stz st_cur0
	lda dyn_base
	sta st_cur1
	lda nsh
	sta st_cur2
	clx
.pb:	lda $6000 + W_CLSMAP,x
	bne .pbd
	lda st_cur0
	cmp dyn_base
	bcs .pbp
	inc st_cur0
	bra .pbs
.pbp:	lda st_cur2
	inc st_cur2
	bra .pbs
.pbd:	lda st_cur1
	inc st_cur1
.pbs:	sta $6000 + W_CLSMAP,x
	tay
	txa
	sta $6000 + W_S2ORIG,y
	inx
	cpx ncls
	bne .pb
	clx
.pc0:	lda $6000 + W_CMAP,x
	cmp #$FF
	beq .pc0n
	tay
	lda $6000 + W_CLSMAP,y
	sta $6000 + W_CMAP,x
.pc0n:	lda $6000 + W_CMAP + $100,x
	cmp #$FF
	beq .pc1n
	tay
	lda $6000 + W_CLSMAP,y
	sta $6000 + W_CMAP + $100,x
.pc1n:	inx
	bne .pc0
	ldx #31
.pc2:	lda $6000 + W_CMAP16,x
	cmp #$FF
	beq .pc2n
	tay
	lda $6000 + W_CLSMAP,y
	sta $6000 + W_CMAP16,x
.pc2n:	dex
	bpl .pc2
	; Pass D: MAWRL/H and W_PTL/H for shared slots 0..nsh-1 -> VRAM tile POOL + slot
	clx
.pd:	cpx nsh
	beq .pe0
	txa
	clc
	adc #<POOL
	sta t0
	sta $6000 + W_PTL,x
	lda #>POOL
	adc #0
	sta t1
	ora #$10
	sta $6000 + W_PTH,x
	lda t0
	asl a
	rol t1
	asl a
	rol t1
	asl a
	rol t1
	asl a
	rol t1
	sta MAWRL,x
	lda t1
	sta MAWRH,x
	inx
	bra .pd
	; Pass E: populate W_T2/4/6 from st_vruns for 0..nstat_pre-1
.pe0:	stz vr_i
	stz vr_rem
	clx
.pe:	cpx nstat_pre
	beq .s0d
	phx
	jsr pop_vr
	bcs .pef
	plx
	lda t0
	sta $6000 + W_T2L,x
	lda t1
	ora #$10
	sta $6000 + W_T2H,x
	phx
	jsr pop_vr
	bcs .pef
	plx
	lda t0
	sta $6000 + W_T4L,x
	lda t1
	ora #$10
	sta $6000 + W_T4H,x
	phx
	jsr pop_vr
	bcs .pef
	plx
	lda t0
	sta $6000 + W_T6L,x
	lda t1
	ora #$10
	sta $6000 + W_T6H,x
	inx
	bra .pe
.pef:	plx
	jmp sfail
.s0d:	lda #1
	sta st_sub
	stz tk
	rts

; substep 1: preload 3*nstat_pre static tiles into VRAM (8 classes = 24 tiles per call)
st_pre:	lda tk
	cmp nstat_pre
	bcc .go
	lda #2
	sta st_sub
	stz tk
	rts
.go:	lda #1
	sta dirty
	lda #8
	sta st_cnt
.lp:	lda #WBANK
	tam #3
	lda tk
	clc
	adc nsh
	tax
	ldy $6000 + W_S2ORIG,x
	lda SRCL0,y
	sta st_sl
	lda SRCH0,y
	sta st_sh
	stz st_j
.sh:	lda #WBANK
	tam #3
	ldx st_j
	lda st_tll,x
	sta .rl+1
	lda st_tlh,x
	sta .rl+2
	lda st_thl,x
	sta .rh+1
	lda st_thh,x
	sta .rh+2
	ldy tk
.rl:	lda $FFFF,y
	sta t0
.rh:	lda $FFFF,y
	and #$07
	asl t0
	rol a
	asl t0
	rol a
	asl t0
	rol a
	asl t0
	rol a
	sta t1                  ; MAWR hi (t0 = MAWR lo)
	txa
	asl a
	clc
	adc #IMG0
	bit st_sh
	bpl .b0
	inc a
.b0:	tam #3
	lda st_sl
	sta .ti+1
	lda st_sh
	and #$7F
	sta .ti+2
	php
	sei
	st0 #0
	lda t0
	sta $0002
	lda t1
	sta $0003
	vsel 2
.ti:	tia $6000, $0002, 32
	plp
	inc st_j
	lda st_j
	cmp #3
	beq .shd
	jmp .sh
.shd:	inc tk
	lda tk
	cmp nstat_pre
	bcs .dn
	dec st_cnt
	beq .ret1
	jmp .lp
.ret1:	rts
.dn:	lda #2
	sta st_sub
	stz tk
	rts

st_ss:	lda tk
	cmp dyn_base
	bcc .go
	lda #3
	sta st_sub
	stz tk
	rts
.go:	lda #16
	sta st_cnt
.lp:	lda #WBANK
	tam #3
	ldx tk
	ldy $6000 + W_S2ORIG,x
	lda SRCL0,y
	sta st_sl
	lda SRCH0,y
	sta st_sh
	txa
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .ct+3
	txa
	lsr a
	lsr a
	lsr a
	clc
	adc #$C4
	sta .ct+4
	stz st_j
.sh:	lda st_j
	asl a
	clc
	adc #IMG0
	tax
	inc a
	tam #6                  ; dest bank ($6C/$6E/$70) at MPR6
	txa
	bit st_sh
	bpl .b0
	inc a
.b0:	tam #3                  ; src bank at MPR3
	lda st_sl
	sta .ct+1
	lda st_sh
	and #$7F
	sta .ct+2
.ct:	tii $6000, $C400, 32
	inc st_j
	lda st_j
	cmp #3
	bne .sh
	inc tk
	lda tk
	cmp dyn_base
	bcs .dn
	dec st_cnt
	bne .lp
	rts
.dn:	lda #3
	sta st_sub
	stz tk
	rts

; substep 3: copy dynamic shared slots d = 0..ndyn-1 (4 phases * 3 shifts) into TSRC/LBANK (4 slots per call)
st_dy:	lda tk
	cmp ndyn
	bcc .go
	stz st_sub
	stz tk
	inc ss
	rts
.go:	lda #4
	sta st_cnt
.lp:	lda #WBANK
	tam #3
	lda tk
	clc
	adc dyn_base
	tax
	lda $6000 + W_S2ORIG,x
	sta st_orig
	lda tk
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .dt+3
	lda tk
	lsr a
	lsr a
	lsr a
	sta st_dhi
	stz st_p
.ph:	lda #WBANK
	tam #3
	ldx st_p
	lda srcll,x
	sta .rl+1
	lda srclh,x
	sta .rl+2
	lda srchl,x
	sta .rh+1
	lda srchh,x
	sta .rh+2
	ldy st_orig
.rl:	lda $FFFF,y
	sta st_sl
.rh:	lda $FFFF,y
	sta st_sh
	lda st_p
	asl a
	asl a
	ora st_dhi
	sta t0
	stz st_j
.sh:	ldx st_j
	lda dy_bnk,x
	tam #4
	lda dy_hi,x
	clc
	adc t0
	sta .dt+4
	txa
	asl a
	clc
	adc #IMG0
	bit st_sh
	bpl .b0
	inc a
.b0:	tam #3
	lda st_sl
	sta .dt+1
	lda st_sh
	and #$7F
	sta .dt+2
.dt:	tii $6000, $8000, 32
	inc st_j
	lda st_j
	cmp #3
	bne .sh
	inc st_p
	lda st_p
	cmp #4
	beq .phd
	jmp .ph
.phd:	inc tk
	lda tk
	cmp ndyn
	bcs .dn
	dec st_cnt
	beq .ret3
	jmp .lp
.ret3:	rts
.dn:	stz st_sub
	stz tk
	inc ss
	rts

; 6: visibility masks + overflow cell masks + upload run lists
s_mask:	lda mkon
	beq .mk0
	lda #WBANK
	tam #3
	jsr mklist
	bcc .mk1
	jmp sfail
.mk1:	lda mkon
	bne .mkx
	lda mr
	lsr a
	lsr a
	lsr a
	tay
	lda mr
	and #7
	tax
	lda mrdy,y
	ora bitk,x
	sta mrdy,y
	inc mr
	lda mr
	cmp #48
	bcc .mkx
	lda #1
	sta mdone
	inc ss
.mkx:	rts
.mk0:	lda smap
	tam #6
	lda ssb4
	tam #4
	lda #WBANK
	tam #3
	lda mr
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .m0+1
	sta .m1+1
	sta .m2+1
	lda mr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_MASK)
	sta .m0+2
	sta .m1+2
	sta .m2+2
	lda mc
	bne .r
	ldx #17
	cla
.m0:	sta $FFFF,x
	dex
	bpl .m0
.r:	lda mr
	clc
	adc mc
	cmp #64
	bcs .adv
	stz t0
	lsr a
	ror t0
	lsr a
	ror t0
	ora #$C0
	sta .nm+2
	lda t0
	sta .nm+1
	lda mc
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_CMAP)
	sta .cm+2
	lda mc
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .cm+1
	cly
.c:
.nm:	lda $FFFF,y
	and #$7F
	sty t1
	tay
	lda [PROPZP],y
	ldy t1
	bit #$80
	beq .nx
	tya
	and #31
	tax
.cm:	lda $FFFF,x
	cmp nsh
	bcs .nx
	tax
	and #7
	sta t0
	txa
	lsr a
	lsr a
	lsr a
	phy
	tay
	ldx t0
.m1:	lda $FFFF,y
	ora bitk,x
.m2:	sta $FFFF,y
	ply
.nx:	iny
	cpy #33
	bne .c
.adv:	inc mc
	lda mc
	cmp #17
	bcc .x
	stz mc
	lda #1
	sta mkon
	stz mkx
.x:	rts

mklist:	tma #4
	pha
	lda #LBANK
	tam #4
	lda mr
	lsr a
	lsr a
	clc
	adc #$80
	sta .wl+2
	sta .w0+2
	sta .w1+2
	sta .we+2
	sta .wz+2
	lda mr
	and #3
	tax
	lda rlo_tab,x
	sta .wz+1
	sta .wl+1
	sta .w0+1
	sta .we+1
	ora #1
	sta .w1+1
	lda mr
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .m+1
	lda mr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_MASK)
	sta .m+2
	lda mkx
	bne .go
	lda #$FE
	sta mlk
	sta mky
.go:	lda #16
	sta mkc
	ldy mky
	ldx mkx
.k:	phx
	txa
	and #7
	sta t1
	txa
	lsr a
	lsr a
	lsr a
	phy
	tay
.m:	lda $FFFF,y
	ply
	ldx t1
	and bitk,x
	bne .vis
	plx
	bra .n
.vis:	plx
	; shared slot x is visible: merge if x == mlk + 1, x != dyn_base, and mln < 16
	cpx dyn_base
	beq .nw
	txa
	dec a
	cmp mlk
	bne .nw
	lda mln
	cmp #16
	bcs .nw
	inc a
	sta mln
.wl:	sta $FFFF,y
	bra .tk
.nw:	iny
	iny
	cpy #60
	bcs .ov
	lda #1
	sta mln
.w0:	sta $FFFF,y
	txa
.w1:	sta $FFFF,y
.tk:	stx mlk
.n:	inx
	cpx nsh
	beq .end
	dec mkc
	beq .kd
	jmp .k
.kd:	stx mkx
	sty mky
	pla
	tam #4
	clc
	rts
.end:	iny
	iny
	cla
.we:	sta $FFFF,y
	iny
.wz:	sta $FFFF,y
	stz mkon
	stz mkx
	pla
	tam #4
	clc
	rts
.ov:	stz mkon
	pla
	tam #4
	sec
	rts

mkc:	.db 0
tk:	.db 0
mkon:	.db 0
mkx:	.db 0
mky:	.db 0
mlk:	.db 0
mln:	.db 0
mcn:	.db 0

s_end:	lda smap
	tam #4
	lda #WBANK
	tam #3
	lda sr
	clc
	adc #$90
	sta .sv+2
	sta .cw+2
	lda #$80
	sta .sv+1
	sta .cw+1
	lda sr
	asl a
	asl a
	asl a
	asl a
	asl a
	sta t0
	clc
	adc #<($6000 + W_SAVE)
	sta .sv+3
	lda sr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_SAVE)
	sta .sv+4
	lda t0
	clc
	adc #<($6000 + W_CMAP)
	sta .cr+1
	lda sr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_CMAP)
	sta .cr+2
	lda #1
	sta mapw
.sv:	tii $FFFF, $FFFF, 32
	ldy #31
.cr:	lda $FFFF,y
	cmp nsh
	bcc .p1
	cla
	bra .cw
.p1:	inc a
.cw:	sta $FFFF,y
	dey
	bpl .cr
	inc sr
	lda sr
	cmp #16
	bcc .x
	stz sr
	stz ss
	lda #1
	sta setok
	stz live
	lda #$FF
	sta hp
	sta hsv
	inc nset
	lda FRAMES
	sec
	sbc tset
	sta tsetn
.x:	rts

; ---------------------------------------------------------------- area load & leave
modini:
modent:	lda #1
	sta ROWGAME
	stz ok
	stz live
	stz ours
	stz rok
	stz ss
	stz setok
	stz upq
	stz r16q
	stz pcv
	stz sld
	stz mwr_on
	stz cut_sc
	lda #$80
	sta run
	ldx #9
	lda #$FF
.k:	sta key,x
	dex
	bpl .k
	rts

	.if PARTNER_BANK
hoff:	lda mwr_on
	ora own
	ora dirty
	ora mapw
	ora live
	ora ok
	beq .sk
	lda dirty
	ora mapw
	pha
	jsr leave
	pla
	beq .sk2
	lda <VDCREG
	pha
	vsel 0
	lda OP_MAWRLO
	sta $0002
	lda OP_MAWRHI
	sta $0003
	pla
	sta <VDCREG
	sta $0000
	bra .sk2
.sk:	jsr modent
	stz ROWGAME
	stz zpend
.sk2:	stz dirty
	stz bours
	stz bours+1
	stz gap
	stz blk
	stz dk
	stz wo
	stz sbw
	stz slw
	lda #$FF
	sta hp
	sta hsv
	sta hcy
	lda STUB_CURBLK
	cmp #38
	bne .hoff_no
	stz ROWGAME
	lda #1
	sta STUB_T0OK
	lda #PARTNER_BANK
	sta STUB_CURMOD
	pla
	pla
	jmp STUB_ROWM
.hoff_no:
	stz STUB_T0OK
	lda #1
	sta ROWGAME
	sec
	rts
	.endif

leave:	inc nleave
	lda #$FF
	sta bat_ucy
	sta bat_want
	sta buf_ucy
	sta buf_ucy+1
	lda #17
	sta bat_bsr
	lda mwr_on
	ora own
	ora dirty
	ora mapw
	beq .lvnw
	jsr wait_s2
.lvnw:	jsr mwr5a
	jsr restore
	lda #$11
	sta FINEOP
	lda #$D8
	sta CULLY
	tma #3
	pha
	tma #4
	pha
	lda <VDCREG
	pha
	jsr relall
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #4
	pla
	tam #3
	jsr modent
	stz ROWGAME
	stz zpend
	rts

; ---------------------------------------------------------------- fast BAT row path (s=2,4,6)
bmawl:	.db 0
bmawh:	.db 0
bat_ucy: .db $FF
bat_want: .db $FF
bat_bsr: .db 17
buf_ucy: .db $FF, $FF
skip_bat: .db 0
bat_done: .db 0
rlo_tab: .db $00, $40, $80, $C0

bat_step:
	lda setok
	beq .no
	lda bat_want
	cmp #$FF
	beq .no
	cmp bat_ucy
	beq .ck
	sta bat_ucy
	stz bat_bsr
	stz sp_cnt
	lda #2
	sta bat_s
.ck:	lda bat_bsr
	cmp #17
	bcs .no
	jsr mkbat_1row
	sec
	rts
.no:	clc
	rts

row_fast:
	lda OP_MAWRLO
	sta bmawl
	lda OP_MAWRHI
	sta bmawh
	lda cyh
	lsr a
	lda cyl
	ror a
	lsr a
	lsr a
	cmp bat_ucy
	beq .fin
	sta bat_ucy
	sta bat_want
	stz bat_bsr
	stz sp_cnt
	lda #2
	sta bat_s
.fin:	lda bat_bsr
	cmp #17
	bcs .bok
	jsr mkbat_1row
	bra .fin
.bok:	lda cs
	cmp bat_s
	beq .sok
	jsr patch_bat
.sok:	lda cs
	lsr a
	sta t0
	lda bat_ucy
	asl a
	asl a
	ora t0
	sta t0                  ; buf_key = (bat_ucy << 2) | (cs >> 1)
	ldx #0
	lda bmawh
	cmp #4
	bcc .cb
	inx
.cb:	lda buf_ucy,x
	cmp t0
	beq .sk
	lda t0
	sta buf_ucy,x
	stz skip_bat
	cla
	jsr blast_row
	bra .ret
.sk:	lda #1
	sta skip_bat
.ret:	stz ROWGAME
	clc
	rts

row_lat:
	lda ROWCNT
	cmp #16
	bcs .sk
	cmp #15
	bne .nr
	lda skip_bat
	bne .d16
	lda #15
	jsr blast_row
	lda #16
	jsr blast_row
.d16:	lda #1
	sta bat_done
.sk:	clc
	rts
.nr:	lda skip_bat
	bne .sk
	lda ROWCNT
	jsr blast_row
	clc
	rts

blast_row:
	sta t0
	and #3
	tax
	lda rlo_tab,x
	sta t1
	lda t0
	lsr a
	lsr a
	sta t2
	tma #3
	pha
	lda #WBANK
	tam #3
	lda <VDCREG
	pha
	sei
	st0 #0
	lda bmawl
	clc
	adc t1
	sta $0002
	lda bmawh
	adc t2
	sta $0003
	vsel 2
	cli
	lda t1
	sta .ti0+1
	clc
	adc #16
	sta .ti1+1
	adc #16
	sta .ti2+1
	adc #16
	sta .ti3+1
	lda t2
	clc
	adc #$60
	sta .ti0+2
	sta .ti1+2
	sta .ti2+2
	sta .ti3+2
.ti0:	tia $6000, $0002, 16
.ti1:	tia $6010, $0002, 16
.ti2:	tia $6020, $0002, 16
.ti3:	tia $6030, $0002, 16
	pla
	sta <VDCREG
	sta $0000
	pla
	tam #3
	rts

mkbat_1row:
	tma #3
	pha
	tma #4
	pha
	tma #6
	pha
	lda smap
	tam #6
	lda ssb4
	tam #4
	lda #WBANK
	tam #3
	lda key+2
	sta .bpr+1
	lda key+3
	sta .bpr+2
	lda bat_ucy
	clc
	adc bat_bsr
	and #63
	sta t0
	and #3
	tax
	lda rlo_tab,x
	sta .bnr+1
	lda t0
	lsr a
	lsr a
	ora #$C0
	sta .bnr+2
	lda bat_bsr
	asl a
	asl a
	asl a
	asl a
	asl a
	sta .bcm+1
	lda bat_bsr
	lsr a
	lsr a
	lsr a
	clc
	adc #>($6000 + W_CMAP)
	sta .bcm+2
	lda bat_bsr
	and #3
	tax
	lda rlo_tab,x
	sta .bw0+1
	sta .bw2+1
	sta .bw4+1
	inc a
	sta .bw1+1
	sta .bw3+1
	sta .bw5+1
	lda bat_bsr
	lsr a
	lsr a
	clc
	adc #$60
	sta .bw0+2
	sta .bw1+2
	sta .bw2+2
	sta .bw3+2
	sta .bw4+2
	sta .bw5+2
	ldy #31
.col:
.bnr:	lda $FFFF,y
	and #$7F
	sta t0
	tax
.bpr:	lda $FFFF,x
	bit #$80
	bne .bmid
	tya
	asl a
	tax
	lda t0
	clc
	adc nlo
.bw0:	sta $FFFF,x
	lda nhi
	adc #0
.bw1:	sta $FFFF,x
.bnx:	dey
	bpl .col
.nxtrow: inc bat_bsr
	pla
	tam #6
	pla
	tam #4
	pla
	tam #3
	rts
.bmid:
.bcm:	lda $FFFF,y
	sta t0
	tya
	asl a
	tax
	lda t0
	cmp #$FF
	bne .bslot
	lda mlo
.bw2:	sta $FFFF,x
	lda mhi
	ora #$10
.bw3:	sta $FFFF,x
	bra .bnx
.bslot:	cmp nsh
	bcs .bstat
	phy
	tay
	lda $6000 + W_PTH,y
	sta t1
	lda $6000 + W_PTL,y
.bwr:
.bw4:	sta $FFFF,x
	lda t1
.bw5:	sta $FFFF,x
	ply
	dey
	bmi .nxtrow
	jmp .col
.bstat:	sec
	sbc nsh                 ; k = 0..nstat_pre-1
	sta t0
	phy
	ldy sp_cnt
	txa
	ora .bw4+1
	sta $6000 + W_SPL,y
	lda .bw4+2
	sta $6000 + W_SPH,y
	lda t0
	sta $6000 + W_SPK,y
	inc sp_cnt
	ldy t0
	lda $6000 + W_T2H,y
	sta t1
	lda $6000 + W_T2L,y
	bra .bwr

patch_bat:
	tma #3
	pha
	lda #WBANK
	tam #3
	lda cs
	sta bat_s
	ldx sp_cnt
	beq .px
	lsr a
	dec a                   ; 0 (s=2), 1 (s=4), 2 (s=6)
	tax
	lda st_tll,x
	sta .ptl+1
	lda st_tlh,x
	sta .ptl+2
	lda st_thl,x
	sta .pth+1
	lda st_thh,x
	sta .pth+2
	clx
.plp:	lda $6000 + W_SPL,x
	sta .pwl+1
	inc a
	sta .pwh+1
	lda $6000 + W_SPH,x
	sta .pwl+2
	sta .pwh+2
	ldy $6000 + W_SPK,x
.ptl:	lda $FFFF,y
.pwl:	sta $FFFF
.pth:	lda $FFFF,y
.pwh:	sta $FFFF
	inx
	cpx sp_cnt
	bne .plp
.px:	pla
	tam #3
	rts

codeend:
	.if codeend > $C000
	.fail "codeend exceeds $C000"
	.endif
