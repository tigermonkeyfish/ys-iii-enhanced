
PARTNER_BANK = 0          ; 0 standalone / disjoint; $7E when paired with ilburns_caves in Blocks 36 & 46
SC_GYALVA    = 60         ; Scene 60 (Block 36, 3x2)
SC_SLOPE     = 68         ; Scene 68 (Block 46, 3x2)

FRAMES       = $2241
SATPAGE      = $2215
NSAT         = $2216
PALBG0       = $3C00      ; BG palette 0 RAM buffer (32 B)
PALBG1       = $3C20      ; BG palette 1 RAM buffer (32 B)
PALSP6       = $3EC0      ; Sprite palette 6 RAM buffer (32 B, unused in 60 & 68)
TXTPAGE      = $2BFD      ; non-zero when dialogue/text window allocated
Z_TILE_LO    = $A8        ; guaranteed-zero transparent BG tile ($01A8, | $10 = PALBG1)
Z_TILE_HI    = $11
SCENE        = $207C
AREA         = $2F9C
LOCKB        = $2025      ; bit 3: room-change dark span
PAUSEF       = $2026      ; $FF while paused with Run
WINDOW       = $36D6      ; non-zero while Select/Load/text window is open
MENUST       = $3799      ; non-zero on Select / Save-Load screen
CAMX         = $2D0C
CAMY         = $2D0E
BXRV         = $2D08
ZERO09       = $2D09
FINEX        = $2D10
FINEY        = $2D11
PASS         = $339F
LATCH        = $4AE0
BYRLO        = $4AF6
BYRHI        = $4AF8
SPLITN       = $4B4B
VDCREG       = $F7
SATF         = $B1
SPLITS       = $F3
MAPBANK_ZP   = $34
ZPPROP       = $59
ZNBASE       = $66
ZMBASE       = $6A
ROWCNT       = $6CCF
ROWGAME      = $5FFF
TIMER        = $0C00

FINEADCX     = $4CC3      ; bank $80 (MPR2): ADC FINEX ($2D10), operand at $4CC4
FINEADCY     = $4CEB      ; bank $80 (MPR2): ADC FINEY ($2D11), operand at $4CEC
CULLY        = $4D87      ; bank $80 (MPR2): bottom sprite cull ($D8 - dy)
HOOKSITE     = $6CD4      ; bank $81 (MPR3): INC $339F <-> JSR STUB_MHOOK
GAMEBANK     = $81
OP_MAWRLO    = $6C85
OP_MAWRHI    = $6C87
OP_STRLO     = $6C95
OP_STRHI     = $6C9E
OP_NEAROFF   = $6CE3
OP_NEARPTR   = $6CE6
OP_MIDPTR    = $6D0B

SMAIN        = $F7
SLOAD        = SMAIN - 4

; --- CD Data Banks ($69..$78, time-shared within Blocks 36 & 46) ---
TBANK        = $69        ; MPR4 ($8000-$9FFF): tables & slot metadata
MAPBANK      = $6A        ; MPR4 ($8000-$8FFF): 4 KB copy of mid_map + $9000-$9FFF scratch
STAGEBANK    = $6B
LUTBANK      = $6C        ; MPR4 ($8000-$9FFF): shift LUTs ($8000-$85FF) + RAW_BAT ($8600-$9FFF)
GBANK_A0     = $6D
GBANK_B0     = $75
PBAT_B0      = $77        ; MPR4: Pre-cooked Pool 0..2 BATs + NEAR_LO/HI for Buffer 0
PBAT_B1      = $78        ; MPR4: Pre-cooked Pool 0..2 BATs + NEAR_LO/HI for Buffer 1

CELL_BAT_LO  = $8000      ; PBAT/RAW_BAT k=0 cell BAT lo (561 B, $8000..$8230)
CELL_BAT_HI  = $8300      ; PBAT/RAW_BAT k=0 cell BAT hi (561 B, $8300..$8530)
CELL_SLOT    = $8600
SP_ANIM_ML   = $8840      ; TBANK: 24 B anim spr unit MAWR lo
SP_ANIM_MH   = $8860      ; TBANK: 24 B anim spr unit MAWR hi
CELL_ANIM    = $8900
NEAR_LO      = $8D00      ; TBANK / LUTBANK / PBAT_B0 / PBAT_B1: 128 B (+128 mirror)
NEAR_HI      = $8E00      ; TBANK / LUTBANK / PBAT_B0 / PBAT_B1: 128 B ($FF if transparent)
SLOT_BY      = $9100      ; TBANK: 128 B static slot by (setup + WS8)
SLOT_BX      = $9200      ; TBANK: 128 B static slot bx (setup + WS8)
SLOT_NEXT    = $9300      ; TBANK: 128 B static hash chain (setup)
HASH_HEAD    = $9400      ; TBANK: 256 B (hash bucket head setup)
USED_TILE    = $9500      ; TBANK: 256 B (tile read bitmap setup)
ANIM_BY      = $9600      ; TBANK: 144 B anim slot by (setup)
ANIM_BX      = $9700      ; TBANK: 144 B anim slot bx (setup)
ANIM_NEXT    = $9800      ; TBANK: 144 B anim hash chain (setup)
SPR_COV      = $9900      ; TBANK: 512 B (16x32 setup sprite coverage mask)
PROP_BUF     = $9E00      ; TBANK: 128 B near property flags
spr128       = $9E80      ; TBANK: 128 B planar sprite staging ($9E80..$9EFF)

	.include "stubsyms.inc"

vsel	.macro
	lda #\1
	sta <VDCREG
	sta $0000
	.endm

	.bank 0
	.org $A000

; ================================================================ Module Entry Table
	jmp rowent              ; 0 row_draw
	jmp satbody             ; 1 satb_req (interrupts off)
	jmp modinit             ; 2 area load
	jmp idlework            ; 3 waitfix (vsync wait)
	jmp idlelate            ; 4 satwait (idlelate: upload late pass before its VBlank)
	jmp lateup              ; 5 waitfix late path
	jmp leave
	jmp norts               ; 7 vacate
	jmp hook                ; 8 mhook at HOOKSITE ($81:6CD4)

magic:	.db $5A, $A5
ac_chk:	.db 0
ac_ok:	.db 0

CLR_START:
eng:	.db 0
hooked:	.db 0                   ; 1 = HOOKSITE holds JSR STUB_MHOOK
mwr50:	.db 0
own:	.db 0
ours:	.db 0                   ; 1 = current pass drawn by our rowent
rok:	.db 0                   ; 1 = pass completed before satbody
upl:	.db 0                   ; 1 = dirty visible tiles need upload in idlework
blk:	.db 0                   ; 1 = setup pending in idlework
gap:	.db 0                   ; 1 = SLOAD dark pass seen
setok:	.db 0                   ; 1 = tables & tiles built for ik_*
dirty:	.db 0                   ; 1 = VRAM pool tiles non-zero (must clear on leave/exit)
bk_saved:  .db 0
mwr_pend:  .db 0
byr_pend:  .db 0
menu_sd:   .db 0
menu_dirty: .db 0
pal_synced: .db 0               ; 1 = PALSP6 synced with PALBG1
n_spanim:  .db 0                ; count of animated 16x16 sprite units (<= 16)
spr_our_emitted: .db 0          ; runtime count of SPBG=0 SAT entries emitted
our_lo:    .ds 2                ; start SAT index written by us on pages $0E/$0F
our_end:   .ds 2                ; end SAT index written by us on pages $0E/$0F
bg_warm_pend: .db 0             ; 1 = WS8 revisit background warming active
stage_cached: .db 0             ; 1 = STAGEBANK restored/valid
map_cached:   .db 0             ; 1 = MAPBANK restored/valid
vel_valid:    .db 0             ; 1 after prev_cxl/prev_cyl latched
prev_cxl:     .db 0
prev_cyl:     .db 0
vel_x:        .db 0
vel_y:        .db 0
vel_hold:     .db 0
pred_s:       .db 0             ; velocity-predicted next non-zero static shift (0 if idle)
cur_buf:      .db 0             ; back buffer 0 (OP_MAWRHI < 4) or 1
cur_k:        .db 0             ; static pool index (0..2) for current pass
CLR_END:

pal_c4:    .db 0                ; cached PALBG1+4 for fade change detection
cur_sp_p:  .db $FF              ; animated sprite phase currently in VRAM (0..3 or $FF)
spr_cnt:   .db 5                ; constant NSPR=5 for both Sc68 and Sc60 (read by gate)
warm_dx:      .db 0             ; 0..3 next dx shift to build across all 4 dy
warm_k:       .db 0             ; 0..n_stat-1 next static slot for bg_warm
STATIC_BUILT: .ds 16
lru_order:     .db 0, 1, 2       ; [0]=LRU, [1]=mid, [2]=MRU
pool_s:        .db $FF, $FF, $FF
anim_pool_ps:  .db $FF, $FF      ; up_ps in Anim Pool 0, 1 (or $FF empty)
buf_stat_pool: .db $FF, $FF      ; static pool (0..2 or $FF) held in Buffer 0, 1 BAT
buf_bat_tag:   .db $FF, $FF      ; cached cur_k or ($80|want_p) rendered in Buffer 0, 1
part_k:        .db $FF           ; partial pre-warm pool (0..2 or $FF none)
pend_k:        .db $FF           ; $FF = none, else pool 0..2 queued for flush_cur_pend
bk_sc:         .db 0
buf_nl:        .ds 2
buf_nh:        .ds 2
part_s:        .db $FF
part_slot:     .db 0             ; slots [0..part_slot-1] already uploaded in part_k
pend_anim:     .db 0             ; 1 = cur_buf queued for upload_anim_c_buf in flush_cur_pend

ik_sc:	.db $FF
ik_mb:	.db 0
ik_nbl:	.db 0
ik_nbh:	.db 0
ik_mbl:	.db 0
ik_mbh:	.db 0

s_sc:	.db 0
s_mb:	.db 0
s_nbl:	.db 0
s_nbh:	.db 0
s_mbl:	.db 0
s_mbh:	.db 0
s_pb:	.db 0
s_pl:	.db 0
s_ph:	.db 0

n_stat:	.db 0                   ; count of unique static slots (<= 128)
n_anim:	.db 0                   ; count of unique anim slots (<= 144)
n_tot   = n_anim                ; symbol alias for gate telemetry reader
pass_a:	.db 0                   ; 0 = Pass 1 (static), 1 = Pass 2 (anim)
cur_ga_s:  .db $FF
cur_gb_s   = cur_ga_s           ; symbol alias for gate reader
cur_gc_ps: .db $FF
t_no_abort: .db 0

cur_row: .db 0
cur_nl:	.db 0
cur_nh:	.db 0
cur_strl: .db 0
cur_strh: .db 0
cur_ml:	.db 0
cur_mh:	.db 0

hv:	.db 0                   ; desired dx (0..7)
sv:	.db 0                   ; desired dy (0..7)
want_s:	.db 0
up_s:	.db 0
want_p:	.db 0
want_p16: .db 0                 ; want_p << 4
up_ps:	.db 0                   ; (phase<<4) | up_s

baselo:	.db $FF, $8F
basehi:	.db $FF, $00
bitm:	.db 1, 2
zero_b:	.db 0, 0
ff_b:	.db $FF, $FF

SAT_68:
	.dw 88+8*8,  48+9*8,  $0380, $3106
	.dw 88+8*8,  48+13*8, $0390, $3106
	.dw 88+4*8,  48+10*8, $03A0, $1106
	.dw 88+4*8,  48+14*8, $03A8, $1106
	.dw 88+0*8,  48+12*8, $03B0, $1106
SAT_60:
	.dw 88+12*8, 48+12*8, $0380, $1106
	.dw 88+14*8, 48+16*8, $0388, $0106
	.dw 88+14*8, 48+20*8, $038C, $0106
	.dw 88+0*8,  48+13*8, $0390, $1006
	.dw 88+4*8,  48+13*8, $0392, $1006

sp_p_hi: .db $90, $9B, $A6, $B1

row_bat_lo:
	.db <(CELL_BAT_LO + 0*33 - 223), <(CELL_BAT_LO + 1*33 - 223), <(CELL_BAT_LO + 2*33 - 223), <(CELL_BAT_LO + 3*33 - 223)
	.db <(CELL_BAT_LO + 4*33 - 223), <(CELL_BAT_LO + 5*33 - 223), <(CELL_BAT_LO + 6*33 - 223), <(CELL_BAT_LO + 7*33 - 223)
	.db <(CELL_BAT_LO + 8*33 - 223), <(CELL_BAT_LO + 9*33 - 223), <(CELL_BAT_LO + 10*33 - 223), <(CELL_BAT_LO + 11*33 - 223)
	.db <(CELL_BAT_LO + 12*33 - 223), <(CELL_BAT_LO + 13*33 - 223), <(CELL_BAT_LO + 14*33 - 223), <(CELL_BAT_LO + 15*33 - 223)
	.db <(CELL_BAT_LO + 16*33 - 223)
row_bat_hi:
	.db >(CELL_BAT_LO + 0*33 - 223), >(CELL_BAT_LO + 1*33 - 223), >(CELL_BAT_LO + 2*33 - 223), >(CELL_BAT_LO + 3*33 - 223)
	.db >(CELL_BAT_LO + 4*33 - 223), >(CELL_BAT_LO + 5*33 - 223), >(CELL_BAT_LO + 6*33 - 223), >(CELL_BAT_LO + 7*33 - 223)
	.db >(CELL_BAT_LO + 8*33 - 223), >(CELL_BAT_LO + 9*33 - 223), >(CELL_BAT_LO + 10*33 - 223), >(CELL_BAT_LO + 11*33 - 223)
	.db >(CELL_BAT_LO + 12*33 - 223), >(CELL_BAT_LO + 13*33 - 223), >(CELL_BAT_LO + 14*33 - 223), >(CELL_BAT_LO + 15*33 - 223)
	.db >(CELL_BAT_LO + 16*33 - 223)

q_buf:    .ds 16
tile_out: .ds 32
tile_top  = $DF00               ; STAGEBANK ($6B) at MPR6 ($DF00..$DF1F)
tile_bot  = $DF20               ; STAGEBANK ($6B) at MPR6 ($DF20..$DF3F)
c_hdr     = tile_out            ; WS8 Card cache header staging (<= 32 B, disjoint from tile build)

; Temporaries for setup / idle / pool upload
t_celll: .db 0
t_cellh: .db 0
t_by:	.db 0
t_bx:	.db 0
t_dx:	.db 0
t_dy:	.db 0
t_s:	.db 0
t_p:	.db 0
t_ps:	.db 0
t_k:	.db 0
t_cnt:	.db 0
t_t0:	.db 0
t_t1:	.db 0
t_t2:	.db 0
t_t3:	.db 0
t_vblf:	.db 0
bat_olo: .db 0
bat_ohi: .db 0
t_ifr:	.db 0
row0_nl:     .db 0
row0_nh:     .db 0
u_chunk:     .db 0
u_ml:        .db 0
u_mh:        .db 0
u_skip:      .db 0
sp_idx:      .db 0
sp_r0:       .db 0
sp_c0:       .db 0
sp_wu:       .db 0
sp_hu:       .db 0
sp_vl:       .db 0
sp_ur:       .db 0
sp_uc:       .db 0

; ================================================================ Helpers
norts:	rts

ac_detect:
	lda ac_chk
	bne .done
	lda #1
	sta ac_chk
	stz ac_ok
	lda $1AFF
	cmp #$51
	bne .done
	lda #$5A
	sta $1A02
	cmp $1A02
	bne .done
	lda #$A5
	sta $1A02
	cmp $1A02
	bne .done
	lda #1
	sta ac_ok
.done:	rts

mwr_set50:
	lda mwr50
	bne mwr_set_x
	lda #$50
	ldx #1
	bra set_mwr
mwr_set5a:
	lda mwr50
	beq mwr_set_x
	lda #$5A
	clx
set_mwr:
	php
	sei
	st0 #9
	sta $0002
	st2 #$00
	lda <VDCREG
	sta $0000
	plp
	stx mwr50
mwr_set_x:
	rts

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

restore_byr:
	clx
	jsr rest_byr_x
	inx
	jmp rest_byr_x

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

hookout:
	stz hooked
	lda HOOKSITE
	cmp #$20
	bne .x
	lda HOOKSITE+1
	cmp #<STUB_MHOOK
	bne .x
	lda HOOKSITE+2
	cmp #>STUB_MHOOK
	bne .x
	lda #$EE
	sta HOOKSITE
	lda #<PASS
	sta HOOKSITE+1
	lda #>PASS
	sta HOOKSITE+2
.x:	rts

hookout4:
	tma #3
	pha
	lda #GAMEBANK
	tam #3
	jsr hookout
	pla
	tam #3
	rts

wait_split2:
	php
	pla
	bit #$04
	bne .x
	lda SPLITN
	cmp #2
	beq .x
	lda #2
	sta t_t1
.f:	lda FRAMES
	sta t_ifr
.lp:	lda SPLITN
	cmp #2
	beq .x
	lda FRAMES
	cmp t_ifr
	beq .lp
	dec t_t1
	bne .f
.x:	rts

card_p0_set:
	sta $1A02
	sty $1A03
	stx $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	rts

; Chunked <= 32 B fills/copies for TBANK & MAPBANK (RCR-safe while LOCKB & $08 active).
reset_vis_bufs:
	tai ff_b, pool_s, 11
	lda #$FF
	sta cur_ga_s
	sta cur_gc_ps
	stz pend_anim
	stz lru_order
	lda #1
	sta lru_order+1
	lda #2
	sta lru_order+2
	rts

; Fill 256 B at page A:00 with $FF (tai_ff_256) or $00 (tai_z_256) in 8 x 32 B chunks.
tai_ff_256:
	ldx #<ff_b
	ldy #>ff_b
	bra tai_p256
tai_z_256:
	ldx #<zero_b
	ldy #>zero_b
tai_p256:
	stx .tp+1
	sty .tp+2
	stz .tp+3
	sta .tp+4
	ldx #8
.lp:
.tp:	tai zero_b, $8000, 32
	lda .tp+3
	clc
	adc #32
	sta .tp+3
	dex
	bne .lp
	rts

copy_map_4k:
	lda s_mb
	tam #6
	lda #MAPBANK
	tam #4
	lda #$D0
	ldy #$80
	ldx #128
copy_chunks32:
	stz .cm+1
	sta .cm+2
	stz .cm+3
	sty .cm+4
.lp:
.cm:	tii $D000, $8000, 32
	lda .cm+1
	clc
	adc #32
	sta .cm+1
	sta .cm+3
	bcc .nx
	inc .cm+2
	inc .cm+4
.nx:	dex
	bne .lp
	rts

; Convert VRAM tile index (t_t1:t_t0) -> MAWR word address (*16) in (t_t1:t_t0).
vram_to_mawr:
	ldx #4
.lp:	asl t_t0
	rol t_t1
	dex
	bne .lp
	rts

vram_card_tiles:
	sta t_t2
	sty t_cnt
	tma #6
	pha
	lda #$40
	tam #6
	lda <VDCREG
	pha
.lp:	php
	sei
	lda #2
	sta <VDCREG
	ldx t_t2
	stx $0000
	lda t_t0
	sta $0002
	lda t_t1
	sta $0003
	st0 #2
	lda t_t2
	bne .to_card
	tia $C000, $0002, 32
	bra .nx
.to_card:
	tai $0002, tile_out, 32
	tia tile_out, $1A00, 32
.nx:	plp
	lda t_t0
	clc
	adc #16
	sta t_t0
	bcc .nc
	inc t_t1
.nc:	dec t_cnt
	bne .lp
	jmp u_vdc_m6_exit

tia_c000_vram:
	stz tc_str+1
	bra tc_ent
tia_ram_vram:
	ldy #1
	sty tc_str+1
tc_ent:	sta t_t1
	cmp #0
	beq tc_s0
	lda FRAMES
	cmp t_vblf
	bne tc_ab
tc_s0:	php
	sei
	jsr tvc_mawr_v2
	plp
	txa
	ldy #32
	ldx SPLITN
	cpx #2
	bne tc_go
	lsr a
	bcc tc_ev
	pha
	ldx #1
	jsr tc_run
	pla
tc_ev:	ldy #64
tc_go:	tax
	beq tc_chk
	jsr tc_run
tc_chk:	lda t_t1
	beq tc_ok
	lda FRAMES
	cmp t_vblf
	bne tc_ab
tc_ok:	clc
	rts
tc_ab:	sec
	rts

; Inner transfer: X chunks of Y bytes (32 or 64) with I=0.
tc_run:	sty tc_rt+5
tc_str:	lda #0
	beq tc_flp
	sty tc_ra+1
tc_rlp:
tc_rt:	tia $C000, $0002, 32
	lda tc_rt+1
	clc
tc_ra:	adc #32
	sta tc_rt+1
	bcc tc_rn
	inc tc_rt+2
tc_rn:	dex
	bne tc_rlp
	rts
tc_flp:	sty tc_ft+5
tc_ft:	tia $C000, $0002, 64
	dex
	bne tc_ft
	rts

rest_vdcreg:
	php
	sei
	sta <VDCREG
	sta $0000
	plp
	rts

tvc_mawr_v2:
	lda #2
	sta <VDCREG
tvc_mawr:
	st0 #0
	lda u_ml
	sta $0002
	lda u_mh
	sta $0003
	st0 #2
	rts

spr_card_p0:
	stz t_t0
	lda #$70
	sta t_t1
	cla
	ldy #$BC
	ldx #$07
	jmp card_p0_set

borrow_xfer:
	sta t_t3
	cla
	ldy #$50
	ldx #$07
	jsr card_p0_set
	ldx #(borrow_shared - pool_run_tbl)
	jsr .bx_run
	ldx #(pool2_68 - pool_run_tbl)
	lda bk_sc
	cmp #SC_GYALVA
	bne .bx_run
	ldx #(pool2_60 - pool_run_tbl)
.bx_run:
	lda pool_run_tbl+2,x
	beq .done
	tay
	lda pool_run_tbl,x
	sta t_t0
	lda pool_run_tbl+1,x
	sta t_t1
	phx
	jsr vram_to_mawr
	lda t_t3
	jsr vram_card_tiles
	plx
	inx
	inx
	inx
	bra .bx_run
.done:	rts

save_borrowed:
	lda bk_saved
	bne .x
	lda s_sc
	sta bk_sc
	lda #1
	jsr borrow_xfer
	inc bk_saved
.x:	rts

restore_borrowed:
	lda bk_saved
	beq .x
	cla
	jsr borrow_xfer
	stz bk_saved
.x:	rts

save_spr_card:
	lda #1
spr_card_io:
	pha
	jsr spr_card_p0
	ldy #112
	pla
	jmp vram_card_tiles

restore_spr_menu:
	cla
	jsr spr_card_io
	lda #$FF
	sta cur_sp_p
	stz menu_dirty
	rts

; Brief IRQ service window inside I=1 critical spans (preserves X/Y).
poll_vdc_irq:
	tst #$02, $1403
	beq .no
	cli
	nop
	sei
.no:	rts

sync_pal:
	tst #$08, LOCKB
	bne .x
	lda pal_synced
	beq .do
	lda PALBG1+4
	cmp pal_c4
	beq .x
.do:	tii PALBG1, PALSP6, 16
	jsr poll_vdc_irq
	tii PALBG1+16, PALSP6+16, 16
	jsr vce_sp6_up
	lda PALBG1+4
	sta pal_c4
	lda #1
	sta pal_synced
.x:	rts

restore_pal:
	lda pal_synced
	beq .x
	stz pal_synced
	php
	sei
	tai zero_b, PALSP6, 16
	jsr poll_vdc_irq
	tai zero_b, PALSP6+16, 16
	jsr vce_sp6_up
	plp
.x:	rts

vce_sp6_up:
	jsr poll_vdc_irq
	lda #$60
	sta $0402
	lda #$01
	sta $0403
	tia PALSP6, $0404, 16
	jsr poll_vdc_irq
	lda #$68
	sta $0402
	lda #$01
	sta $0403
	tia PALSP6+16, $0404, 16
	rts

; Emit SPBG=0 SAT_68/SAT_60 entries to active SATPAGE after NSAT.
emit_sat_ours:
	lda ik_sc
	jsr spr_tbl_sel
	php
	lda <VDCREG
	pha
	sei
	stx .es_t+1
	sty .es_t+2
	lda SATPAGE
	and #1
	tax
	lda #64
	sec
	sbc NSAT
	beq .no_emit
	cmp #5
	bcc .cnt_ok
	lda #5
.cnt_ok:
	sta t_t0
	sta spr_our_emitted
	clc
	adc NSAT
	sta t_t1
	lda NSAT
	jsr .set_satp
	lda #2
	sta <VDCREG
	jsr poll_vdc_irq
	ldy t_t0
.es_lp:	sei
.es_t:	tia SAT_68, $0002, 8
	jsr poll_vdc_irq
	lda .es_t+1
	clc
	adc #8
	sta .es_t+1
	bcc .es_nx
	inc .es_t+2
.es_nx:	dey
	bne .es_lp
	bra .chk_tr
.no_emit:
	stz spr_our_emitted
	lda NSAT
	sta t_t1
.chk_tr:
	lda t_t1
	cmp our_end,x
	bcs .sv_end
	lda t_t1
	jsr .set_satp
	lda #2
	sta <VDCREG
	lda our_end,x
	sec
	sbc t_t1
	tay
.zr_lp:	sei
	lda #4
	jsr vdc_zero_a
	jsr poll_vdc_irq
	dey
	bne .zr_lp
.sv_end:
	lda NSAT
	sta our_lo,x
	lda t_t1
	sta our_end,x
	sei
	pla
	sta <VDCREG
	sta $0000
	plp
	rts
.set_satp:
	phx
	ldx SATPAGE
	jsr set_sat_mawr
	plx
	rts
set_sat_mawr:
	st0 #0
	asl a
	asl a
	sta $0002
	stx $0003
	st0 #2
	rts

clear_sat_ours:
	php
	sei
	clx
.pg_lp:	lda our_end,x
	beq .pg_nx
	lda our_lo,x
	sta t_t0
	lda SATPAGE
	and #1
	sta t_t1
	cpx t_t1
	bne .no_cl
	lda t_t0
	cmp NSAT
	bcs .no_cl
	lda NSAT
	sta t_t0
.no_cl:	lda our_end,x
	sec
	sbc t_t0
	beq .pg_clr
	bcc .pg_clr
	tay
	lda t_t0
	phx
	pha
	txa
	clc
	adc #$0E
	tax
	pla
	jsr set_sat_mawr
	plx
.cz_lp:	lda #4
	jsr vdc_zero_a
	dey
	bne .cz_lp
.pg_clr:
	stz our_lo,x
	stz our_end,x
.pg_nx:	inx
	cpx #2
	bne .pg_lp
	stz spr_our_emitted
	lda <VDCREG
	sta $0000
	plp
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

vdc_zero_a:
	stz $0002
	stz $0003
	dec a
	bne vdc_zero_a
	rts

zero_pool:
	lda dirty
	beq .cl_st
	lda <VDCREG
	pha
	lda #$20
	sta u_ml
	lda #$77
	sta u_mh
	ldx #142
	jsr .zp_go
	lda #$80
	sta u_ml
	lda #$1A
	sta u_mh
	ldx #1
	jsr .zp_go
	pla
	jsr rest_vdcreg
	stz dirty
.cl_st:	jmp reset_vis_bufs
.zp_go:	php
	sei
	jsr tvc_mawr_v2
	plp
.zp_lp:	lda #16
	jsr vdc_zero_a
	dex
	bne .zp_lp
	rts

disengage_row:
	jsr sprest
	jsr hookout
	jsr disengage_common
	jmp restore_row_mawr
disengage_leave:
	jsr sprest
	jsr hookout4
disengage_common:
	lda mwr50
	ora own
	ora bk_saved
	ora dirty
	ora pal_synced
	ora our_end
	ora our_end+1
	beq .dc_clr
	jsr restore_hw_base
.dc_clr:
	stz BXRV
clr_mod_state:
	ldx #(CLR_END - CLR_START - 1)
.cl:	stz CLR_START,x
	dex
	bpl .cl
	lda #$FF
	sta cur_sp_p
	sta ik_sc
	jmp reset_vis_bufs

restore_hw_base:
	jsr wait_split2
	stz BXRV
	jsr restore_byr
	jsr clear_sat_ours
	jsr restore_pal
	jsr restore_borrowed
	jsr zero_pool
	jmp mwr_set5a

ret_clc:
	clc
	rts

is_target_scene:
	lda SCENE
	cmp #SC_GYALVA
	beq ret_sec
	cmp #SC_SLOPE
	beq ret_sec
	lda eng
	beq ret_clc
	lda setok
	beq ret_clc
	tst #$18, LOCKB
	beq ret_clc
	ldx #30
.f_lp:	lda PALBG0+1,x
	ora PALBG1+1,x
	bne ret_sec
	dex
	bne .f_lp
	bra ret_clc
ret_sec:
	sec
	rts

; ================================================================ modinit / leave
modinit:
	jsr clr_mod_state
	jsr ac_detect
	lda ac_ok
	bne .x
	lda #1
	sta ROWGAME
.x:	rts

leave:
	jsr disengage_leave
	stz ROWGAME
	rts

chk_disengage:
	lda eng
	ora hooked
	ora own
	ora dirty
	ora mwr50
	ora setok
	ora bk_saved
	beq .no
	jmp disengage_row
.no:	rts

chk_win_menu:
	lda WINDOW
	ora TXTPAGE
	ora MENUST
	rts

; ================================================================ rowent (entry 0)
rowent:
	lda ROWCNT
	beq .r0
	lda ours
	bne .next_row
	sec
	rts

.next_row:
	clc
	rts

.r0:
	jsr is_target_scene
	bcs .chk_ac
	jsr chk_disengage
.hb:	.if PARTNER_BANK
	lda STUB_CURBLK
	cmp #36
	beq .hb_go
	cmp #46
	bne .hb_no
.hb_go:	stz ROWGAME
	lda #PARTNER_BANK
	sta STUB_CURMOD
	pla
	pla
	jmp STUB_ROWM
.hb_no:
	.endif
	stz STUB_T0OK
	bra .sd_pass

.chk_ac:
	jsr ac_detect
	lda ac_ok
	bne .in_sc
	jsr chk_disengage
.sd_pass:
	lda #1
.sd_rg:
	sta ROWGAME
	sec
	rts

.in_sc:
	jsr chk_win_menu
	bne .menu

	tsx
	cpx #SMAIN
	beq .chk_main
	cpx #SLOAD
	bne .pass_game
	tst #$08, LOCKB
	beq .pass_game
	; Validate compositor operands before synchronous SLOAD setup
	lda <ZNBASE
	ora <ZNBASE+1
	beq .pass_game
	lda <ZNBASE
	and #$0F
	bne .pass_game
	lda <ZMBASE
	ora <ZMBASE+1
	beq .pass_game
	lda <ZMBASE
	and #$0F
	bne .pass_game
	jsr keys_match
	bcc .sl_setup
	lda setok
	bne .sl_ready
.sl_setup:
	jsr chk_disengage
	stz setok
	jsr setup_sync
	jsr restore_row_mawr
.sl_ready:
	lda #1
	sta gap
	bra .ready
.pass_game:
	lda #$FF
	sta buf_bat_tag
	sta buf_bat_tag+1
	jmp .sd_pass

.chk_main:
	tst #$18, LOCKB
	bne .main_pass          ; stay engaged across fade-in and fade-out if already set up
	stz gap
	bra .main_pass

.menu:
	; RCR-safe stand-down for Select/Herb/dialogue; pure Run pause leaves WINDOW == 0.
	lda menu_sd
	bne .pass_game
	inc menu_sd
	jsr sprest
	jsr hookout
	stz ours
	stz rok
	stz upl
	lda mwr50
	sta mwr_pend
	lda own
	sta byr_pend
	jsr restore_row_mawr
	jsr reset_vis_bufs
	bra .pass_game

.main_pass:
	lda SCENE
	cmp ik_sc
	beq .mp_km
	lda eng
	beq .mp_km
	lda setok
	beq .mp_km
	bra .ready
.mp_km:	jsr keys_match
	bcc .need_setup
	lda setok
	bne .ready

.need_setup:
	tst #$18, LOCKB
	bne .pass_game
	jsr chk_disengage
	stz setok
	lda #1
	sta blk
	jmp .sd_rg

.ready:
	stz menu_sd
	jsr hookin
	bcs .pass_game
	jsr calc_live_wants
	lda menu_dirty
	bne .defer_res
	lda mwr50
	bne .r_synced
.defer_res:
	lda #1
	sta upl
	jmp .pass_game

.r_synced:
	; Compute row0 near base (row0_nl/row0_nh), target BAT MAWR & cur_buf
	lda OP_NEARPTR
	clc
	adc OP_NEAROFF
	sta row0_nl
	lda OP_NEARPTR+1
	adc #0
	sta row0_nh
	lda OP_MAWRLO
	sta cur_ml
	lda OP_MAWRHI
	sta cur_mh
	cmp #4
	bcs .cb1
	stz cur_buf
	bra .cb_ok
.cb1:	lda #1
	sta cur_buf
.cb_ok:
	lda want_s
	bne .has_ws
	jmp .r_raw
.has_ws:

	cly
.pk_lp:	lda pool_s,y
	cmp want_s
	beq .pk_hit
	iny
	cpy #3
	bne .pk_lp
	; Miss: prefer partial pool matching want_s, else empty ($FF != live), else LRU != live
	lda LATCH
	and #1
	tax
	lda buf_stat_pool,x
	sta t_t2
	ldy part_k
	bmi .pk_emp0
	cpy t_t2
	beq .pk_emp0
	lda want_s
	cmp part_s
	beq .pk_vty
.pk_emp0:
	cly
.pk_emp:
	cpy t_t2
	beq .pk_enx
	lda pool_s,y
	cmp #$FF
	beq .pk_vty
.pk_enx:	iny
	cpy #3
	bne .pk_emp
	ldx cur_buf
	lda row0_nl
	cmp buf_nl,x
	bne .pk_lru
	lda row0_nh
	cmp buf_nh,x
	bne .pk_lru
	lda buf_bat_tag,x
	bmi .pk_lru
	cmp t_t2
	bne .pk_vok
.pk_lru:
	lda lru_order
	cmp t_t2
	bne .pk_vok
	lda lru_order+1
	bra .pk_vok
.pk_vty:	tya
.pk_vok:
	sta cur_k
	sta pend_k
	tay
	lda #$FF
	sta pool_s,y
	lda want_s
	jsr ensure_static_s
	tya
	bra .pk_mru
.pk_hit:
	sty cur_k
	lda #$FF
	sta pend_k
	tya
.pk_mru:
	jsr lru_touch
	ldx cur_buf
	lda cur_k
	sta buf_stat_pool,x
	lda want_s
	sta cur_ga_s

	; Double-buffered off-screen Anim Pool check for cur_buf
	stz pend_anim
	lda want_p16
	ora want_s
	sta t_ps
	sta cur_gc_ps
	lda n_anim
	beq .r_fls
	ldx cur_buf
	lda anim_pool_ps,x
	cmp t_ps
	beq .r_fls
	lda #$FF
	sta anim_pool_ps,x
	inc pend_anim
.r_fls:	lda gap
	beq .r_prep
	jsr flush_cur_pend      ; dark SLOAD pass: flush synchronously for Frame 0
	bra .r_prep

.r_raw:
	ldx cur_buf
	lda #$FF
	sta buf_stat_pool,x
	sta pend_k
	stz pend_anim
	stz cur_ga_s
	lda want_p16
	sta cur_gc_ps

.r_prep:
.bat_draw:
	stz ROWGAME
	lda #1
	sta eng
	sta ours
	sta rok
	; Determine bat_tag (cur_k if want_s!=0 else $80|want_p) & skip draw_all_rows if identical in cur_buf BAT
	lda want_s
	beq .bt_raw
	lda cur_k
	bra .bt_chk
.bt_raw:
	lda want_p
	ora #$80
.bt_chk:
	ldx cur_buf
	pha
	cmp buf_bat_tag,x
	bne .bt_go
	lda row0_nl
	cmp buf_nl,x
	bne .bt_go
	lda row0_nh
	cmp buf_nh,x
	bne .bt_go
	pla
	bra .bt_sk
.bt_go:
	pla
	sta buf_bat_tag,x
	lda row0_nl
	sta buf_nl,x
	sec
	sbc #223
	sta cur_nl
	lda row0_nh
	sta buf_nh,x
	sbc #0
	sta cur_nh
	lda OP_STRLO
	sta cur_strl
	lda OP_STRHI
	sta cur_strh
	stz cur_row
	jsr draw_all_rows
.bt_sk:	clc
	rts

; ================================================================ Draw All 17 BAT Rows Once (2x unrolled)
raw_off_lo: .db $00, $00, $80, $00
raw_off_hi: .db $06, $0F, $14, $1A
draw_all_rows:
.dr_go:	tma #4
	pha
	lda want_s
	beq .dr_raw
	stz bat_olo
	ldy cur_k
	lda pool_ohi,y
	sta bat_ohi
	lda #PBAT_B0
	clc
	adc cur_buf
	bra .dr_m4
.dr_raw:
	ldy want_p
	lda raw_off_lo,y
	sta bat_olo
	lda raw_off_hi,y
	sta bat_ohi
	lda #LUTBANK
.dr_m4:	tam #4
	ldx cur_row
.dr_row:
	lda row_bat_lo,x
	clc
	adc bat_olo
	sta .blo+1
	sta .bhi+1
	lda row_bat_hi,x
	adc bat_ohi
	sta .blo+2
	clc
	adc #$03
	sta .bhi+2
	lda cur_nl
	sta .nrd+1
	lda cur_nh
	sta .nrd+2

	vsel 0
	lda cur_ml
	sta $0002
	lda cur_mh
	sta $0003
	vsel 2

	ldy #223
.col:
.nrd:	ldx $FFFF,y
	lda NEAR_HI,x
	bmi .bg
	lda NEAR_LO,x
	sta $0002
	lda NEAR_HI,x
	sta $0003
	iny
	bne .col
	bra .adv_row
.bg:
.blo:	lda $FFFF,y
	sta $0002
.bhi:	lda $FFFF,y
	sta $0003
	iny
	bne .col

.adv_row:
	ldx cur_row
	inx
	stx cur_row
	cpx #17
	bcs .dr_ret
	lda cur_nl
	clc
	adc cur_strl
	sta cur_nl
	lda cur_nh
	adc cur_strh
	sta cur_nh
	lda cur_ml
	clc
	adc #64
	sta cur_ml
	bcc .dr_nx
	inc cur_mh
.dr_nx:	jmp .dr_row
.dr_ret:
	pla
	tam #4
	rts

keys_match:
	lda SCENE
	sta s_sc
	lda <MAPBANK_ZP
	sta s_mb
	tma #4
	sta s_pb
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
	ldx #5
.lp:	lda s_sc,x
	cmp ik_sc,x
	bne .no
	dex
	bpl .lp
	sec
	rts
.no:	clc
	rts

; ================================================================ hook (entry 8 from $81:6CD4)
hook:
	phy
	php
	sei
	inc PASS
	lda hv
	sta BXRV
	plp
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
	lda #$D8
	sec
	sbc sv
	sta CULLY
.x:	ply
	rts

rest_byr_x:
	lda own
	and bitm,x
	beq .x
	lda baselo,x
	sta BYRLO,x
	lda basehi,x
	sta BYRHI,x
	lda bitm,x
	trb own
.x:	rts

; ================================================================ satbody (entry 1 before DVSSR, interrupts off)
satbody:
	jsr sprest
	jsr poll_vdc_irq
	lda WINDOW
	beq .no_win
	lda ours
	bne .no_win
	jmp .off
.no_win:
	lda rok
	bne .has_rok
	jmp .chk_own
.has_rok:
	stz rok
	lda ours
	bne .use_ours
	jmp .game_pass
.use_ours:
	stz ours
	jsr sync_pal
	jsr emit_sat_ours
	jsr .write_cur_byr
	stz upl
	lda pend_k
	bpl .set_up
	lda pend_anim
	bne .set_up
	lda menu_dirty
	bne .set_up
	lda mwr50
	beq .set_up
	lda n_spanim
	beq .chk_ps
	lda want_p
	cmp cur_sp_p
	bne .set_up
.chk_ps:
	lda pred_s
	beq .sat_x
	cmp pool_s
	beq .chk_ac
	cmp pool_s+1
	beq .chk_ac
	cmp pool_s+2
	bne .set_up
.chk_ac:
	lda n_anim
	beq .sat_x
	jsr calc_off_anim
	cmp anim_pool_ps,x
	beq .sat_x
.set_up:
	lda #1
	sta upl
.sat_x:	rts

.write_cur_byr:
	lda PASS
	and #1
	tax
	lda baselo,x
	clc
	adc sv
	sta BYRLO,x
	lda basehi,x
	adc #0
	sta BYRHI,x
	lda own
	ora bitm,x
	sta own
	rts

.game_pass:
	lda PASS
	and #1
	tax
	jsr rest_byr_x
.j_done:
	rts

.chk_own:
	lda own
	beq .j_done
	lda SPLITN
	cmp #2
	beq .co_now
	lda LATCH
	eor #1
	and #1
	tax
	jsr rest_byr_x
	lda own
	beq .j_done
	lda #1
	sta byr_pend
	rts
.co_now:
	jmp restore_byr

.off:
	lda rok
	beq .off_idle
	stz rok
	lda ours
	beq .off_idle
	stz ours
	; Back buffer WAS just drawn by us this pass: keep BYR matching back buffer!
	jsr .write_cur_byr
	bra .off_pend
.off_idle:
	stz ours
	stz rok
.off_pend:
	stz upl
	lda mwr50
	sta mwr_pend
	ora bk_saved
	ora own
	beq .chk_own
	lda FRAMES
	sta STUB_T0OK - 7       ; t0 = FRAMES (for TMODEL=1)
	stz STUB_T0OK           ; t0ok = 0 -> waitfix .idle runs idlework on f=2 even if pass was late
	bra .chk_own
.done:	rts

; ================================================================ idlework (entry 3 inside waitfix)
idlework:
	jsr chk_win_menu
	beq iw_go
pm_menu:
	lda mwr_pend
	ora byr_pend
	ora bk_saved
	ora pal_synced
	ora our_end
	ora our_end+1
	beq iw_x
	lda bk_saved
	pha
	jsr restore_hw_base
	stz mwr_pend
	stz byr_pend
	pla
	beq iw_x
	lda #1
	sta menu_dirty
iw_x:	rts

iw_go:
.chk_blk:
	lda blk
	beq .chk_upl
	stz blk
	jmp setup_sync

.chk_upl:
	lda upl
	beq .chk_warm
	stz upl
	lda STUB_DGEN+1
	sta t_vblf
	jsr do_idle_work
	bcc .chk_warm
	lda #1
	sta upl
	rts
.chk_warm:
	lda bg_warm_pend
	beq iw_x
	jmp bg_warm_step

lateup:
	jmp flush_cur_pend

idlelate:
	lda WINDOW
	bne .il_x
.il_chk:
	lda upl
	beq .il_x
	bbr1 <$B1, .il_x        ; VBlank already latched -> stop without losing upl
	stz upl
	lda FRAMES
	sta t_vblf
	jsr do_idle_work
	bcc .il_x
	lda #1
	sta upl
.il_x:	rts

pool_run_ofs:
	.db pool0_68 - pool_run_tbl
	.db pool1_68 - pool_run_tbl
	.db pool2_68 - pool_run_tbl
anim_mawr_hi:
	.db $66, $68
anim_vram_lo:
	.db $68, $80
anim_mawr_lo:
	.db $80, $00
anim_vram_hi:
	.db $16, $16
pool_ohi:
	.db $00, $06, $10
pool_bat_hlo:
	.db $80, $86, $90
pool_bat_hhi:
	.db $83, $89, $93

cfg_68: .db pool0_68 - pool_run_tbl, pool1_68 - pool_run_tbl, pool2_68 - pool_run_tbl
        .db $66, $68, $68, $80
cfg_60: .db pool0_60 - pool_run_tbl, pool1_60 - pool_run_tbl, pool2_60 - pool_run_tbl
        .db $66, $6A, $68, $A0

pool_run_tbl:
borrow_shared:
	.db $68, $06, 152
	.db $00, $07, 114
	.db $C0, $00, 32
	.db 0, 0, 0
pool0_68:
	.db $70, $07, 144,  0, 0, 0
pool1_68:
	.db $98, $06, 104,  $C0, $00, 32,  0, 0, 0
pool2_68:
	.db $40, $05, 148,  0, 0, 0
pool0_60:
	.db $30, $07, 148,  0, 0, 0
pool1_60:
	.db $C4, $07, 60,   $D0, $06, 48,  $98, $06, 8,   $C0, $00, 32,  0, 0, 0
pool2_60:
	.db $0C, $05, 60,   $5A, $01, 38,  $80, $05, 16,  $B2, $03, 14
	.db $B4, $05, 12,   $98, $05, 8,   $A9, $01, 6,   $4C, $01, 4,   0, 0, 0

; Move pool A (0..2) to MRU position lru_order+2.
lru_touch:
	cmp lru_order+2
	beq .x
	cmp lru_order+1
	beq .s12
	ldx lru_order+1
	stx lru_order
	ldx lru_order+2
	stx lru_order+1
	sta lru_order+2
	rts
.s12:	ldx lru_order+2
	stx lru_order+1
	sta lru_order+2
.x:	rts

do_idle_work:
	lda menu_dirty
	bne .di_res
	lda mwr50
	bne .di_norm
.di_res:
	jsr wait_split2
	jsr save_borrowed
	jsr restore_spr_menu
	jsr mwr_set50
	stz mwr_pend
	jsr reset_vis_bufs
	jsr calc_live_wants
	lda up_s
	beq .dr_spr
	ldx up_s
	lda STATIC_BUILT,x
	beq .dr_spr
	stz cur_k
	stz t_t3
	lda up_s
	jsr upload_stat_pool
	lda up_s
	sta pool_s
	cla
	jsr lru_touch
.dr_spr:
	jsr upload_spr_and_c2
.dr_ok:	lda #1
	sta dirty
.di_ok0: clc
	rts
.di_ab0: sec
	rts

.di_norm:
	jsr flush_cur_pend
	lda n_spanim
	beq .di_chk_f
	lda want_p
	cmp cur_sp_p
	beq .di_chk_f
.ws2:	lda FRAMES
	cmp t_vblf
	bne .di_ab0
	lda SPLITN
	cmp #2
	bne .ws2
	stz t_no_abort
	jsr upload_anim_spr
	bcs .di_ab0
.di_chk_f:
	lda FRAMES
	cmp t_vblf
	bne .di_ok0

.di_pw:
	; 2. Resumable off-screen Static Pool pre-warm whenever pred_s != 0 is built & uncached
	lda pred_s
	beq .di_ok0
	tax
	lda STATIC_BUILT,x
	beq .di_ok0
	lda pred_s
	cmp pool_s
	beq .di_ac
	cmp pool_s+1
	beq .di_ac
	cmp pool_s+2
	beq .di_ac
	lda part_k
	bmi .pw_lru
	cmp buf_stat_pool
	beq .pw_lru
	cmp buf_stat_pool+1
	beq .pw_lru
	ldx pred_s
	cpx part_s
	beq .pw_vok
.pw_lru:
	clx
.pw_vlp:
	cpx #3
	bcs .di_ac
	lda lru_order,x
	cmp buf_stat_pool
	beq .pw_vnx
	cmp buf_stat_pool+1
	beq .pw_vnx
	bra .pw_vok
.pw_vnx:
	inx
	bra .pw_vlp
.pw_vok:
	sta cur_k
	tay
	lda #$FF
	sta pool_s,y
	lda #1
	sta t_t3
	lda pred_s
	jsr upload_stat_pool
	bcs .di_ok              ; VBlank arrived mid-prewarm -> part_slot saved for next pass!
	ldy cur_k
	lda pred_s
	sta pool_s,y
	lda #1
	sta dirty
	tya
	jsr lru_touch

.di_ac:
	lda n_anim
	beq .di_ok
	jsr calc_off_anim
	sta t_ps
	cmp anim_pool_ps,x
	beq .di_ok
.ac_w2:	lda FRAMES
	cmp t_vblf
	bne .di_ok
	lda SPLITN
	cmp #2
	bne .ac_w2
	lda cur_buf
	pha
	stx cur_buf
	lda #$FF
	sta anim_pool_ps,x
	lda #1
	sta t_t3
	lda t_ps
	jsr upload_anim_c_buf
	pla
	sta cur_buf
	bcs .di_ok
	eor #1
	tax
	lda t_ps
	sta anim_pool_ps,x
	lda #1
	sta dirty
.di_ok:	clc
	rts
.di_ab:	sec
	rts

flush_cur_pend:
	stz t_t3
	lda pend_k
	bmi .f_an
	sta cur_k
	lda #$FF
	sta pend_k
	lda want_s
	jsr upload_stat_pool
	ldy cur_k
	lda want_s
	sta pool_s,y
	lda #1
	sta dirty
.f_an:	lda pend_anim
	beq .f_x
	stz pend_anim
	lda cur_gc_ps
	jsr upload_anim_c_buf
	ldx cur_buf
	lda cur_gc_ps
	sta anim_pool_ps,x
	lda #1
	sta dirty
.f_x:	rts

; Shared helper for di_res & preupload_sload: upload anim sprites (non-abort) + Anim C into Buffers 0 & 1 if up_s!=0.
upload_spr_and_c2:
	inc t_no_abort
	jsr upload_anim_spr
	stz t_no_abort
	lda n_anim
	beq .x
	lda up_s
	beq .x
	stz t_t3
	stz cur_buf
	jsr .do_one
	lda #1
	sta cur_buf
.do_one:
	lda up_ps
	jsr upload_anim_c_buf
	ldx cur_buf
	lda up_ps
	sta anim_pool_ps,x
.x:	rts

calc_off_anim:
	lda cur_buf
	eor #1
	tax
	lda want_p16
	ora pred_s
	rts

upl_ret_clc:
	clc
	rts

upload_anim_spr:
	lda n_spanim
	beq upl_ret_clc
	lda want_p
	cmp cur_sp_p
	beq upl_ret_clc
.u_go:	tma #4
	pha
	tma #6
	pha
	lda #TBANK
	tam #4
	lda #$40
	tam #6
	lda <VDCREG
	pha
	ldx want_p
	ldy sp_p_hi,x
	cla
	ldx #$07
	jsr card_p0_set
	clx
.lp:	lda t_no_abort
	bne .do
	lda FRAMES
	cmp t_vblf
	beq .do
	sec
	bra .ex
.do:	lda SP_ANIM_ML,x
	sta u_ml
	lda SP_ANIM_MH,x
	sta u_mh
	phx
	ldx #4
	cla
	jsr tia_c000_vram
	plx
	inx
	cpx n_spanim
	bne .lp
	lda want_p
	sta cur_sp_p
	clc
.ex:	pla
	jsr rest_vdcreg
pop64_rts:
	pla
	tam #6
	pla
	tam #4
	rts

upload_anim_c_buf:
	sta t_t2
	lda n_anim
	beq upl_ret_clc
	sta t_cnt
	tma #6
	pha
	lda #<$40
	tam #6
	lda <VDCREG
	pha
.ac_go:	lda t_t2
	jsr anim_card_p0

	ldx cur_buf
	lda anim_mawr_lo,x
	sta u_ml
	lda anim_mawr_hi,x
	sta u_mh

	ldx t_cnt
	lda t_t3
	jsr tia_c000_vram
	bcc .ac_ok
.ac_ab:	ldx #1
	bra u_vdc_m6_exit
.ac_ok:	clx

; Shared exit for vram_card_tiles, upload_anim_c_buf & upload_stat_pool: X=0 -> C=0 (ok), X=1 -> C=1 (abort).
u_vdc_m6_exit:
	pla
	jsr rest_vdcreg
	pla
	tam #6
	cpx #1
	rts

anim_card_p0:
	sta t_t0
	lda s_sc
	cmp #SC_GYALVA
	beq .ac60
	lda t_t0
	asl a
	clc
	adc t_t0
	adc #$90
	tay
	lda #$06
	adc #0
	bra .ac_go
.ac60:	lda t_t0
	asl a
	sta t_t1
	stz t_t0                ; hi byte of A*16
	lda t_t1
	asl a
	rol t_t0
	asl a
	rol t_t0
	asl a
	rol t_t0                ; A = (orig*16) lo, t_t0 = (orig*16) hi
	clc
	adc t_t1                ; + (orig*2) = orig * $12 lo
	tay
	lda t_t0
	adc #$12
.ac_go:	tax
	cla
	jmp card_p0_set

upload_stat_pool:
	sta t_s
	lda n_stat
	bne .go
	clc
	rts
.go:	tma #6
	pha
	lda <VDCREG
	pha
	stz u_skip
	lda cur_k
	cmp part_k
	bne .u_np
	lda #$FF
	sta part_k
	lda t_s
	cmp part_s
	bne .u_np
	lda part_slot
	sta u_skip
.u_np:	stz t_k                 ; slot index 0..n_stat-1
	ldx cur_k
	ldy pool_run_ofs,x
.run_lp:
	lda n_stat
	sec
	sbc t_k
	beq .j_ok
	sta t_t1                ; remaining static slots overall
	lda pool_run_tbl+2,y
	bne .rc_gt0
.j_ok:	jmp .ok_all
.rc_gt0:
	cmp t_t1
	bcc .rc_ok
	lda t_t1
.rc_ok:	sta t_cnt
	lda u_skip
	beq .r_nosk
	cmp t_cnt
	bcc .r_part
	sec
	sbc t_cnt
	sta u_skip
	lda t_k
	clc
	adc t_cnt
	sta t_k
	iny
	iny
	iny
	bra .run_lp
.r_part:
	lda t_cnt
	sec
	sbc u_skip
	sta t_cnt
	lda t_k
	clc
	adc u_skip
	sta t_k
.r_nosk:
	lda pool_run_tbl,y
	clc
	adc u_skip
	sta t_t0
	lda pool_run_tbl+1,y
	adc #0
	sta t_t1
	stz u_skip
	phy
	jsr vram_to_mawr
	lda t_t0
	sta u_ml
	lda t_t1
	sta u_mh

.chk_lp:
	lda t_cnt
	bne .chk_go
	jmp .run_dn
.chk_go:
	lda t_cnt
	ldy t_k
	cpy #128
	bcs .c_b
	lda #128
	sec
	sbc t_k
	cmp t_cnt
	bcc .c_b
	lda t_cnt
.c_b:	ldy t_t3
	bne .c_pre
	cmp #33
	bcc .c_ok
	lda #32
	bra .c_ok
.c_pre:	cmp #5
	bcc .c_ok
	lda #4
.c_ok:	sta u_chunk
	jsr static_dram_ptr     ; sets MPR6, A=src_lo, t_t0=src_hi
	sta tc_rt+1
	lda t_t0
	sta tc_rt+2
	ldx u_chunk
	lda t_t3
	jsr tia_ram_vram
	bcc .chk_adv
.aborted:
	ply
	lda cur_k
	sta part_k
	lda t_s
	sta part_s
	lda t_k
	sta part_slot
	ldx #1
	jmp u_vdc_m6_exit

.chk_adv:
	lda u_chunk
	sta t_t0
	stz t_t1
	clc
	adc t_k
	sta t_k
	lda t_cnt
	sec
	sbc u_chunk
	sta t_cnt
	jsr vram_to_mawr        ; (t_t1:t_t0) = u_chunk * 16 VRAM words
	lda u_ml
	clc
	adc t_t0
	sta u_ml
	lda u_mh
	adc t_t1
	sta u_mh
	jmp .chk_lp

.run_dn:
	ply
	iny
	iny
	iny
	jmp .run_lp

.ok_all:
	clx
	jmp u_vdc_m6_exit

; ================================================================ Setup (dark SLOAD / WS8 cache / cold build)
calc_live_wants:
	lda CAMY
	and #7
	sta sv
	tay
	lda CAMX
	clc
	adc #16
	and #7
	sta hv
	jsr .xy2s
	sta want_s

	; Track camera velocity & predict next distinct sub-tile shift pred_s
	lda vel_valid
	beq .v_init
	lda CAMX
	sec
	sbc prev_cxl
	sta t_t0                ; dcx
	lda CAMY
	sec
	sbc prev_cyl
	sta t_t1                ; dcy
	ora t_t0
	beq .v_idle
	lda t_t0
	sta vel_x
	lda t_t1
	sta vel_y
	lda #2
	sta vel_hold
	bra .v_pred
.v_init:
	lda #1
	sta vel_valid
.v_zero:
	stz vel_x
	stz vel_y
	stz vel_hold
	bra .v_pred
.v_idle:
	lda vel_hold
	beq .v_zero
	dec vel_hold
	beq .v_zero
.v_pred:
	lda CAMX
	sta prev_cxl
	lda CAMY
	sta prev_cyl
	lda vel_x
	ora vel_y
	and #7
	beq .ps_zero
	ldx hv
	ldy sv
	jsr .p_step
	cmp want_s
	bne .ps_chk
	jsr .p_step
.ps_chk:
	cmp #0
	beq .ps_set
	jsr .in_pool
	bne .ps_set
	pha
	txa
	jsr lru_touch
	lda want_s
	bne .ps_pop
	lda vel_y
	beq .ps_pop
	lda #$20
	bit $2228
	beq .chk_l
	lda #2
	bra .j_go
.chk_l:
	bpl .no_lr
	lda #6
	bra .j_go
.no_lr:
	lda vel_x
	beq .ps_pop
	cla
.j_go:
	plx
	clc
	adc hv
	jsr .xy2s
	bra .ps_set
.ps_pop:
	pla
	bra .ps_set
.ps_zero:
	lda want_s
	ora sv
	bne .ps_z0
	ldy #3
.hz_lp:	tya
	ldx CAMY
	bne .hz_c
	ldx CAMY+1
	bne .hz_c
	asl a
	asl a
.hz_c:	jsr .in_pool
	bne .ps_set
	dey
	bne .hz_lp
.ps_z0:	cla
.ps_set:
	sta pred_s
	lda want_s
	bne .up_ok
	lda pred_s
.up_ok:	sta up_s
	lda OP_MIDPTR
	lsr a
	lsr a
	lsr a
	lsr a
	lsr a
	and #3
	sta want_p
	asl a
	asl a
	asl a
	asl a
	sta want_p16
	ora up_s
	sta up_ps
	rts
.p_step:
	txa
	clc
	adc vel_x
	and #7
	tax
	tya
	clc
	adc vel_y
	and #7
	tay
	txa
.xy2s:	lsr a
	and #3
	sta t_dx
	tya
	asl a
	and #$0C
	ora t_dx
	rts
.in_pool:
	ldx #2
.ip_lp:	cmp pool_s,x
	beq .ip_x
	dex
	bpl .ip_lp
.ip_x:	rts

setup_sync:
	tma #4
	pha
	tma #6
	pha

	lda SCENE
	sta s_sc
	jsr spr_tbl_sel
	lda s_sc
	cmp #SC_GYALVA
	bne .cfg68
	tii cfg_60, pool_run_ofs, 7
	bra .cfg_ok
.cfg68:	tii cfg_68, pool_run_ofs, 7
.cfg_ok:

	; 1. Always save borrowed non-$772 VRAM tiles BEFORE touching VRAM pool!
	jsr save_borrowed
	jsr calc_live_wants

	jsr card_p0_d900
	tai $1A00, c_hdr, 32
	lda c_hdr
	cmp #$4C                ; 'L'
	bne .cold_miss
	lda c_hdr+1
	cmp #$56                ; 'V'
	bne .cold_miss
	lda c_hdr+14
	cmp #$A5                ; atomic commit marker
	bne .cold_miss
	ldx #5
.ck:	lda c_hdr+2,x
	cmp s_sc,x
	bne .cold_miss
	dex
	bpl .ck
	jsr restore_revisit_fast
	bra .do_preup

.cold_miss:
	jsr run_setup
	jsr save_ws8_cache

.do_preup:
	pla
	tam #6
	pla
	tam #4
	jmp preupload_sload

restore_revisit_fast:
	tii c_hdr+8, n_stat, 2
	lda c_hdr+11
	sta n_spanim

	tai zero_b, STATIC_BUILT, 16

	cla
	jsr tbank_card_xfer
	cla
	jsr stage_card_xfer
	jsr build_luts
	jsr copy_map_4k
	lda #1
	sta stage_cached
	sta map_cached
	jsr restore_spr_menu
	stz pal_synced

	lda up_s
	jsr build_single_static_shift
	lda #1
	sta bg_warm_pend
	stz warm_dx
	stz warm_k
	jmp commit_setup_keys

build_luts:
	lda #LUTBANK
	tam #4
	clx
.lp:	txa
	asl a
	asl a
	sta $8000,x             ; L2
	asl a
	asl a
	sta $8200,x             ; L4
	asl a
	asl a
	sta $8400,x             ; L6
	txa
	lsr a
	lsr a
	sta $8100,x             ; R2
	lsr a
	lsr a
	sta $8300,x             ; R4
	lsr a
	lsr a
	sta $8500,x             ; R6
	inx
	bne .lp
	rts

run_setup:
	; 1. Shift LUTs in LUTBANK ($6C)
	jsr build_luts

	lda #TBANK
	tam #6
	lda s_pb
	tam #4
	lda s_pl
	sta .cp_pr+1
	lda s_ph
	sta .cp_pr+2
	clx
.cp_pr:	lda $FFFF,x
	sta $DE00,x
	inx
	bpl .cp_pr

	lda #TBANK
	tam #4
	clx
.nb_lp:	txa
	clc
	adc s_nbl
	sta NEAR_LO,x
	sta NEAR_LO+128,x
	lda s_nbh
	adc #0
	ldy PROP_BUF,x
	bpl .nb_vis
	lda #$FF
.nb_vis:
	sta NEAR_HI,x
	sta NEAR_HI+128,x
	inx
	bpl .nb_lp

	jsr copy_map_4k

	; 3B. Pass 1 (t_by = 0 up to 16, top-to-bottom): mark USED_TILE & deduplicate static BG quads
	lda #TBANK
	tam #4
	jsr build_spr_cov
	lda #MAPBANK
	tam #6
	lda #>HASH_HEAD
	jsr tai_ff_256
	lda #>USED_TILE
	jsr tai_z_256
	lda #1
	sta USED_TILE           ; always read tile 0
	stz n_stat
	stz n_anim
	cla
	jsr set_intern_pass
	stz t_by
.p1_r:	jsr init_row_cell
.p1_c:	jsr load_qbuf
	clx
.ut_lp:	ldy q_buf,x
	lda #1
	sta USED_TILE,y
	inx
	cpx #16
	bne .ut_lp

	jsr is_cell_spr_covered
	bcs .use_zero
	cla
	clx
.az_lp:	ora q_buf,x
	inx
	cpx #16
	bne .az_lp
	cmp #0
	bne .not_zero
.use_zero:
	lda #$FF
	jsr store_cell_slot
	bra .p1_nx

.not_zero:
	jsr is_qbuf_anim
	bcc .p1_stat
	lda #$FE                ; defer animated quad to Pass 2
	jsr store_cell_slot
	bra .p1_nx

.p1_stat:
	lda q_buf
	eor q_buf+1
	eor q_buf+2
	eor q_buf+3
	tax
	ldy #1
	jsr intern_slot

.p1_nx:	inc t_celll
	bne .nc1
	inc t_cellh
.nc1:	inc t_bx
	lda t_bx
	cmp #33
	bne .p1_c
.p1_nr:	inc t_by
	lda t_by
	cmp #17
	bcc .p1_r
.p1_done:
	lda #>HASH_HEAD
	jsr tai_ff_256
	lda #1
	jsr set_intern_pass
	stz t_by
.p2_r:	jsr init_row_cell
.p2_c:	jsr load_cell_slot
	cmp #$FE
	bne .p2_nx
	jsr load_qbuf
	lda q_buf
	eor q_buf+4
	eor q_buf+8
	eor q_buf+12
	eor q_buf+2
	tax
	ldy #4
	jsr intern_slot
.p2_nx:	inc t_celll
	bne .nc2
	inc t_cellh
.nc2:	inc t_bx
	lda t_bx
	cmp #33
	bne .p2_c
.p2_nr:	inc t_by
	lda t_by
	cmp #17
	bcc .p2_r

	lda #STAGEBANK
	tam #6
	lda #TBANK
	tam #4
	clx
.vr_lp:	lda USED_TILE,x
	beq .vr_nx
	txa
	jsr tile_addr32
	sta .vr_tai+3
	lda t_t0
	sta .vr_tai+4
	phx
	txa
	clc
	adc s_mbl
	sta t_t0
	lda s_mbh
	adc #0
	sta t_t1
	jsr vram_to_mawr
	php
	sei
	st0 #1
	lda t_t0
	sta $0002
	lda t_t1
	sta $0003
	st0 #2
.vr_tai:
	tai $0002, $C000, 32
	lda <VDCREG
	sta $0000
	plp
	plx
.vr_nx:	inx
	bne .vr_lp

	jsr build_all_sprites

	; 5B. Build all static BG slots (dx=0..3, dy=0..3 -> CD banks $6D..$78)
	stz t_k
.bs_lp:	lda t_k
	cmp n_stat
	beq .bs_done
	stz t_dx
.bs_dx:	jsr make_static_dx
	inc t_dx
	lda t_dx
	cmp #4
	bne .bs_dx
	inc t_k
	bra .bs_lp
.bs_done:
	clx
	lda #1
.sb_1:	sta STATIC_BUILT,x
	inx
	cpx #16
	bne .sb_1
	sta stage_cached
	sta map_cached
	stz bg_warm_pend

	lda n_anim
	bne .p5b_go
	jmp .p5b_done
.p5b_go:
	stz t_ps
.ba_lp:	lda t_ps
	lsr a
	lsr a
	lsr a
	lsr a
	sta t_p
	lda t_ps
	and #$0C
	lsr a
	lsr a
	sta t_dy
	lda t_ps
	and #3
	sta t_dx
	lda t_ps
	jsr anim_card_p0
	stz t_k
.ba_k:	ldy t_k
	lda #TBANK
	tam #4
	lda ANIM_BY,y
	sta t_by
	lda ANIM_BX,y
	sta t_bx
	lda #MAPBANK
	tam #6
	lda t_p
	jsr load_qbuf_phase
	lda t_t2
	pha
	lda t_t3
	pha
	lda #STAGEBANK
	tam #6
	lda #LUTBANK
	tam #4
	lda t_t0
	ldy t_t1
	jsr build_h_top
	ply
	pla
	jsr build_h_bot
	lda t_dy
	jsr build_v_out
	tia tile_out, $1A00, 32
	inc t_k
	lda t_k
	cmp n_anim
	bne .ba_k
	inc t_ps
	lda t_ps
	cmp #64
	beq .p5b_done
	jmp .ba_lp
.p5b_done:

commit_setup_keys:
	jsr reset_vis_bufs
	jsr build_raw_bat
	jsr build_pool_bats
	tii s_sc, ik_sc, 6
	lda #1
	sta setok
	sta dirty
	rts

build_pool_bats:
	lda #MAPBANK
	tam #6
	lda #TBANK
	tam #4
	lda #$86
	ldy #$D6
	ldx #18
	jsr copy_chunks32
	lda #$89
	ldy #$DB
	ldx #18
	jsr copy_chunks32
	lda #$8D
	ldy #$D9
	ldx #16
	jsr copy_chunks32

	stz t_k
.ex_p:	lda t_k
	asl a
	clc
	adc #$D0
	sta .ex_lo+2
	inc a
	sta .ex_hi+2
	ldx t_k
	ldy pool_run_ofs,x
	stz t_t2
.ex_r:	lda pool_run_tbl+2,y
	beq .ex_np
	sta t_cnt
	lda pool_run_tbl,y
	sta t_t0                ; vram lo
	lda pool_run_tbl+1,y
	ora #$10
	sta t_t1                ; vram hi | pal 1
.ex_c:	ldx t_t2
	cpx #148
	bcs .ex_np
	lda t_t0
.ex_lo:	sta $D000,x
	lda t_t1
.ex_hi:	sta $D100,x
	inc t_t2
	inc t_t0
	bne .ex_nc
	inc t_t1
.ex_nc:	dec t_cnt
	bne .ex_c
	iny
	iny
	iny
	bra .ex_r
.ex_np:	inc t_k
	lda t_k
	cmp #3
	bne .ex_p

	; Populate PBAT_B0 (t_t3=0) and PBAT_B1 (t_t3=1)
	stz t_t3
.bf_lp:	lda #PBAT_B0
	clc
	adc t_t3
	tam #4
	lda #$D9
	ldy #$8D
	ldx #16
	jsr copy_chunks32

	stz t_k
.pk_lp:	ldx t_k
	lda pool_bat_hlo,x
	sta .bwlo+2
	lda pool_bat_hhi,x
	sta .bwhi+2
	stz .bwlo+1
	stz .bwhi+1
	txa
	asl a
	clc
	adc #$D0
	sta .prlo+2
	inc a
	sta .prhi+2
	stz .brcs+1
	lda #$D6
	sta .brcs+2
.bc_lp:
.brcs:	lda $D600
	cmp #$FF
	beq .bc_z
	cmp #$FE
	beq .bc_anim
	tay
.prlo:	ldx $D000,y
.prhi:	lda $D100,y
	tay
	bra .bc_wr
.bc_z:	ldx #Z_TILE_LO
	ldy #Z_TILE_HI
	bra .bc_wr
.bc_anim:
	lda .brcs+1
	sta .brca+1
	lda .brcs+2
	clc
	adc #5                  ; $D6..$D8 + 5 = $DB..$DD (CELL_ANIM in MAPBANK)
	sta .brca+2
.brca:	lda $DB00
	ldy t_t3
	clc
	adc anim_vram_lo,y
	tax
	lda anim_vram_hi,y
	tay
.bc_wr:
.bwlo:	stx $8000
.bwhi:	sty $8300
	inc .brcs+1
	bne .bc_i1
	inc .brcs+2
.bc_i1:	inc .bwlo+1
	inc .bwhi+1
	bne .bc_i2
	inc .bwlo+2
	inc .bwhi+2
.bc_i2:	lda .brcs+2
	cmp #$D8
	bcc .bc_lp
	lda .brcs+1
	cmp #<(561 - 512)
	bcc .bc_lp
	inc t_k
	lda t_k
	cmp #3
	beq .pk_done
	jmp .pk_lp
.pk_done:

	inc t_t3
	lda t_t3
	cmp #2
	beq .bpb_done
	jmp .bf_lp
.bpb_done:
	rts

; Build 4 phases of pre-cooked RAW_BAT + mirror NEAR_LO/HI inside LUTBANK ($6C) for 0-upload want_s==0.
build_raw_bat:
	lda #TBANK
	tam #4
	lda #LUTBANK
	tam #6
	lda #$8D
	ldy #$CD
	ldx #16
	jsr copy_chunks32
	stz t_p
.plp:	ldx t_p
	lda raw_off_lo,x
	sta .wlo+1
	sta .whi+1
	lda raw_off_hi,x
	clc
	adc #$C0
	sta .wlo+2
	adc #3
	sta .whi+2
	stz t_celll
	stz t_cellh
	stz t_by
.rlp:	stz t_bx
.clp:	jsr load_cell_slot
	ldx #Z_TILE_LO
	ldy #Z_TILE_HI
	cmp #$FF
	beq .wr
	lda #MAPBANK
	tam #6
	lda t_p
	jsr load_qbuf_phase
	lda t_t3
	clc
	adc s_mbl
	tax
	lda s_mbh
	adc #0
	ora #$10
	tay
.wr:	lda #LUTBANK
	tam #6
.wlo:	stx $FFFF
.whi:	sty $FFFF
	inc .wlo+1
	inc .whi+1
	bne .n1
	inc .wlo+2
	inc .whi+2
.n1:	inc t_celll
	bne .n2
	inc t_cellh
.n2:	inc t_bx
	lda t_bx
	cmp #33
	bne .clp
	inc t_by
	lda t_by
	cmp #17
	bne .rlp
	inc t_p
	lda t_p
	cmp #4
	beq .p_done
	jmp .plp
.p_done:
	rts

is_qbuf_anim:
	ldx #3
.lp:	lda q_buf,x
	cmp q_buf+4,x
	bne .yes
	cmp q_buf+8,x
	bne .yes
	cmp q_buf+12,x
	bne .yes
	dex
	bpl .lp
	clc
	rts
.yes:	sec
	rts

; Shared H-tile prep for slot t_k at shift t_dx (used by make_static_dx & build_single_static_shift).
prep_static_slot_h:
	ldy t_k
	lda #TBANK
	tam #4
	lda SLOT_BY,y
	sta t_by
	lda SLOT_BX,y
	sta t_bx
	lda #MAPBANK
	tam #6
	jsr load_qbuf
	lda #STAGEBANK
	tam #6
	lda #LUTBANK
	tam #4
	lda q_buf
	ldy q_buf+1
	jsr build_h_top
	lda q_buf+2
	ldy q_buf+3
	jmp build_h_bot

emit_static_dy:
	lda t_dy
	jsr build_v_out
	lda t_dy
	asl a
	asl a
	ora t_dx
	sta t_s
	jmp write_static_tile

; Build 4 vertical shifts (dy=0..3) of static slot t_k at horizontal shift t_dx -> GBANK_A/B.
make_static_dx:
	jsr prep_static_slot_h
	stz t_dy
.dy_lp:	jsr emit_static_dy
	inc t_dy
	lda t_dy
	cmp #4
	bne .dy_lp
	rts

build_single_static_shift:
	pha
	and #3
	sta t_dx
	pla
	pha
	lsr a
	lsr a
	sta t_dy
	stz t_k
.lp:	lda t_k
	cmp n_stat
	beq .done
	jsr prep_static_slot_h
	jsr emit_static_dy
	inc t_k
	bra .lp
.done:	plx
	lda #1
	sta STATIC_BUILT,x
	rts

static_dram_ptr:
	lda t_k
	cmp #128
	bcs .sb
	stz t_t1
	lda t_s
	bit #1
	beq .ev
	lda #$10
	sta t_t1
.ev:	lda t_s
	lsr a
	clc
	adc #GBANK_A0
	tam #6
	lda t_k
	bra .ad
.sb:	lda t_s
	lsr a
	lsr a
	lsr a
	clc
	adc #GBANK_B0
	tam #6
	lda t_s
	and #7
	asl a
	asl a
	sta t_t1
	lda t_k
	sec
	sbc #128
.ad:	jsr tile_addr32
	pha
	lda t_t0
	clc
	adc t_t1
	sta t_t0
	pla
	rts

; Write 32 B tile_out -> GBANK_A/B for static slot t_k at shift t_s. Clobbers MPR6, A, t_t0, t_t1.
write_static_tile:
	jsr static_dram_ptr
	sta .wti+3
	lda t_t0
	sta .wti+4
.wti:	tii tile_out, $C000, 32
	rts

tbank_snap_tbl:
	.db $86, 20, $89, 18, $8D, 8, $8E, 8, $91, 8, $92, 8, 0

card_mem_xfer:
	lda t_t3
	bne .sv
	lda t_t0
	sta .r+3
	lda t_t1
	sta .r+4
.r:	tai $1A00, $8000, 32
	bra .adv
.sv:	lda t_t0
	sta .s+1
	lda t_t1
	sta .s+2
.s:	tia $8000, $1A00, 32
.adv:	lda t_t0
	clc
	adc #32
	sta t_t0
	bcc .nc
	inc t_t1
.nc:	dec t_cnt
	bne card_mem_xfer
	rts

tbank_card_xfer:
	sta t_t3
	lda #TBANK
	tam #4
	lda #$20
	ldy #$D9
	ldx #$07
	jsr card_p0_set
	clx
.seg:	lda tbank_snap_tbl,x
	beq .done
	sta t_t1
	inx
	lda tbank_snap_tbl,x
	sta t_cnt
	inx
	stz t_t0
	phx
	jsr card_mem_xfer
	plx
	bra .seg
.done:	rts

stage_card_xfer:
	sta t_t3
	lda #STAGEBANK
	tam #6
	cla
	ldy #$EA
	ldx #$07
	jsr card_p0_set
	stz t_t0
	lda #>$C000
	sta t_t1
	lda #160
	sta t_cnt
	jmp card_mem_xfer

save_ws8_cache:
	lda #1
	jsr tbank_card_xfer
	lda #1
	jsr stage_card_xfer

	tai zero_b, c_hdr, 32
	lda #$4C
	sta c_hdr
	lda #$56
	sta c_hdr+1
	tii ik_sc, c_hdr+2, 6
	tii n_stat, c_hdr+8, 2
	lda n_spanim
	sta c_hdr+11
	lda #$A5
	sta c_hdr+14
	jsr card_p0_d900
	tia c_hdr, $1A00, 32
	rts
card_p0_d900:
	cla
	ldy #$D9
	ldx #$07
	jmp card_p0_set

ensure_static_s:
	tax
	lda STATIC_BUILT,x
	bne .ok
	tma #4
	pha
	tma #6
	pha
	txa
	jsr build_single_static_shift
	jmp pop64_rts
.ok:	rts

bg_warm_ret:
	rts
bg_warm_step:
	lda SPLITN
	cmp #1
	bne bg_warm_ret
	lda STUB_DGEN+1
	sta t_ifr
.w_s2:	lda FRAMES
	cmp t_ifr
	bne bg_warm_ret
	lda SPLITN
	cmp #2
	bne .w_s2

	tma #4
	pha
	tma #6
	pha
	lda #12
	sta t_t3
.w3_lp:	lda warm_dx
	cmp #4
	bcc .w3_chk
	stz bg_warm_pend
	bra .done
.w3_chk:
	ldx warm_dx
	lda STATIC_BUILT,x
	and STATIC_BUILT+4,x
	and STATIC_BUILT+8,x
	and STATIC_BUILT+12,x
	beq .w3_slot
	stz warm_k
	inc warm_dx
	bra .w3_lp
.w3_slot:
	lda FRAMES
	cmp t_ifr
	bne .done
	lda t_t3
	beq .done
	dec t_t3
	lda warm_k
	cmp n_stat
	bcs .w3_fxdone
	sta t_k
	lda warm_dx
	sta t_dx
	jsr make_static_dx
	inc warm_k
	bra .w3_slot
.w3_fxdone:
	ldx warm_dx
	lda #1
	sta STATIC_BUILT,x
	sta STATIC_BUILT+4,x
	sta STATIC_BUILT+8,x
	sta STATIC_BUILT+12,x
	stz warm_k
	inc warm_dx
	bra .w3_lp

.done:	jmp pop64_rts

ps_defs:
	.db 12, 8, 4            ; Initial 3 shifts for Sc60 & Sc68 vertical entry drops

preupload_sload:
	jsr wait_split2
	jsr mwr_set50
	stz mwr_pend
	jsr calc_live_wants
	jsr reset_vis_bufs
	stz t_t3                ; retry if VBlank hits mid-SLOAD
	tii ps_defs, q_buf, 3
	lda up_s
	beq .ps_up
	ldx #2
.ps_ck:	cmp q_buf,x
	beq .ps_up
	dex
	bpl .ps_ck
	sta q_buf
.ps_up:	stz cur_k
.ps_ulp:
	ldx cur_k
	lda q_buf,x
	tay
	lda STATIC_BUILT,y
	beq .ps_unx
	tya
	jsr upload_stat_pool
	ldx cur_k
	lda q_buf,x
	sta pool_s,x
	txa
	jsr lru_touch
.ps_unx:
	inc cur_k
	lda cur_k
	cmp #3
	bne .ps_ulp
.ps_spr:
	jsr upload_spr_and_c2
.ps_done:
	lda up_s
	sta cur_ga_s
	lda up_ps
	sta cur_gc_ps
	lda #1
	sta dirty
	rts

init_row_cell:
	ldx t_by
	lda row_bat_lo,x
	clc
	adc #223
	sta t_celll
	lda row_bat_hi,x
	adc #$80
	sta t_cellh
	stz t_bx
	rts

; ---------------- Setup sub-helpers & Compact Sprite Engine (MPR4=TBANK unless noted)
; Select SAT_68 for Sc68 or SAT_60 for Sc60 (both NSPR=5).
spr_tbl_sel:
	ldx #<SAT_68
	ldy #>SAT_68
	cmp #SC_GYALVA
	bne .s68
	ldx #<SAT_60
	ldy #>SAT_60
.s68:	rts

; Load sprite entry sp_idx from SAT_68/SAT_60 -> sp_r0, sp_c0, sp_vl, sp_wu, sp_hu
load_spr_dims:
	lda sp_idx
	asl a
	asl a
	asl a
	tay
	jsr .rd                 ; +0: Y = 88 + r0*8
	sec
	sbc #88
	lsr a
	lsr a
	lsr a
	sta sp_r0
	iny                     ; skip +1
	jsr .rd                 ; +2: X = 48 + c0*8
	sec
	sbc #48
	lsr a
	lsr a
	lsr a
	sta sp_c0
	iny                     ; skip +3
	jsr .rd                 ; +4: PAT lo = vram_lo >> 1 (with bit 7 = $07xx bit 0)
	asl a
	sta sp_vl
	iny
	iny                     ; skip +5, +6
	jsr .rd                 ; +7: flags
	pha
	and #1
	inc a
	sta sp_wu
	pla
	lsr a
	lsr a
	lsr a
	lsr a
	and #3
	tax
	lda .hu_lut,x
	sta sp_hu
	rts
.hu_lut: .db 1, 2, 0, 4
.rd:
lsd_rd: lda SAT_68,y
	iny
	rts

load_spr_tbl:
	lda s_sc
	jsr spr_tbl_sel
	stx lsd_rd+1
	sty lsd_rd+2
	stz sp_idx
	rts

build_all_sprites:
	jsr load_spr_tbl
	stz cur_sp_p
.sp_lp:	ldx sp_idx
	cpx #5
	bne .sp_go
	jmp save_spr_card
.sp_go:	jsr load_spr_dims
	stz sp_ur
.ur_lp:	stz sp_uc
.uc_lp:	lda sp_ur
	asl a
	clc
	adc sp_r0
	inc a
	sta t_by
	lda sp_uc
	asl a
	clc
	adc sp_c0
	inc a
	sta t_bx
	lda #MAPBANK
	tam #6
	jsr load_qbuf
	cly
	jsr pack_spr_q
	lda sp_ur
	asl a
	adc sp_uc
	asl a
	asl a
	adc sp_vl
	sta t_t0
	lda #$07
	sta t_t1
	jsr vram_to_mawr
	ldy n_spanim
	lda t_t0
	sta SP_ANIM_ML,y
	lda t_t1
	sta SP_ANIM_MH,y
	lda t_t0
	sta u_ml
	lda t_t1
	sta u_mh
	lda #<spr128
	sta tc_rt+1
	lda #>spr128
	sta tc_rt+2
	lda <VDCREG
	pha
	ldx #4
	cla
	jsr tia_ram_vram
	pla
	jsr rest_vdcreg
	jsr is_qbuf_anim
	bcc .uc_nx
	lda n_spanim
	cmp #22
	bcs .uc_nx
	stz t_p
.ap_lp:	lda t_p
	beq .ap_wr
	asl a
	asl a
	tay
	jsr pack_spr_q
.ap_wr:	lda n_spanim
	and #1
	beq .al0
	lda #$80
.al0:	pha
	ldx t_p
	lda sp_p_hi,x
	sta t_t0
	lda n_spanim
	lsr a
	clc
	adc t_t0
	tay
	ldx #$07
	pla
	jsr card_p0_set
	tia spr128, $1A00, 128
	inc t_p
	lda t_p
	cmp #4
	bne .ap_lp
	inc n_spanim
.uc_nx:	inc sp_uc
	lda sp_uc
	cmp sp_wu
	beq .ur_nx
	jmp .uc_lp
.ur_nx:	inc sp_ur
	lda sp_ur
	cmp sp_hu
	beq .sp_nx
	jmp .ur_lp
.sp_nx:	inc sp_idx
	jmp .sp_lp

pack_spr_q:
	phy
	lda #STAGEBANK
	tam #6
	lda #TBANK
	tam #4
	lda q_buf+1,y
	pha
	lda q_buf,y
	ply
	clx
	jsr pack_spr_half
	ply
	lda q_buf+3,y
	pha
	lda q_buf+2,y
	ply
	ldx #16
pack_spr_half:
	stx t_t2
	jsr tile_addr32
	sta .tl+1
	lda t_t0
	sta .tl+2
.tl:	tii $C000, tile_top, 32
	tya
	jsr tile_addr32
	sta .tr+1
	lda t_t0
	sta .tr+2
.tr:	tii $C000, tile_bot, 32
	ldx t_t2
	cly
.pk_lp:	jsr .pk4
	txa
	clc
	adc #32
	tax
	jsr .pk4
	txa
	sec
	sbc #30
	tax
	cpy #16
	bne .pk_lp
	rts
.pk4:	lda tile_bot,y
	sta spr128,x
	lda tile_top,y
	sta spr128+1,x
	lda tile_bot+16,y
	sta spr128+64,x
	lda tile_top+16,y
	sta spr128+65,x
	iny
	rts

; Configure intern_slot/alloc_slot/match_slot_n/store_cell_slot for A=0 (static) or A=1 (anim).
set_intern_pass:
	sta pass_a
	tax
	lda .pg_by,x
	sta as_by+2
	sta ms_by+2
	inc a
	sta as_bx+2
	sta ms_bx+2
	inc a
	sta is_nx1+2
	sta is_nx2+2
	lda .pg_cl,x
	sta sc_pg+1
	rts
.pg_by:	.db >SLOT_BY, >ANIM_BY
.pg_cl:	.db >CELL_SLOT, >CELL_ANIM

alloc_slot:
	ldx pass_a
	ldy n_stat,x
	lda t_by
as_by:	sta SLOT_BY,y
	lda t_bx
as_bx:	sta SLOT_BX,y
	tya
	inc n_stat,x
	rts

load_qbuf:
	phx
	stz t_p
.lp:	jsr load_qbuf_p
	clx
.cp:	lda t_t0,x
	sta q_buf,y
	iny
	inx
	cpx #4
	bne .cp
	inc t_p
	lda t_p
	cmp #4
	bne .lp
	plx
	rts

load_qbuf_p:
	lda t_p
	jsr load_qbuf_phase
	lda t_p
	asl a
	asl a
	tay
	rts

; Read single phase A (0..3) of cell (t_by, t_bx) into t_t0..t_t3 (MPR6 = MAPBANK)
load_qbuf_phase:
	asl a
	asl a
	asl a
	asl a
	asl a
	sta t_px_tmp            ; p * 32
	lda t_bx
	dec a
	and #31
	ora t_px_tmp
	sta .c00+1
	sta .c10+1
	lda t_bx
	and #31
	ora t_px_tmp
	sta .c01+1
	sta .c11+1

	lda t_by
	beq .top0
	clc
	adc #>$BFFF             ; $C0 + by - 1
	sta .c00+2
	sta .c01+2
.c00:	lda $C000
	sta t_t0
.c01:	lda $C000
	sta t_t1
	bra .bot
.top0:	stz t_t0
	stz t_t1

.bot:	lda t_by
	cmp #16
	bcs .bot0
	clc
	adc #>$C000
	sta .c10+2
	sta .c11+2
.c10:	lda $C000
	sta t_t2
.c11:	lda $C000
	sta t_t3
	rts
.bot0:	stz t_t2
	stz t_t3
	rts
t_px_tmp: .db 0

; Lookup/allocate slot with hash X and phase-count Y (1=static, 4=anim), then emit_slot_to_cell.
intern_slot:
	sty match_lim
	lda HASH_HEAD,x
is_lp:	cmp #$FF
	beq is_new
	sta t_k
	phx
	jsr match_slot_n
	plx
	bcs is_fnd
	ldy t_k
is_nx1: lda SLOT_NEXT,y
	bra is_lp
is_fnd:	lda t_k
	jmp store_cell_slot
is_new:	lda pass_a
	bne .al_go
	lda n_stat
	cmp #148
	bcc .al_go
	lda #$FE                ; static pool full (148) -> defer quad to Pass 2 CELL_ANIM
	jmp store_cell_slot
.al_go:	phx
	jsr alloc_slot
	plx
	tay
	lda HASH_HEAD,x
is_nx2: sta SLOT_NEXT,y
	tya
	sta HASH_HEAD,x
	jmp store_cell_slot

match_slot_n:
	lda t_by
	pha
	lda t_bx
	pha
	ldy t_k
ms_by:	lda SLOT_BY,y
	sta t_by
ms_bx:	lda SLOT_BX,y
	sta t_bx
	stz t_p
.lp:	jsr load_qbuf_p
	clx
.cp:	lda t_t0,x
	cmp q_buf,y
	bne .no
	iny
	inx
	cpx #4
	bne .cp
	inc t_p
	lda t_p
match_lim = * + 1
	cmp #4
	bne .lp
	sec
	bra .out
.no:	clc
.out:	pla
	sta t_bx
	pla
	sta t_by
	rts

store_cell_slot:
	pha
	lda t_celll
	sta sc_st+1
sc_pg:	lda #>CELL_SLOT
	clc
	adc t_cellh
	sta sc_st+2
	pla
sc_st:	sta $FFFF
	rts

spr_row_ptr:
	pha
	lsr a
	lsr a
	lsr a
	clc
	adc #>SPR_COV
	tay
	pla
	and #7
	asl a
	asl a
	asl a
	asl a
	asl a
	rts

build_spr_cov:
	lda #>SPR_COV
	jsr tai_z_256
	lda #>(SPR_COV + $100)
	jsr tai_z_256
	jsr load_spr_tbl
.sp:	lda sp_idx
	cmp #5
	beq .x
	jsr load_spr_dims
	asl sp_hu
	asl sp_wu
	stz sp_ur
.ry:	lda sp_r0
	clc
	adc sp_ur
	jsr spr_row_ptr
	sty .w+2
	sta t_t0
	clx
.cx:	txa
	clc
	adc sp_c0
	and #31
	ora t_t0
	tay
	lda #1
.w:	sta SPR_COV,y
	inx
	cpx sp_wu
	bne .cx
	inc sp_ur
	lda sp_ur
	cmp sp_hu
	bne .ry
	inc sp_idx
	bra .sp
.x:	rts

is_cell_spr_covered:
	ldx t_bx
	dex
	txa
	and #31
	sta t_t0
	lda t_bx
	and #31
	sta t_t1
	lda t_by
	beq .top_ok
	dec a
	jsr .chk_row
	bcc .cno
.top_ok:
	lda t_by
	cmp #16
	bcs .yes
	jmp .chk_row
.yes:	sec
	rts
.chk_row:
	jsr spr_row_ptr
	sty .cr1+2
	sty .cr2+2
	tax
	ora t_t0
	tay
.cr1:	lda SPR_COV,y
	beq .cno
	txa
	ora t_t1
	tay
.cr2:	lda SPR_COV,y
	beq .cno
	sec
	rts
.cno:	clc
	rts

load_cell_slot:
	lda t_celll
	sta .ld+1
	lda t_cellh
	clc
	adc #>CELL_SLOT
	sta .ld+2
.ld:	lda $FFFF
	rts

build_h_top:
	stz bh_dst
	bra bh_go
build_h_bot:
	ldx #$20
	stx bh_dst
bh_go:	ldx t_dx
build_h_common:
	bne .shifted
	; dx == 0: copy right tile (Y) directly
	tya
	jsr tile_addr32
	sta .c0+1
	lda t_t0
	sta .c0+2
	lda bh_dst
	sta .c0+3
.c0:	tii $C000, tile_top, 32
	rts

.shifted:
	; left tile A -> .lrd, right tile Y -> .rrd
	jsr tile_addr32
	sta .lrd+1
	lda t_t0
	sta .lrd+2

	tya
	jsr tile_addr32
	sta .rrd+1
	lda t_t0
	sta .rrd+2

	lda .ltab_hi-1,x
	sta .llu+2
	lda .rtab_hi-1,x
	sta .rlu+2

	lda bh_dst
	sta .wr+1

	cly
.hlp:
.lrd:	lda $C000,y
	tax
.llu:	lda $8400,x
	sta .ora_val+1
.rrd:	lda $C000,y
	tax
.rlu:	lda $8100,x
.ora_val: ora #0
.wr:	sta tile_top,y
	iny
	cpy #32
	bne .hlp
	rts
.ltab_hi: .db $84, $82, $80   ; dx=2 -> L6 ($84), dx=4 -> L4 ($82), dx=6 -> L2 ($80)
.rtab_hi: .db $81, $83, $85   ; dx=2 -> R2 ($81), dx=4 -> R4 ($83), dx=6 -> R6 ($85)
bh_dst: .db 0

tile_addr32:
	phx
	ldx #6
	stx t_t0
	ldx #5
.lp:	asl a
	rol t_t0
	dex
	bne .lp
	plx
	rts

build_v_out:
	pha
	lda #STAGEBANK
	tam #6
	pla
	clx
	asl a
	asl a
	beq .vb0
	eor #$0F
	inc a                   ; 16 - top_cnt (12, 8, 4)
	tay
.vt:	lda tile_top,y
	sta tile_out,x
	lda tile_top+16,y
	sta tile_out+16,x
	inx
	iny
	cpy #16
	bne .vt
.vb0:	cly
.vb:	lda tile_bot,y
	sta tile_out,x
	lda tile_bot+16,y
	sta tile_out+16,x
	inx
	iny
	cpx #16
	bne .vb
	rts


