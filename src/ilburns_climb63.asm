
	.include "stubsyms.inc"

; --- Hardware & System Addresses ---
TIMER        = $0C00
CD_READ      = $E009        ; System Card cd_read entry point
SPLITS       = $F3
VDCREG       = $F7          ; System Card active VDC register shadow

MAPZP        = $34          ; near_map bank ($87 in Scene 63)
MODEZP       = $55          ; room scroll mode ($3E in Scene 63)
PROPZP       = $59
NBZP         = $66          ; near tile VRAM base ($02E0 / $01E0)
FBZP         = $6E          ; far tile VRAM base ($0320 / $0220)

LOCKB        = $2025        ; bit 3 ($08) = dark room load; bit 4 ($10) = transition/menu lock
SCENE        = $207C        ; active scene ID (decimal 63 = $3F)
FRAMES       = $2241        ; VBlank frame counter
TXTPAGE      = $2BFD        ; non-zero when dialogue/item text window allocated
ZERO09       = $2D09        ; always 0 in play
CAMX         = $2D0C
CAMY         = $2D0E
FINEX        = $2D10        ; stock fine X (camX & 7)
FINEY        = $2D11        ; stock fine Y (camY & 7)
AREA         = $2F9C        ; active block ID (36 in Block 36)
PASS         = $339F        ; row_draw pass counter (bit 0 selects front/back BAT buffer)
WINDOW       = $36D6        ; non-zero when menu/dialogue/cutscene window active
MENUST       = $3799        ; non-zero on Select / Save-Load screen
MENUPG       = $379B        ; $21 inside Select submenus
PALBG0       = $3C00        ; BG Pal 0 RAM mirror (32 B)
PALBG1       = $3C20        ; BG Pal 1 RAM mirror (32 B, free in Scene 63)
PALBG2       = $3C40        ; BG Pal 2 RAM mirror (32 B)
PALBG3       = $3C60        ; BG Pal 3 RAM mirror (32 B, free in Scene 63)

; --- Resident Engine ($80 at MPR2, $81 at MPR3) ---
ALLOCEND     = $40B3        ; VRAM allocator end pages (48 B, 0-terminated)
BYRLO        = $4AF6        ; playfield Split 0 BYR low flip table (2 B: $FF, $8F)
BYRHI        = $4AF8        ; playfield Split 0 BYR high flip table (2 B: $FF, $00)
SPLITN       = $4B4B
FINEADCX     = $4CC3        ; bank $80: ADC $2D10 (operand low byte at $4CC4)
FINEADCY     = $4CEB        ; bank $80: ADC $2D11 (operand low byte at $4CEC)
ROWGAME      = $5FFF        ; disc_boot flag: 1 = run stock row_draw, 0 = skip
OP_MAWRLO    = $6C85        ; bank $81: stock row 0 MAWR low operand
OP_MAWRHI    = $6C87        ; bank $81: stock row 0 MAWR high operand
ROWCNT       = $6CCF        ; bank $81: row counter (0 on first row)

; --- Module Constants ---
TARGET_SCENE = 63
TARGET_MODE  = $3E
PARTNER_CAVES = 0           ; ilburns_caves bank ($7E) when joined in Block 36
SCENE_60     = 60
SCENE_68     = 68
BK_SELF      = $7B
BK_COLD      = $7C
BK_EQ_BASE   = $68
BK_DATA      = $78          ; SCD bank $78: far_tiles, far_bat, pq_md/bk, eq dir & dedup
COLD_SEC     = 12084

POOL_BASE    = $0772        ; 142 contiguous free tiles ($772..$7FF)
POOL_MAX     = 142
STAGE_MAX    = 64
PURE_BASE    = 64
PURE_MAX     = 78           ; 64 + 78 = 142

COLD_INIT1   = $00          ; Stage 1: LUTs, near_raw/remap, d78_far_tiles & d78_far_bat
COLD_INIT2   = $03          ; Stage 2: scan 16 rows -> $100000 + pure_hpairs + eq_dir
COLD_PURE1   = $06          ; Stage 3: build 1 pure quad (zp_k) x 16 shifts -> Card RAM
COLD_EDGE1   = $09          ; Stage 4: build 1 edge quad (zp_k) x 15 shifts -> SCD $69..$77
COLD_PREP    = $0C          ; Phase A: prepare non-zero (dx, dy) frame
COLD_PREP0   = $0F          ; Phase A: prepare (dx=0, dy=0) frame
COLD_FIN5    = $12          ; Stage 5 init: build Pool 1 tile ID LUTs (p1_tile_lo/hi)
COLD_PREP_CONT = $15
COLD_WS8     = $20          ; WS8 revisit check ($78 + Card $108000) after "CLB63C7C" sig
COLD_XLAT    = $23          ; Translate bat_buf row between Pool 0 and Pool 1 words

zp_p0        = $C8          ; 2B pointer
zp_p1        = $CA          ; 2B pointer
zp_t0        = $CC
zp_t1        = $CD
zp_t2        = $CE
zp_t3        = $CF
zp_tl        = $D0
zp_tr        = $D1
zp_bl        = $D2
zp_br        = $D3
zp_ft        = $D4
zp_dx        = $D5          ; 0, 2, 4, 6
zp_dy        = $D6          ; 0, 2, 4, 6
zp_sh        = $D7
zp_r         = $D8
zp_c         = $D9
zp_nr0       = $DA
zp_nc0       = $DB
zp_k         = $DC
zp_h         = $DD
zp_pal       = $DE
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
	jmp norts

magic:          .db $63, $3F
ac_ok:          .db 0
c7c_card_ok:    .db 0
partner_ok:     .db 0       ; 1 = bank $7A has valid module jump table
partner_inited: .db 0       ; 1 = bank $7A modinit called

mi_z_start = *
ac_checked:     .db 0       ; 1 = ac_detect completed
cold_ok:        .db 0       ; 1 = bank $7C loaded & signature verified
set_stage:      .db 0       ; 0=none, 1=st1, 2=st2, 3=pure, 4=edge, 5=done
fptr_valid:     .db 0       ; 1 = far_map_buf[512] captured
engaged:        .db 0       ; 1 = FINEADCX/Y suppressed
mwr_on:         .db 0
pal_on:         .db 0       ; 1 = PALBG1/3 & VCE $010/$030 active
pool_dirty:     .db 0       ; 1 = VRAM Pool 0 ($772..$7FF) may be non-zero
pool1_dirty:    .db 0       ; 1 = VRAM Pool 1 (p1_h1/h2 zero runs) may be non-zero
b_grid_valid:   .db 0, 0    ; per-buffer 1 = VRAM BAT[b] holds current shifted grid
sav_byr_ok:     .db 0
own_byr:        .db 0       ; non-zero when BYRLO/BYRHI overridden to active_pool
ws8_away:       .db 0
ws8_cache_hit:  .dw 0
ds_z_start = *
ours:           .db 0       ; 1 = rowent claimed current 17-row pass
up_defer:       .db 0       ; 1 = Phase A deferred from rowent to idlework
up_bat_pend:    .db 0
up_bat_bot:     .db 0
up_pend:        .db 0
up_tiles_pend:  .db 0
sl_mode:        .db 0       ; 0=unsliced, 1=PREP0, 2=full_grid, 3=same_grid
pend_2f:        .db 0       ; 1 = pass crossed VBlank; commit active_pool after hidden upload
pend_s0:        .db 0
defer_c_end:    .db 0       ; 1 = 1F slices deferred commit until after Slices 1..3
act_valid:      .db 0       ; 1 = active_pool holds committed (act_cx, act_cy)
alloc_ok:       .db 0       ; 0=invalid, 2=clear(C=0), 3=conflict(C=1) for alloc_fr
alloc_fr:       .db 0
ds_z_end = *
mi_z_end = *

scan_r:         .db 0
near_cnt:       .db 0
hpair_cnt:      .db 0       ; unique pure horizontal pairs (<= 128)
pure_cnt:       .db 0       ; unique pure 2x2 quads (<= 236)
pure_built:     .db 0       ; pure quads prebuilt so far
eq_cnt:         .db 0       ; unique edge 2x2 quads (<= 128)
eq_built:       .db 0       ; edge quads prebuilt so far

p1_h1:          .db 0
p1_h2:          .db 0
cut_sc:         .db 0

cur_gen:        .db 1
cur_sh:         .db 0
nslots:         .db 0
edge_slots:     .db 0       ; upward slots 0 .. edge_slots-1 in stage_buf
pure_slots:     .db 0
pure_sh_lo:     .db 0
pure_sh_cy:     .db 0

bat_r0:         .db 0
bat_r1:         .db 16
up_buf_idx:     .db 0
up_fr:          .db 0
vbl_chk:        .db 0
prep_r0:        .db 0
prep_r1:        .db 16      ; exclusive end row for Phase A slice (4, 8, 12, 16)
sl_idx:         .db 0       ; current slice index 0..3
sl_cur_e:       .db 0
sl_cur_p:       .db 0
up_edge_done:   .db 0
up_pure_done:   .db 64
reprep_idx:     .db 0
reprep_end:     .db 0
sv_nc0:         .db 0
sv_nr0:         .db 0
sv_dx:          .db 0
sv_dy:          .db 0
sl_edge:        .ds 4       ; cumulative edge_slots after rows 3, 7, 11, 15
sl_pure:        .ds 4       ; cumulative 64+pure_slots after rows 3, 7, 11, 15

baselo:         .db $FF, $8F
basehi:         .db $FF, $00
buf_bylo:       .db $FF, $8F
buf_byhi:       .db $FF, $00
active_pool:    .db 0       ; currently displayed BAT/Pool index (0 or 1)
act_cxl:        .db 0
act_cxh:        .db 0
act_cyl:        .db 0
act_cyh:        .db 0
pend_cxl:       .db 0
pend_cxh:       .db 0
pend_cyl:       .db 0
pend_cyh:       .db 0

vram_valid:     .db 0
vram_cx:        .dw $7FFF
vram_cy:        .dw $7FFF

grid_valid:     .db 0
grid_nc0:       .db $FF
grid_nr0:       .db $FF
grid_dxnz:      .db $FF
grid_dynz:      .db $FF
row_is_far:     .ds 16
buf_rfar:       .ds 32

buf_valid:      .db 0, 0
buf_cxl:        .db 0, 0
buf_cxh:        .db 0, 0
buf_cyl:        .db 0, 0
buf_cyh:        .db 0, 0

last_p0_lo:     .db $FF
last_p0_hi:     .db $FF
last_p2_lo:     .db $FF
last_p2_hi:     .db $FF
p2_blk_ok:      .db 0       ; 1 = Pal2[0] == $000 and Pal2[1] == $000

smap:           .db 0
srb4:           .db 0
snb_lo:         .db 0
snb_hi:         .db 0
sfb_lo:         .db 0
sfb_hi:         .db 0
sprop_lo:       .db 0
sprop_hi:       .db 0
saved_key:      .ds 6
cur_key:        .ds 6

sv_mpr3:        .db 0
sv_mpr4:        .db 0
sv_mpr6:        .db 0
sv_vreg:        .db 0
zero_w:         .dw 0
ws8_sig_ref:    .db "CLB63WS8"

; Gate diagnostics
cnt_frames:     .dw 0
cnt_uploads:    .dw 0
cnt_ec_hit:     .dw 0
cnt_ec_miss:    .dw 0
cnt_ondemand:   .dw 0
max_slots_seen: .db 0

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
zp_enter:
	tii $20C8, zp_save, 24
	rts

zp_leave:
	tii zp_save, $20C8, 24
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
ac_detect:
	lda ac_checked
	bne .done
	lda #1
	sta ac_checked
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

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_sig_ref:
	.db "CLB63C7C"

chk_cold_sig:
	ldx #7
.lp:
	lda $C018,x
	cmp cold_sig_ref,x
	bne .bad
	dex
	bpl .lp
	clc
	rts
.bad:
	sec
	rts

ensure_cold7c:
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
	lda c7c_card_ok
	beq .load_cd
	lda ac_ok
	beq .load_cd
	cly
	jsr c7c_card_xfer
	jsr chk_cold_sig
	bcc .ld_ok
.load_cd:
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
.ld_ok:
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

c7c_card_xfer:
	stz $1A02
	lda #$D0
	sta $1A03
	lda #$03
	sta $1A04
	stz $1A05
	stz $1A06
	lda #1
	sta $1A07
	stz $1A08
	lda #$11
	sta $1A09
	stz .c7x_rd+3
	stz .c7x_wr+1
	lda #$C0
	sta .c7x_rd+4
	sta .c7x_wr+2
	clx                     ; 256 * 32 B = 8192 B
.c7x_lp:
	tya
	bne .c7x_wr
.c7x_rd:
	tai $1A00, $C000, 32
	bra .c7x_nx
.c7x_wr:
	tia $C000, $1A00, 32
.c7x_nx:
	lda .c7x_rd+3
	clc
	adc #32
	sta .c7x_rd+3
	sta .c7x_wr+1
	bcc .c7x_nc
	inc .c7x_rd+4
	inc .c7x_wr+2
.c7x_nc:
	dex
	bne .c7x_lp
	rts

cd_zp_save:
	.ds 8

call_cold:
	sta .jmp_op+1
	tma #6
	pha
	lda #BK_COLD
	tam #6
.jmp_op:
	jsr $C000
	pla
	tam #6
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
mwr_set50:
	lda mwr_on
	bne mwr_ret
	lda #$50
	ldx #1
	bra mwr_wr
mwr_set5a:
	lda mwr_on
	beq mwr_ret
	lda #$5A
	clx
mwr_wr:
	stx mwr_on
	tax
	lda <VDCREG
	pha
	php
	sei
	vsel 9
	stx $0002
	stz $0003
	plp
	pla
	sta <VDCREG
	sta $0000
mwr_ret:
	rts

sp_engage:
	lda #1
	sta engaged
	lda #<ZERO09
	sta FINEADCX+1
	sta FINEADCY+1
	rts

sp_restore:
	lda engaged
	beq .x
	lda #<FINEX
	sta FINEADCX+1
	lda #<FINEY
	sta FINEADCY+1
	stz engaged
.x:	rts

save_byr_once:
	lda sav_byr_ok
	bne .x
	tii BYRLO, baselo, 4
	lda #1
	sta sav_byr_ok
.x:	rts

restore_byr:
	lda own_byr
	beq .x
	php
	sei
	tii baselo, BYRLO, 4
	stz own_byr
	plp
.x:	rts

commit_active_pool:
	lda up_buf_idx
	sta active_pool
	lda #1
	sta act_valid
	lda pend_cxl
	sta act_cxl
	lda pend_cxh
	sta act_cxh
	lda pend_cyl
	sta act_cyl
	lda pend_cyh
	sta act_cyh
apply_active_pool:
	php
	sei
	ldy active_pool
	lda buf_bylo,y
	sta BYRLO
	sta BYRLO+1
	lda buf_byhi,y
	sta BYRHI
	sta BYRHI+1
	lda #3
	sta own_byr
	plp
	rts

clear_pal13:
	lda pal_on
	beq .x
	stz zero_w
	stz zero_w+1
	tai zero_w, PALBG1, 32
	tai zero_w, PALBG3, 32
	jsr upload_pal13
	stz pal_on
	lda #$FF
	sta last_p0_lo
	sta last_p2_lo
.x:	rts

upload_pal13:
	php
	sei
	lda #$10
	sta $0402
	stz $0403
	tia PALBG1, $0404, 32
	plp
	php
	sei
	lda #$30
	sta $0402
	stz $0403
	tia PALBG3, $0404, 32
	plp
	rts

zero_vram_run:
	sta <zp_tmp
	tya
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	php
	sei
	st0 #0
	ldy <zp_tmp
	sty $0002
	sta $0003
	vsel 2
	plp
.zlp:
	php
	sei
	tia tile_buf, $0002, 32
	plp
	dex
	bne .zlp
	rts

zero_pool:
	lda pool_dirty
	ora pool1_dirty
	beq .x
	lda <zp_tmp
	pha
	stz zero_w
	stz zero_w+1
	tai zero_w, tile_buf, 32
	lda <VDCREG
	pha
	lda pool_dirty
	beq .chk_p1
	lda #<POOL_BASE
	ldy #>POOL_BASE
	ldx #POOL_MAX
	jsr zero_vram_run
	stz pool_dirty
.chk_p1:
	lda pool1_dirty
	beq .z_done
	ldx #3
.zp1_lp:
	phx
	ldy p1_h2
	cpx #0
	bne .zp1_hi
	ldy p1_h1
.zp1_hi:
	lda .zp1_lo,x
	pha
	lda .zp1_cnt,x
	tax
	pla
	jsr zero_vram_run
	plx
	dex
	bpl .zp1_lp
	stz pool1_dirty
.z_done:
	pla
	sta <VDCREG
	sta $0000
	pla
	sta <zp_tmp
	stz vram_valid
	stz act_valid
	stz grid_valid
	stz b_grid_valid
	stz b_grid_valid+1
	stz buf_valid
	stz buf_valid+1
.x:	rts

.zp1_lo:  .db $D8, $14, $50, $90
.zp1_cnt: .db 40, 24, 48, 30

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

clr_bat_tracking:
	stz zero_w
	stz zero_w+1
	tai zero_w, buf_rfar, 32
	tai zero_w, buf_x0, 32
	rts

disengage_soft:
	stz zero_w
	stz zero_w+1
	tai zero_w, ds_z_start, (ds_z_end - ds_z_start)
	tai zero_w, buf_rfar, 32
	tai zero_w, buf_x0, 32
	jsr sp_restore
	jsr restore_byr
	jsr mwr_set5a
	jsr clear_pal13
	jsr zero_pool
	rts

disengage_full:
	jsr disengage_soft
	stz set_stage
	stz fptr_valid
	stz grid_valid
	stz ws8_away
	ldx #5
	lda #$FF
.k:	sta saved_key,x
	dex
	bpl .k
	rts

alloc_conflict:
	ldx FRAMES
	lda alloc_ok
	beq .scan
	cpx alloc_fr
	bne .scan
	lsr a
	rts
.scan:
	stx alloc_fr
	ldx #0
.lp:
	lda ALLOCEND,x
	beq .ok
	cmp #$77
	bcs .hit
	inx
	cpx #48
	bne .lp
.ok:
	lda #2
	sta alloc_ok
	clc
	rts
.hit:
	lda #3
	sta alloc_ok
	sec
	rts

should_standdown:
	lda LOCKB
	and #$10
	bne .yes
	lda TXTPAGE
	ora MENUST
	bne .yes
	lda cut_sc
	bne .chk_alloc
	lda WINDOW
	bne .yes
.chk_alloc:
	jsr alloc_conflict
	bcs .yes
	clc
	rts
.yes:
	sec
	rts

; ----------------------------------------------------------------------------
; Entry 2: modinit / Entry 6: leave / Entry 1: satbody
; ----------------------------------------------------------------------------
modinit:
	stz c7c_card_ok
	stz zero_w
	stz zero_w+1
	tai zero_w, mi_z_start, (mi_z_end - mi_z_start)
	jsr ac_detect
	lda ac_ok
	beq .mi_done
	jsr ensure_cold7c
	bcs .mi_done
	tma #6
	pha
	lda #BK_COLD
	tam #6
	ldy #1
	jsr c7c_card_xfer
	pla
	tam #6
	lda #1
	sta c7c_card_ok
.mi_done:
	rts

leave:
	jsr disengage_full
norts:
	rts

satbody:
	cli
	jsr .sb_body
	sei
	rts
.sb_body:
	lda engaged
	ora mwr_on
	ora pal_on
	ora pool_dirty
	ora pool1_dirty
	ora own_byr
	beq .sb_early
	lda SCENE
	cmp #TARGET_SCENE
	bne .sb_full
	jsr should_standdown
	bcc .sb_active
	jmp disengage_soft
.sb_full:
	jmp disengage_full
.sb_early:
	rts

.sb_active:
	lda up_defer
	bne .sb_claimed
	lda own_byr
	beq .sb_early
	jmp apply_active_pool

.sb_claimed:
	lda CAMX
	sta pend_cxl
	lda CAMX+1
	sta pend_cxh
	lda CAMY
	sta pend_cyl
	lda CAMY+1
	sta pend_cyh

	; Stationary camera check: if active_pool already displays (pend_cx, pend_cy),
	; keep active_pool without flipping buffers or blocking on 2F passes!
	lda act_valid
	beq .sb_moved
	lda pend_cxl
	cmp act_cxl
	bne .sb_moved
	lda pend_cxh
	cmp act_cxh
	bne .sb_moved
	lda pend_cyl
	cmp act_cyl
	bne .sb_moved
	lda pend_cyh
	cmp act_cyh
	bne .sb_moved
	lda active_pool
	sta up_buf_idx
	stz pend_2f
	stz pend_s0
	lda FRAMES
	cmp up_fr
	beq .sb_stat_ok
	stz STUB_T0OK
.sb_stat_ok:
	jmp apply_active_pool

.sb_moved:
	lda active_pool
	eor #1
	sta up_buf_idx

	; Never commit BYRLO/BYRHI inside satbody: keep active_pool live on scanout until
	; idlework finishes Slice 0 (1F) or the full hidden buffer (2F).
	lda #1
	ldx FRAMES
	cpx up_fr
	beq .sb_mark_1f
	ldx up_fr
	inx
	php
	sei
	cpx FRAMES
	bne .sb_late_cli
	ldx SPLITN
	bne .sb_late_cli
	plp
.sb_mark_1f:
	sta pend_s0
	stz pend_2f
	jmp apply_active_pool

.sb_late_cli:
	plp
.sb_mark_2f:
	sta pend_2f
	stz pend_s0
	stz STUB_T0OK
	jmp apply_active_pool

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
check_room_assets:
	lda <MODEZP
	cmp #TARGET_MODE
	beq .m_ok
	sec
	rts
.m_ok:
	lda <MAPZP
	bne .mp_ok
	sec
	rts
.mp_ok:
	lda <NBZP
	ora <NBZP+1
	bne .nb_ok
	sec
	rts
.nb_ok:
	lda <FBZP
	ora <FBZP+1
	bne .fb_ok
	sec
	rts
.fb_ok:
	lda <MAPZP
	sta cur_key+0
	lda <NBZP
	sta cur_key+1
	lda <NBZP+1
	sta cur_key+2
	lda <FBZP
	sta cur_key+3
	lda <FBZP+1
	sta cur_key+4
	lda SCENE
	sta cur_key+5

	ldx #5
.cmp:
	lda cur_key,x
	cmp saved_key,x
	bne .changed
	dex
	bpl .cmp

	lda ws8_away
	beq .ret_clean

	lda set_stage
	cmp #5
	bcc .changed
	lda cold_ok
	beq .changed
	tma #6
	pha
	lda #BK_COLD
	tam #6
	jsr chk_cold_sig
	pla
	tam #6
	bcs .changed
	lda #COLD_WS8
	jsr call_cold
	bcs .changed

	tma #4
	sta srb4
	lda WINDOW
	sta cut_sc
	lda #1
	sta cur_gen
	sta fptr_valid
	stz ws8_away
	stz vram_valid
	stz act_valid
	stz grid_valid
	stz b_grid_valid
	stz b_grid_valid+1
	stz buf_valid
	stz buf_valid+1
	jsr clr_bat_tracking
	inc ws8_cache_hit
	bne .ret_clean
	inc ws8_cache_hit+1
.ret_clean:
	clc
	rts

.changed:
	stz ws8_away
	ldx #5
.cp:
	lda cur_key,x
	sta saved_key,x
	dex
	bpl .cp
	lda <MAPZP
	sta smap
	lda <NBZP
	sta snb_lo
	lda <NBZP+1
	sta snb_hi
	inc a
	sta p1_h1
	inc a
	sta p1_h2
	lda <FBZP
	sta sfb_lo
	lda <FBZP+1
	sta sfb_hi
	lda <PROPZP
	sta sprop_lo
	lda <PROPZP+1
	sta sprop_hi
	tma #4
	sta srb4
	lda WINDOW
	sta cut_sc

	lda sprop_lo
	clc
	adc #$80
	sta .fcp_init+1
	lda sprop_hi
	adc #0
	sta .fcp_init+2
	lda #<far_map_buf
	sta .fcp_init+3
	lda #>far_map_buf
	sta .fcp_init+4
	ldx #16                 ; 16 * 32 B = 512 B (<= 32B/tii for RCR latency)
.fcp_lp:
.fcp_init:
	tii $9251, far_map_buf, 32
	lda .fcp_init+1
	clc
	adc #32
	sta .fcp_init+1
	bcc .fcp_nc1
	inc .fcp_init+2
.fcp_nc1:
	lda .fcp_init+3
	clc
	adc #32
	sta .fcp_init+3
	bcc .fcp_nc2
	inc .fcp_init+4
.fcp_nc2:
	dex
	bne .fcp_lp
	lda #1
	sta fptr_valid

	stz vram_valid
	stz act_valid
	stz grid_valid
	stz b_grid_valid
	stz b_grid_valid+1
	stz buf_valid
	stz buf_valid+1
	jsr clr_bat_tracking
	lda #1
	sta set_stage
	sec
	rts

; ----------------------------------------------------------------------------
; Entry 0: rowent
; ----------------------------------------------------------------------------
rowent:
	lda ROWCNT
	beq .row0
	lda ours
	bne .claim_rest
	sec
	rts
.claim_rest:
	clc
	rts

.row0:
	stz ours
	lda SCENE
	cmp #TARGET_SCENE
	beq .in_63

	jsr disengage_soft
	lda #1
	sta ws8_away
	jsr restore_row_mawr
	.if PARTNER_CAVES
	lda STUB_CURBLK
	cmp #36
	bne .pass_stock
	stz ROWGAME
	lda #PARTNER_CAVES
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

.in_63:
	jsr ac_detect
	lda ac_ok
	beq .pass_stock

	jsr check_room_assets
	lda set_stage
	beq .pass_stock

	lda LOCKB
	and #$08
	beq .bright
	lda WINDOW
	sta cut_sc
	jsr run_full_dark_setup
	jsr restore_row_mawr
	bra .pass_stock

.bright:
	jsr should_standdown
	bcc .can_claim
	jsr disengage_soft
	jsr restore_row_mawr
	bra .pass_stock

.can_claim:
	jsr ensure_cold7c
	bcs .pass_stock
	lda fptr_valid
	beq .pass_stock

	jsr save_byr_once
	jsr mwr_set50
	jsr sp_engage

	; Lock BYRLO/BYRHI to active_pool so $81:6CD4's INC PASS never switches BAT early.
	; On first claimed pass (own_byr == 0), active front buffer is opposite OP_MAWRHI!
	lda own_byr
	bne .byr_locked
	lda #1
	ldx OP_MAWRHI
	beq .init_ap
	cla
.init_ap:
	sta active_pool
	jsr apply_active_pool
.byr_locked:
	lda FRAMES
	sta up_fr
	lda #1
	sta up_defer
	sta ours
	stz ROWGAME
	clc
	rts

ctx_enter:
	tma #3
	sta sv_mpr3
	tma #4
	sta sv_mpr4
	tma #6
	sta sv_mpr6
	lda <VDCREG
	sta sv_vreg
	jsr zp_enter
	jmp ac_p0_init

ctx_leave:
	jsr zp_leave
	lda sv_vreg
	sta <VDCREG
	sta $0000
	lda sv_mpr6
	tam #6
	lda sv_mpr4
	tam #4
	lda sv_mpr3
	tam #3
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
run_full_dark_setup:
	lda set_stage
	beq .ds_early
	cmp #5
	bcs .ds_early
	jsr ensure_cold7c
	bcc .ds_enter
.ds_early:
	rts
.ds_enter:
	jsr ctx_enter

.ds_loop:
	lda set_stage
	cmp #1
	bne .ds_st2
	lda #COLD_INIT1
	jsr call_cold
	bra .ds_loop

.ds_st2:
	cmp #2
	bne .ds_st3
	lda #COLD_INIT2
	jsr call_cold
	bra .ds_loop

.ds_st3:
	cmp #3
	bne .ds_st4
	lda #BK_DATA
	tam #4
.ds_p_lp:
	ldx pure_built
	cpx pure_cnt
	bcc .ds_p1
	lda #4
	sta set_stage
	bra .ds_loop
.ds_p1:
	stx <zp_k
	lda #COLD_PURE1
	jsr call_cold
	inc pure_built
	bra .ds_p_lp

.ds_st4:
	cmp #4
	bne .ds_out
	lda #BK_DATA
	tam #4
.ds_e_lp:
	ldx eq_built
	cpx eq_cnt
	bcc .ds_e1
	lda #COLD_FIN5
	jsr call_cold
	lda #5
	sta set_stage
	bra .ds_out
.ds_e1:
	stx <zp_k
	lda #COLD_EDGE1
	jsr call_cold
	inc eq_built
	bra .ds_e_lp

.ds_out:
	jmp ctx_leave
.ds_ret:
	rts

; ----------------------------------------------------------------------------
; Phase A RAM-Only Preparation (called from rowent at Row 0; NO VRAM BAT write!)
; ----------------------------------------------------------------------------
run_phase_a_only:
	lda set_stage
	cmp #5
	bcs .st5_rdy
	jsr run_full_dark_setup
.st5_rdy:
	jsr ctx_enter
	jsr phase_a_inner
.pa_done:
	jmp ctx_leave

phase_a_inner:
	jsr mwr_set50
	jsr sp_engage

	lda pal_on
	beq .pa_pal
	lda PALBG0+4
	cmp last_p0_lo
	bne .pa_pal
	lda PALBG0+5
	cmp last_p0_hi
	bne .pa_pal
	lda PALBG2+4
	cmp last_p2_lo
	bne .pa_pal
	lda PALBG2+5
	cmp last_p2_hi
	beq .pa_pal_ok
.pa_pal:
	jsr sync_pals
	lda #1
	sta pal_on
.pa_pal_ok:
	stz sl_mode

	ldx up_buf_idx
	lda buf_valid,x
	beq .pa_need_prep
	lda CAMX
	cmp buf_cxl,x
	bne .pa_need_prep
	lda CAMX+1
	cmp buf_cxh,x
	bne .pa_need_prep
	lda CAMY
	cmp buf_cyl,x
	bne .pa_need_prep
	lda CAMY+1
	cmp buf_cyh,x
	bne .pa_need_prep

	stz up_pend
	stz up_bat_pend
	stz up_tiles_pend
	rts

.pa_need_prep:
	lda CAMX
	clc
	adc #16
	sta <zp_t0
	lda CAMX+1
	adc #0
	sta <zp_t1
	bpl .x_pos
	stz <zp_t0
	stz <zp_t1
.x_pos:
	lda <zp_t0
	and #6
	sta <zp_dx
	sta sv_dx
	lda <zp_t1
	lsr a
	ror <zp_t0
	lsr a
	ror <zp_t0
	lsr a
	ror <zp_t0
	lda <zp_t0
	cmp #97
	bcc .nc_ok
	lda #96
.nc_ok:
	sta <zp_nc0
	sta sv_nc0

	lda CAMY+1
	bmi .y_zero
	sta <zp_t1
	lda CAMY
	sta <zp_t0
	bra .y_ok
.y_zero:
	stz <zp_t0
	stz <zp_t1
.y_ok:
	lda <zp_t0
	and #6
	sta <zp_dy
	sta sv_dy
	lda <zp_t1
	lsr a
	lda <zp_t0
	ror a
	lsr a
	lsr a
	cmp #49
	bcc .nr_ok
	lda #48
.nr_ok:
	sta <zp_nr0
	sta sv_nr0

	lda <zp_dx
	lsr a
	sta <zp_t0
	lda <zp_dy
	asl a
	ora <zp_t0
	sta <zp_sh
	bne .prep_shifted

	stz cur_sh
	lda #COLD_PREP0
	jsr call_cold
	stz grid_valid
	stz b_grid_valid
	stz b_grid_valid+1
	stz nslots
	stz edge_slots
	stz pure_slots
	bra .mark_vram

.prep_shifted:
	sta cur_sh
	and #7
	asl a
	asl a
	asl a
	asl a
	asl a
	sta pure_sh_lo          ; (zp_sh & 7) << 5
	lda <zp_sh
	lsr a
	lsr a
	lsr a
	sta pure_sh_cy          ; zp_sh >> 3 (0 or 1)

	ldx #3
	lda prep_r1
	cmp #16
	bcs .ps_sli
	clx
.ps_sli:
	stx sl_idx
	lda #COLD_PREP
	jsr call_cold
	lda nslots
	cmp max_slots_seen
	bcc .mark_vram
	sta max_slots_seen

.mark_vram:
	stz buf_valid
	stz buf_valid+1
	lda #1
	sta vram_valid
	lda CAMX
	sta vram_cx
	lda CAMX+1
	sta vram_cx+1
	lda CAMY
	sta vram_cy
	lda CAMY+1
	sta vram_cy+1
	inc cnt_frames
	bne .pa_sched_b
	inc cnt_frames+1

.pa_sched_b:
	lda #1
	sta up_pend
	stz up_bat_pend
	ldx up_buf_idx
	lda b_grid_valid,x
	bne .bat_b_ok
	lda #1
	sta up_bat_pend
.bat_b_ok:
	stz up_edge_done
	lda #PURE_BASE
	sta up_pure_done
	stz up_tiles_pend
	lda sl_mode
	cmp #2
	beq .has_tiles_b
	lda nslots
	beq .no_tiles_b
.has_tiles_b:
	lda #1
	sta up_tiles_pend
	ldx up_buf_idx
	bne .dirty_p1
	sta pool_dirty
	rts
.dirty_p1:
	sta pool1_dirty
	rts
.no_tiles_b:
	lda sl_mode
	bne .pa_ret
	lda up_bat_pend
	bne .pa_ret
	jmp mark_buf_valid_cur
.pa_ret:
	rts

mark_buf_valid_cur:
	ldx up_buf_idx
	lda #1
	sta buf_valid,x
	lda vram_cx
	sta buf_cxl,x
	lda vram_cx+1
	sta buf_cxh,x
	lda vram_cy
	sta buf_cyl,x
	lda vram_cy+1
	sta buf_cyh,x
	rts

; Helper to execute hidden-BAT upload cleanly (all 16 rows on 2F / deferred pass)
run_deferred_bat:
	stz up_bat_pend
	stz up_bat_bot
	stz bat_r0
	lda #16
	sta bat_r1
rdb_enter:
	jsr ctx_enter
	lda #BK_COLD
	tam #6
	jsr do_bat_upload
	jmp ctx_leave

; ----------------------------------------------------------------------------
; Entry 3: idlework / Entry 4: idlelate / Entry 5: lateup
; ----------------------------------------------------------------------------
idlework:
	lda ac_ok
	bne .iw_ac
	rts
.iw_ac:
	lda SCENE
	cmp #TARGET_SCENE
	beq .iw_sc
	rts
.iw_sc:
	lda LOCKB
	and #$08
	beq .iw_bright
	jmp run_full_dark_setup

.iw_bright:
	jsr should_standdown
	bcc iw_do_upload
	jmp disengage_soft

idlelate:
lateup:
	lda ac_ok
	beq .lu_early
	lda SCENE
	cmp #TARGET_SCENE
	bne .lu_early
	jsr should_standdown
	bcc .do_upload_work
.lu_early:
	rts
.do_upload_work:
iw_do_upload = .do_upload_work
	lda pend_s0
	beq .uw_2f_or_stat
	lda FRAMES
	cmp up_fr
	beq .uw_go_1f
	ldx up_fr
	inx
	sei
	cpx FRAMES
	bne .uw_1f_late_cli
	lda SPLITN
	bne .uw_1f_late_cli
	cli
.uw_go_1f:
	jmp finish_1f_slices
.uw_1f_late_cli:
	cli
	stz pend_s0
	lda #1
	sta pend_2f

.uw_2f_or_stat:
	lda up_defer
	beq .uw_chk_2f
	stz up_defer
	lda #16
	sta prep_r1
	jsr run_phase_a_only

.uw_chk_2f:
	lda up_bat_pend
	beq .uw_2f_go
	jsr run_deferred_bat
.uw_2f_go:
	lda up_tiles_pend
	beq .uw_2f_c
	jsr run_tiles_upload
.uw_2f_c:
	lda pend_2f
	beq .uw_ret
	stz pend_2f
	jmp commit_after_s0
.uw_ret:
	rts

commit_after_s0:
	ldx up_fr
	inx
.cas_cur_s0:
	cpx FRAMES
	bne .cas_flip
	lda SPLITN
	beq .cas_cur_s0
.cas_flip:
	jsr commit_active_pool
	lda FRAMES
.cas_wf:
	cmp FRAMES
	beq .cas_wf
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
finish_1f_slices:
	stz pend_s0
	stz defer_c_end
	lda up_defer
	beq .f1s_enter
	lda set_stage
	cmp #5
	bcs .f1s_enter
	jsr run_full_dark_setup
.f1s_enter:
	jsr ctx_enter
	lda up_defer
	beq .f1s_s0_bat
	stz up_defer
	lda #4
	sta prep_r1
	jsr phase_a_inner
.f1s_s0_bat:
	lda #BK_COLD
	tam #6
	lda up_bat_pend
	beq .f1s_s0_til
	stz up_bat_pend
	lda #1
	sta up_bat_bot
	stz bat_r0
	lda #4
	sta bat_r1
	jsr do_bat_upload
.f1s_s0_til:
	cly
	jsr f1s_tiles_y
.f1s_chk_sl:
	lda sl_mode
	bne .f1s_go
	jsr try_commit_1f
	jmp .f1s_leave
.f1s_go:
	lda sv_nc0
	sta <zp_nc0
	lda sv_nr0
	sta <zp_nr0
	lda sv_dx
	sta <zp_dx
	lda sv_dy
	sta <zp_dy
	lda cur_sh
	sta <zp_sh

	lda #1
	sta sl_idx
.f1s_lp:
	lda <zp_nc0
	asl a
	sta <zp_t3
	ldy sl_idx
	lda sl_r0_tbl,y
	sta prep_r0
	sta <zp_r
	sta bat_r0
	lda sl_r1_tbl,y
	sta prep_r1
	sta bat_r1
	lda #BK_DATA
	tam #4
	lda cur_sh
	clc
	adc #BK_EQ_BASE
	ldx sl_mode
	dex
	bne .f1s_sh
	lda smap
.f1s_sh:
	tam #3
	jsr $C015               ; COLD_PREP_CONT direct (MPR6=BK_COLD already)
	lda up_bat_bot
	beq .f1s_til
	jsr do_bat_upload
.f1s_til:
	ldy sl_idx
	jsr f1s_tiles_y
.f1s_nx:
	lda sl_idx
	cmp #1
	bne .f1s_chk_d2
	lda FRAMES
	cmp up_fr
	bne .f1s_d2
	lda SPLITN
	cmp #1
	beq .f1s_try_c
.f1s_d2:
	lda #2
	sta defer_c_end
	bra .f1s_nx_go
.f1s_chk_d2:
	lda defer_c_end
	cmp #2
	bne .f1s_nx_go
.f1s_try_c:
	jsr try_commit_1f
.f1s_nx_go:
	inc sl_idx
	lda sl_idx
	cmp #4
	bcc .f1s_lp

	lda nslots
	beq .f1s_noup
	cmp max_slots_seen
	bcc .f1s_ms_ok
	sta max_slots_seen
.f1s_ms_ok:
	inc cnt_uploads
	bne .f1s_noup
	inc cnt_uploads+1
.f1s_noup:
	stz sl_mode
	stz up_bat_bot
	stz up_tiles_pend
	stz up_pend
	jsr mark_buf_valid_cur
.f1s_leave:
	jsr ctx_leave
	lda defer_c_end
	beq .f1s_ret
	dec a
	beq .f1s_do_2f
.f1s_w2:
	jsr try_commit_1f
	lda defer_c_end
	beq .f1s_ret
	dec a
	bne .f1s_w2
.f1s_do_2f:
	stz defer_c_end
	jmp commit_after_s0
.f1s_ret:
	rts

f1s_tiles_y:
	lda up_tiles_pend
	beq .fty_ret
	lda sl_edge,y
	sta sl_cur_e
	lda sl_pure,y
	sta sl_cur_p
	lda up_edge_done
	cmp sl_cur_e
	bcc .fty_go
	lda up_pure_done
	cmp sl_cur_p
	bcs .fty_ret
.fty_go:
	lda cur_sh
	clc
	adc #BK_EQ_BASE
	tam #3
	jmp rst_upload_body
.fty_ret:
	rts

try_commit_1f:
	lda FRAMES
	cmp up_fr
	bne .tcf_f1
	lda SPLITN
	bne .tcf_commit
	lda #2
	bra .tcf_set
.tcf_f1:
	ldx up_fr
	inx
	sei
	cpx FRAMES
	bne .tcf_d1_cli
	lda SPLITN
	bne .tcf_d1_cli
.tcf_commit:
	jsr commit_active_pool
	cli
	stz defer_c_end
	rts
.tcf_d1_cli:
	cli
	lda #1
.tcf_set:
	sta defer_c_end
	rts
sl_r0_tbl:      .db 0, 4, 10, 14
sl_r1_tbl:      .db 4, 10, 14, 16

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
run_tiles_upload:
	inc cnt_uploads
	bne .rtu_cu
	inc cnt_uploads+1
.rtu_cu:
	lda sl_edge+3
	sta sl_cur_e
	lda sl_pure+3
	sta sl_cur_p
	lda up_edge_done
	cmp sl_cur_e
	bcc .rst_go
	lda up_pure_done
	cmp sl_cur_p
	bcs .rtu_done
.rst_go:
	jsr ctx_enter
	lda cur_sh
	clc
	adc #BK_EQ_BASE
	tam #3
	lda #BK_COLD
	tam #6
	jsr rst_upload_body
	jsr ctx_leave
.rtu_done:
	stz up_tiles_pend
	stz up_pend
	jmp mark_buf_valid_cur

rst_upload_body:

	ldx up_edge_done
	cpx sl_cur_e
	bcs .rst_pure
	cpx #40
	bcs .rst_ehi
	lda sl_cur_e
	cmp #40
	bcc .rst_eg0
	lda #40
.rst_eg0:
	sta <zp_t1
	jsr upload_edge_range
	ldx #40
	cpx sl_cur_e
	bcs .rst_edone
.rst_ehi:
	lda sl_cur_e
	sta <zp_t1
	jsr upload_edge_range
.rst_edone:
	lda sl_cur_e
	sta up_edge_done

.rst_pure:
	ldx up_pure_done
	cpx sl_cur_p
	bcs .rst_out
	cpx #112
	bcs .rst_phi
	lda sl_cur_p
	cmp #112
	bcc .rst_pg0
	lda #112
.rst_pg0:
	sta <zp_t0
	jsr upload_pure_range
	ldx #112
	cpx sl_cur_p
	bcs .rst_pdone
.rst_phi:
	lda sl_cur_p
	sta <zp_t0
	jsr upload_pure_range
.rst_pdone:
	lda sl_cur_p
	sta up_pure_done

.rst_out:
	rts

; Set VDC MAWR for slot X in active back Pool (Pool 0 or Pool 1) and latch vbl_chk = FRAMES.
; Preserves X and Y; uses A and <zp_tmp.
reset_pool_mawr_x:
	lda up_buf_idx
	beq .pm_p0
	lda p1_tile_lo,x
	sta <zp_tmp
	lda p1_tile_hi,x
	bra .pm_sh
.pm_p0:
	txa
	clc
	adc #<POOL_BASE
	sta <zp_tmp
	lda #>POOL_BASE
.pm_sh:
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	asl <zp_tmp
	rol a
	sei
	pha
	lda FRAMES
	sta <zp_t2
	st0 #0
	lda <zp_tmp
	sta $0002
	pla
	sta $0003
	lda #2
	sta <VDCREG
	sta $0000
	cli
	rts

upload_edge_range:
.es_reseek:
	jsr reset_pool_mawr_x
.es_up_lp:
	lda es_src_lo,x
	sta .es_tia+1
	lda es_src_hi,x
	sta .es_tia+2
	sei
	lda FRAMES
	cmp <zp_t2
	bne .es_vbl_cli
.es_tia:
	tia $6000, $0002, 32
	cli
	inx
	cpx <zp_t1
	bcc .es_up_lp
	rts
.es_vbl_cli:
	cli
	bra .es_reseek

upload_pure_range:
.ps_reseek:
	jsr reset_pool_mawr_x
.ps_lp:
	lda pure_up_bk,x
	cmp #$72
	bcc .ps_card
	sta .ps_scd_tia+2
	lda pure_up_md,x
	sta .ps_scd_tia+1
	sei
	lda FRAMES
	cmp <zp_t2
	bne .ps_vbl_c1
.ps_scd_tia:
	tia $7200, $0002, 32
	cli
	inx
	cpx <zp_t0
	bcc .ps_lp
	rts
.ps_vbl_c1:
	cli
	bra .ps_reseek

.ps_card:
	sta $1A04
	lda pure_sh_lo
	sta $1A02
	lda pure_up_md,x
	ora pure_sh_cy
	sta $1A03
	sei
	lda FRAMES
	cmp <zp_t2
	bne .ps_vbl_c1
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	cli
	sei
	lda FRAMES
	cmp <zp_t2
	beq .ps_h2_ok
	cli
	jmp .ps_reseek
.ps_h2_ok:
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	lda $1A00
	sta $0002
	lda $1A00
	sta $0003
	cli
	inx
	cpx <zp_t0
	bcs .ps_done
	jmp .ps_lp
.ps_done:
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
do_bat_upload:
	lda #BK_DATA
	tam #4
	lda #2
	sta <VDCREG
	lda FRAMES
	sta vbl_chk
	ldx up_buf_idx
	bne .buf1
	lda #$02
	sta <zp_p1
	stz <zp_p1+1
	stz <zp_t1
	bra .bat_go
.buf1:
	lda #$82
	sta <zp_p1
	lda #$04
	sta <zp_p1+1
	lda #16
	sta <zp_t1

.bat_go:
	lda bat_r0
	stz <zp_t2
	lsr a
	ror <zp_t2
	lsr a
	ror <zp_t2              ; A = bat_r0 >> 2 (0..3), <zp_t2 = (bat_r0 & 3) << 6
	pha
	lda <zp_t2
	clc
	adc <zp_p1
	sta <zp_p1
	pla
	sta <zp_t0              ; page offset 0..3 for .row_lp
	adc <zp_p1+1
	sta <zp_p1+1
	ldx bat_r0

.row_lp:
	txa
	ora <zp_t1
	tay
	lda row_is_far,x
	beq .row_near
	lda buf_rfar,y
	beq .rf_up
	jmp .row_adv
.rf_up:
	lda #1
	sta buf_rfar,y
	lda buf_x0,y
	cmp #64
	bcc .rf_part
	lda #64
	sta buf_x0,y
	jmp .row_adv
.rf_part:
	sta <zp_tmp
	lda #64
	sta buf_x0,y
	lda #>d78_far_bat
	bra .src_direct
.row_near:
	cla
	sta buf_rfar,y
	lda cur_sh
	beq .no_xlat
	lda up_buf_idx
	cmp row_pool,x
	beq .no_xlat
	jsr $C023               ; COLD_XLAT (MPR6 = BK_COLD already mapped)
	txa
	ora <zp_t1
	tay
.no_xlat:
	lda row_x0,x
	cmp buf_x0,y
	bcc .ux_r0
	lda buf_x0,y
	sta <zp_tmp
	lda row_x0,x
	sta buf_x0,y
	bra .ux_ok
.ux_r0:
	sta <zp_tmp
	sta buf_x0,y
.ux_ok:
	lda #>bat_buf
.src_direct:
	clc
	adc <zp_t0
	sta .b_tia1+2
	sta .b_tia2+2
	lda <zp_tmp
	lsr a
	clc
	adc <zp_p1
	sta .m_cur_lo+1
	lda <zp_p1+1
	sta .m_cur_hi+1
	lda <zp_t2
	clc
	adc <zp_tmp
	sta .b_tia1+1
	lda <zp_tmp
	cmp #32
	bcc .two_halves
	lda #64
	sec
	sbc <zp_tmp
	sta .b_tia1+5
	stz <zp_t3
	bra .row_redo
.two_halves:
	lda #32
	sec
	sbc <zp_tmp
	sta .b_tia1+5
	lda <zp_t2
	ora #$20
	sta .b_tia2+1
	lda #1
	sta <zp_t3

.row_redo:
	sei
	lda FRAMES
	sta vbl_chk
	st0 #0
.m_cur_lo: st1 #$02
.m_cur_hi: st2 #$00
	st0 #2
.b_tia1: tia bat_buf, $0002, 32
	cli
	lda <zp_t3
	beq .row_adv
	sei
	lda FRAMES
	cmp vbl_chk
	bne .row_vbl
.b_tia2: tia bat_buf+32, $0002, 32
	cli

.row_adv:
	lda <zp_p1
	clc
	adc #$40
	sta <zp_p1
	bcc .m_nc
	inc <zp_p1+1
.m_nc:
	lda <zp_t2
	clc
	adc #64
	sta <zp_t2
	bcc .b_nc
	inc <zp_t0
.b_nc:
	inx
	cpx bat_r1
	bcc .go_row_lp
	bra .rows_done
.go_row_lp:
	jmp .row_lp

.rows_done:
	lda bat_r1
	cmp #16
	bcc .dbu_ret
	ldx up_buf_idx
	lda cur_sh
	beq .no_bgv
	lda #1
	sta b_grid_valid,x
.no_bgv:
	lda up_tiles_pend
	bne .dbu_ret
	jsr mark_buf_valid_cur
.dbu_ret:
	rts
.row_vbl:
	cli
	bra .row_redo

; ----------------------------------------------------------------------------
; sync_pals: Build PALBG1 (Group A) & PALBG3 (Group B) from PALBG0 & PALBG2
; ----------------------------------------------------------------------------
sync_pals:
	lda PALBG0+4
	sta last_p0_lo
	lda PALBG0+5
	sta last_p0_hi
	lda PALBG2+4
	sta last_p2_lo
	lda PALBG2+5
	sta last_p2_hi

	stz p2_blk_ok
	lda PALBG2
	ora PALBG2+1
	ora PALBG2+2
	ora PALBG2+3
	bne .cp2
	lda #1
	sta p2_blk_ok

.cp2:
	tii PALBG2, PALBG1, 18
	tii PALBG2, PALBG3, 18
	tii PALBG0+4, PALBG1+18, 8
	tii PALBG0+4, PALBG3+18, 8
	tii PALBG0+14, PALBG1+26, 6
	tii PALBG0+12, PALBG3+26, 2
	tii PALBG0+22, PALBG3+28, 4
	jmp upload_pal13

read_vram_tile:
	lda <zp_p0
	asl a
	sta <zp_t0
	lda <zp_p0+1
	rol a
	sta <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	asl <zp_t0
	rol <zp_t1
	php
	sei
	st0 #1
	lda <zp_t0
	sta $0002
	lda <zp_t1
	sta $0003
	st0 #2
	tai $0002, c_tbuf0, 32
	plp
	rts

read_raw_tbuf0:
	ldy #$40
	.db $2C
read_remap_tbuf0:
	ldy #$44
	jsr set_tile_p0_ay
	tai $1A00, c_tbuf0, 32
	rts
read_raw_tbuf1:
	ldy #$40
	.db $2C
read_remap_tbuf1:
	ldy #$44
	jsr set_tile_p0_ay
	tai $1A00, c_tbuf1, 32
	rts
set_tile_p0_ay:
	sty .stp_or+1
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
.stp_or:
	ora #$40
	sta $1A03
	lda #$10
	sta $1A04
	rts

zp_save:
	.ds 24

	.if (* > $B100)
	.fail "Bank 0 code exceeded $B100 scratch boundary!"
	.endif

far_map_buf     = $B100         ; 512 B ($B100-$B2FF)
pure_ready      = $B300         ; 256 B ($B300-$B3FF, Stages 1..3 only)
; Stage 5 runtime reuse of dead Stage 3 pure_ready ($B300-$B3DF):
pure_up_md      = $B300 - PURE_BASE
pure_up_bk      = $B350 - PURE_BASE
row_q           = $B3A0         ; 64 B  ($B3A0-$B3DF: interleaved [kind_id, eq_id] * 32)
buf_x0          = $B3E0         ; 32 B  ($B3E0-$B3FF: Stage 5 per-buf leftmost non-far byte)
; Stages 1..4 setup scratch sharing Stage 5 runtime stage_buf ($B800-$B8BF):
code2idx        = $B800         ; 128 B ($B800-$B87F, Stages 1..2 only)
idx_grp_a       = $B880         ; 32 B  ($B880-$B89F, Stages 1..4 only)
tile_buf        = $B8A0         ; 32 B  ($B8A0-$B8BF, Stage 3 & disengage only)
lut_shl2        = $BA00         ; 256 B (Stages 1..4 only; Stage 5 reuses stage_buf)
lut_shr6        = $BB00         ; 256 B
lut_shl4        = $BC00         ; 256 B
lut_shr4        = $BD00         ; 256 B
lut_shl6        = $BE00         ; 256 B
lut_shr2        = $BF00         ; 256 B

bat_buf         = $B400         ; 1024 B ($B400-$B7FF)
stage_buf       = $B800         ; 2048 B ($B800-$BFFF, 64 edge slots)

d78_far_tiles   = $8000         ; 144 * 32 = 4608 B ($8000-$91FF)
d78_far_bat     = $9200         ; 512 * 2  = 1024 B ($9200-$95FF)
d78_pq_md       = $9600         ; 256 B ($9600-$96FF)
d78_pq_bk       = $9700         ; 256 B ($9700-$97FF)
d78_eq_tl       = $9800         ; 128 B ($9800-$987F)
d78_eq_tr       = $9880         ; 128 B ($9880-$98FF)
d78_eq_bl       = $9900         ; 128 B ($9900-$997F)
d78_eq_br       = $9980         ; 128 B ($9980-$99FF)
d78_eq_next     = $9A00         ; 128 B ($9A00-$9A7F, Stage 2 only)
d78_eq_ready    = $9A80         ; 128 B ($9A80-$9AFF, Stages 1..4 only)
d78_eq_head     = $9B00         ; 64 B  ($9B00-$9B3F, Stages 1..2 only)
; Stage 5 runtime reuse of dead $9A00-$9BFF in SCD Bank $78:
pure_gen        = $9A00         ; 256 B ($9A00-$9AFF)
pure_slot       = $9B00         ; 256 B ($9B00-$9BFF)
d78_ef_gen      = $9C00         ; 64 B  ($9C00-$9C3F)
d78_ef_eq       = $9C40         ; 64 B  ($9C40-$9C7F)
d78_ef_ft       = $9C80         ; 64 B  ($9C80-$9CBF)
d78_ef_slot     = $9CC0         ; 64 B  ($9CC0-$9CFF)
d78_eq_lo       = $9D00         ; 128 B ($9D00-$9D7F: (eq * 32) & $FF)
d78_eq_hi       = $9D80         ; 128 B ($9D80-$9DFF: $60 | ((eq * 32) >> 8))
d78_ft_lo       = $9E00         ; 144 B ($9E00-$9E8F: (ft * 32) & $FF)
d78_ft_hi       = $9EA0         ; 144 B ($9EA0-$9F2F: $80 | ((ft * 32) >> 8))
d78_ft_blk      = $9F40         ; 144 B ($9F40-$9FCF: 1 if far tile pixels are all 0/1)
d78_ws8_sig     = $9FF8         ; 8 B   ($9FF8-$9FFF: "CLB63WS8" revisit sentinel)


	.bank 1
	.org $C000

	jmp cold_init_stage1    ; +$00 (COLD_INIT1)
	jmp cold_init_stage2    ; +$03 (COLD_INIT2)
	jmp cold_build_pure1    ; +$06 (COLD_PURE1)
	jmp cold_build_edge1    ; +$09 (COLD_EDGE1)
	jmp cold_prep_frame     ; +$0C (COLD_PREP)
	jmp cold_prep_zero      ; +$0F (COLD_PREP0)
	jmp cold_init_pool1     ; +$12 (COLD_FIN5)
	jmp cold_prep_cont      ; +$15 (COLD_PREP_CONT)

	.db "CLB63C7C"
	jmp cold_ws8_check      ; +$20 (COLD_WS8)
	jmp cold_xlat_row       ; +$23 (COLD_XLAT)

cold_ws8_check:
	tma #4
	pha
	lda #BK_DATA
	tam #4
	ldx #7
.w_chk78:
	lda d78_ws8_sig,x
	cmp ws8_sig_ref,x
	bne .w_miss
	dex
	bpl .w_chk78
	jsr ac_p0_init
	stz $1A02
	lda #$80
	sta $1A03
	lda #$10
	sta $1A04
	ldx #0
.w_chk_ac:
	lda $1A00
	cmp ws8_sig_ref,x
	bne .w_miss
	inx
	cpx #8
	bne .w_chk_ac
	clx
.w_clr78:
	stz pure_gen,x
	stz d78_ef_gen,x
	inx
	bne .w_clr78
	jsr init_bb_x0
	pla
	tam #4
	clc
	rts
.w_miss:
	pla
	tam #4
	sec
	rts

cold_xlat_row:
	sta row_pool,x
	tay
	lda row_x1,x
	sec
	sbc row_x0,x
	bcc .xl_early
	bne .xl_go
.xl_early:
	rts
.xl_go:
	sta <zp_tmp
	phx
	lda <zp_t2
	clc
	adc row_x0,x
	sta .xl_rlo+1
	sta .xl_wlo+1
	sta .xl1_rlo+1
	sta .xl1_wlo+1
	ora #1
	sta .xl_rhi+1
	sta .xl_whi+1
	sta .xl1_rhi+1
	sta .xl1_whi+1
	and #$FE
	clc
	adc #2
	sta .xl2_rlo+1
	sta .xl2_wlo+1
	ora #1
	sta .xl2_rhi+1
	sta .xl2_whi+1
	lda #>xlat_1to0_lo
	ldx #>xlat_1to0_hi
	cpy #0
	beq .xl_dir
	lda #>xlat_0to1_lo
	ldx #>xlat_0to1_hi
.xl_dir:
	sta .xl_tlo+2
	stx .xl_thi+2
	sta .xl1_tlo+2
	stx .xl1_thi+2
	sta .xl2_tlo+2
	stx .xl2_thi+2
	lda #>bat_buf
	clc
	adc <zp_t0
	sta .xl_rlo+2
	sta .xl_wlo+2
	sta .xl_rhi+2
	sta .xl_whi+2
	sta .xl1_rlo+2
	sta .xl1_wlo+2
	sta .xl1_rhi+2
	sta .xl1_whi+2
	sta .xl2_rlo+2
	sta .xl2_wlo+2
	sta .xl2_rhi+2
	sta .xl2_whi+2
	lda <zp_tmp
	bit #2
	beq .xl_even
	sec
	sbc #2
	tax
.xl_rhi: lda bat_buf+1,x
	and #$F0
	cmp #$20
	beq .xl_odd_nx
.xl_rlo: ldy bat_buf,x
.xl_thi: ora xlat_0to1_hi,y
.xl_whi: sta bat_buf+1,x
.xl_tlo: lda xlat_0to1_lo,y
.xl_wlo: sta bat_buf,x
.xl_odd_nx:
	txa
	sec
	sbc #4
	bmi .xl_done
	tax
	bra .xl_lp
.xl_even:
	sec
	sbc #4
	tax
.xl_lp:
.xl1_rhi: lda bat_buf+1,x
	and #$F0
	cmp #$20
	beq .xl_c2
.xl1_rlo: ldy bat_buf,x
.xl1_thi: ora xlat_0to1_hi,y
.xl1_whi: sta bat_buf+1,x
.xl1_tlo: lda xlat_0to1_lo,y
.xl1_wlo: sta bat_buf,x
.xl_c2:
.xl2_rhi: lda bat_buf+3,x
	and #$F0
	cmp #$20
	beq .xl_nx
.xl2_rlo: ldy bat_buf+2,x
.xl2_thi: ora xlat_0to1_hi,y
.xl2_whi: sta bat_buf+3,x
.xl2_tlo: lda xlat_0to1_lo,y
.xl2_wlo: sta bat_buf+2,x
.xl_nx:
	dex
	dex
	dex
	dex
	bpl .xl_lp
.xl_done:
	plx
.xl_ret:
	rts

mask_left_lut:
	.db $FF, $FC, $F0, $C0

st_ptr_lo:      .db 0
st_ptr_hi:      .db 0
top_fmask:      .db 0
bot_fmask:      .db 0
eq_cur_pal:     .db 0
frame_split:    .db 0
ec_idx:         .db 0
ec_write_ok:    .db 0

cold_init_pool1:
	clx
	cly
.p1_blk:
	lda .p1_end,y
	sta <zp_tmp
	lda .p1_off,y
	sta <zp_t0
	lda p1_h1
	cpy #0
	beq .p1_lp
	lda p1_h2
.p1_lp:
	sta p1_tile_hi,x
	pha
	txa
	clc
	adc <zp_t0
	sta p1_tile_lo,x
	pla
	inx
	cpx <zp_tmp
	bcc .p1_lp
	iny
	cpy #4
	bcc .p1_blk

	clx
.xl_init:
	txa
	clc
	adc #<POOL_BASE
	sta p0_tile_lo,x
	tay
	lda #>POOL_BASE
	sta p0_tile_hi,x
	lda p1_tile_lo,x
	sta xlat_0to1_lo,y
	lda p1_tile_hi,x
	sta xlat_0to1_hi,y
	ldy p1_tile_lo,x
	lda p0_tile_lo,x
	sta xlat_1to0_lo,y
	lda #>POOL_BASE
	sta xlat_1to0_hi,y
	inx
	cpx #POOL_MAX
	bcc .xl_init

	clx
.z_pg:	stz pure_gen,x
	inx
	bne .z_pg
	stz zero_w
	stz zero_w+1
	tai zero_w, buf_x0, 32
	jsr init_bb_x0
	tii ws8_sig_ref, d78_ws8_sig, 8
	stz $1A02
	lda #$80
	sta $1A03
	lda #$10
	sta $1A04
	tia ws8_sig_ref, $1A00, 8
	rts
.p1_end:  .db 40, 64, 112, 142
.p1_off:  .db $D8, (($14 - 40) & $FF), (($50 - 64) & $FF), (($90 - 112) & $FF)
init_bb_x0:
	lda #<d78_far_bat
	sta .ib_tii+1
	lda #>d78_far_bat
	sta .ib_tii+2
	lda #<bat_buf
	sta .ib_tii+3
	lda #>bat_buf
	sta .ib_tii+4
	ldx #32                 ; 32 * 32 B = 1024 B
.ib_lp:
.ib_tii:
	tii d78_far_bat, bat_buf, 32
	lda .ib_tii+1
	clc
	adc #32
	sta .ib_tii+1
	bcc .ib_nc1
	inc .ib_tii+2
.ib_nc1:
	lda .ib_tii+3
	clc
	adc #32
	sta .ib_tii+3
	bcc .ib_nc2
	inc .ib_tii+4
.ib_nc2:
	dex
	bne .ib_lp
	lda #64
	sta zero_w
	sta zero_w+1
	tai zero_w, bb_x0, 16
	rts

; Fill X * 32 bytes at (A:Y) (lo=Y, hi=A) from zero_w in <=32B TAI chunks.
tai_zero_n32:
	sty .tz_op+3
	sta .tz_op+4
.tz_lp:
.tz_op:
	tai zero_w, $0000, 32
	lda .tz_op+3
	clc
	adc #32
	sta .tz_op+3
	bcc .tz_nc
	inc .tz_op+4
.tz_nc:
	dex
	bne .tz_lp
	rts

tia_bat_256:
	tia bat_buf+0,   $1A00, 32
	tia bat_buf+32,  $1A00, 32
	tia bat_buf+64,  $1A00, 32
	tia bat_buf+96,  $1A00, 32
	tia bat_buf+128, $1A00, 32
	tia bat_buf+160, $1A00, 32
	tia bat_buf+192, $1A00, 32
	tia bat_buf+224, $1A00, 32
	rts

; ----------------------------------------------------------------------------
; COLD_INIT1: Stage 1 Setup
; ----------------------------------------------------------------------------
cold_init_stage1:
	ldx #0
.lut_lp:
	txa
	asl a
	asl a
	sta lut_shl2,x
	asl a
	asl a
	sta lut_shl4,x
	asl a
	asl a
	sta lut_shl6,x
	txa
	lsr a
	lsr a
	sta lut_shr2,x
	lsr a
	lsr a
	sta lut_shr4,x
	lsr a
	lsr a
	sta lut_shr6,x
	inx
	bne .lut_lp

	lda #1
	sta cur_gen

	stz zero_w
	stz zero_w+1
	tai zero_w, scan_r, 7
	ldy #<pure_ready
	lda #>pure_ready
	ldx #8
	jsr tai_zero_n32
	tai zero_w, idx_grp_a, 32
	ldy #<bat_buf
	lda #>bat_buf
	ldx #4
	jsr tai_zero_n32
	lda #BK_DATA
	tam #4
	ldy #<d78_eq_ready
	lda #>d78_eq_ready
	ldx #4
	jsr tai_zero_n32
	ldy #<d78_ef_gen
	lda #>d78_ef_gen
	ldx #2
	jsr tai_zero_n32
	lda #$FF
	sta zero_w
	sta zero_w+1
	ldy #<code2idx
	lda #>code2idx
	ldx #4
	jsr tai_zero_n32
	ldy #<pq_head
	lda #>pq_head
	ldx #3
	jsr tai_zero_n32
	ldy #<d78_eq_head
	lda #>d78_eq_head
	ldx #2
	jsr tai_zero_n32

	lda smap
	tam #4
	stz <zp_p0
	lda #$80
	sta <zp_p0+1
	ldx #32
	cly
.use_pg:
.use_lp:
	lda [zp_p0],y
	and #$7F
	phy
	tay
	lda #1
	sta bat_buf,y
	ply
	iny
	bne .use_lp
	inc <zp_p0+1
	dex
	bne .use_pg

	lda srb4
	tam #4
	lda sprop_lo
	sta <zp_p1
	lda sprop_hi
	sta <zp_p1+1

	stz <zp_c
.nt_lp:
	ldy <zp_c
	lda bat_buf,y
	beq .nt_nx_j
	lda [zp_p1],y
	bpl .nt_solid
.nt_nx_j:
	jmp .nt_next
.nt_solid:
	lda snb_lo
	clc
	adc <zp_c
	sta <zp_p0
	lda snb_hi
	adc #0
	sta <zp_p0+1
	jsr read_vram_tile

	ldx #0
.ded_lp:
	cpx near_cnt
	bcs .new_near
	lda #$40
	jsr .set_near_card_x
	tai $1A00, c_tbuf1, 32
	ldy #31
.cmp32:
	lda c_tbuf0,y
	cmp c_tbuf1,y
	bne .ded_nx
	dey
	bpl .cmp32
	ldy <zp_c
	txa
	sta code2idx,y
	bra .nt_next
.ded_nx:
	inx
	bra .ded_lp

.new_near:
	ldx near_cnt
	cpx #31
	bcc .idx_ok
	ldx #30
.idx_ok:
	ldy <zp_c
	txa
	sta code2idx,y

	lda #$40
	jsr .set_near_card_x
	tia c_tbuf0, $1A00, 32

	jsr remap_near_tile
	ldx <zp_c
	lda code2idx,x
	tax
	lda <zp_pal
	sta idx_grp_a,x

	lda #$44
	jsr .set_near_card_x
	tia c_tbuf1, $1A00, 32
	inc near_cnt
	bra .nt_next

.set_near_card_x:
	tay
	txa
	jmp set_tile_p0_ay

.nt_next:
	inc <zp_c
	lda <zp_c
	cmp #128
	bcs .nt_done
	jmp .nt_lp
.nt_done:

	lda #BK_DATA
	tam #4

	ldx #0
.eq_lut_lp:
	stz <zp_t1
	txa
	asl a
	rol <zp_t1
	asl a
	rol <zp_t1
	asl a
	rol <zp_t1
	asl a
	rol <zp_t1
	asl a
	rol <zp_t1
	sta d78_eq_lo,x
	lda <zp_t1
	ora #$60
	sta d78_eq_hi,x
	inx
	bpl .eq_lut_lp

	stz .ft_tii+3
	lda #$80
	sta .ft_tii+4
	stz <zp_c
.ft_lp:
	ldy <zp_c
	lda .ft_tii+3
	sta d78_ft_lo,y
	lda .ft_tii+4
	sta d78_ft_hi,y

	lda sfb_lo
	clc
	adc <zp_c
	sta <zp_p0
	lda sfb_hi
	adc #0
	sta <zp_p0+1
	jsr read_vram_tile
.ft_tii:
	tii c_tbuf0, d78_far_tiles, 32

	; Check if Planes 1, 2, 3 of c_tbuf0 are all $00 (pixels all 0 or 1)
	cla
	ldx #14
.fbk_p1:
	ora c_tbuf0+1,x
	dex
	dex
	bpl .fbk_p1
	ldx #15
.fbk_or:
	ora c_tbuf0+16,x
	dex
	bpl .fbk_or
	ldy <zp_c
	cmp #0
	beq .fbk_yes
	cla
	bra .fbk_st
.fbk_yes:
	lda #1
.fbk_st:
	sta d78_ft_blk,y

	lda .ft_tii+3
	clc
	adc #32
	sta .ft_tii+3
	bcc .ft_nc
	inc .ft_tii+4
.ft_nc:
	inc <zp_c
	lda <zp_c
	cmp #144
	bcc .ft_lp

	lda #<far_map_buf
	sta <zp_p0
	lda #>far_map_buf
	sta <zp_p0+1
	lda #<d78_far_bat
	sta <zp_p1
	lda #>d78_far_bat
	sta <zp_p1+1
	ldx #4                  ; 4 * 128 cells = 512 cells (1024 B)
.fb_chunk:
	cly
.fb_lp:
	lda [zp_p0],y
	clc
	adc sfb_lo
	sta <zp_t0
	lda sfb_hi
	adc #$20
	sta <zp_t1
	tya
	asl a
	tay
	lda <zp_t0
	sta [zp_p1],y
	iny
	lda <zp_t1
	sta [zp_p1],y
	tya
	lsr a
	tay
	iny
	bpl .fb_lp

	lda <zp_p0
	clc
	adc #128
	sta <zp_p0
	bcc .fb_p0
	inc <zp_p0+1
.fb_p0:
	inc <zp_p1+1
	dex
	bne .fb_chunk

	lda #2
	sta set_stage
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_init_stage2:
	lda smap
	tam #3
	lda #BK_DATA
	tam #4

	lda #32
	sta <zp_r
.r_lp:
	lda scan_r
	cmp #128
	bcc .do_r
	jmp .finish_st2
.do_r:
	lda #63
	sec
	sbc scan_r
	and #63
	sta <zp_t2              ; r_act = 63..0 on both passes!
	stz <zp_p0
	lsr a
	pha
	ror <zp_p0
	pla
	ora #$60
	sta <zp_p0+1

	lda <zp_t2
	cmp #63
	bcc .mr1_inc
	lda #63
	bra .mr1_set
.mr1_inc:
	inc a
.mr1_set:
	stz <zp_p1
	lsr a
	pha
	ror <zp_p1
	pla
	ora #$60
	sta <zp_p1+1

	stz <zp_c
.c_lp:
	ldy <zp_c
	lda [zp_p0],y
	and #$7F
	tax
	lda code2idx,x
	sta <zp_tl

	lda [zp_p1],y
	and #$7F
	tax
	lda code2idx,x
	sta <zp_bl

	iny
	cpy #128
	bcc .yr_ok
	ldy #127
.yr_ok:
	lda [zp_p0],y
	and #$7F
	tax
	lda code2idx,x
	sta <zp_tr

	lda [zp_p1],y
	and #$7F
	tax
	lda code2idx,x
	sta <zp_br

	; All 4 empty ($FF)?
	lda <zp_tl
	and <zp_tr
	and <zp_bl
	and <zp_br
	cmp #$FF
	bne .not_empty
	cla                     ; kind = $00 (empty), eq = 0
	stz <zp_k
	bra .emit_cell

.not_empty:
	lda <zp_tl
	ora <zp_tr
	ora <zp_bl
	ora <zp_br
	bmi .is_edge

	jsr get_or_add_pure
	inc a
	stz <zp_k
	bra .emit_cell

.is_edge:
	jsr get_or_add_edge
	sta <zp_k
	lda #$FF

.emit_cell:
	pha
	lda <zp_c
	asl a
	tax
	pla
	sta bat_buf,x
	lda <zp_k
	sta bat_buf+1,x

	inc <zp_c
	lda scan_r
	cmp #64
	bcs .c_full112
	lda <zp_c
	cmp #96
	bcc .c_more
	jmp .nx_scan_r
.c_more:
	jmp .c_lp
.c_full112:
	; Pass 2 scans all 128 map columns: the camera shows columns up to 127
	; (camX 752), so the old 112-column scan left a 16-column far strip.
	lda <zp_c
	cmp #128
	bcs .do_rle
	jmp .c_lp
.do_rle:

	stz <zp_t0
	ldx #254
.rle_lp:
	lda bat_buf,x
	beq .rle_emp
	stz <zp_t0
	bra .rle_nx
.rle_emp:
	lda <zp_t0
	clc
	adc #2
	cmp #128
	bcc .rle_ok
	lda #128
.rle_ok:
	sta <zp_t0
	sta bat_buf+1,x
.rle_nx:
	dex
	dex
	cpx #254
	bne .rle_lp

	stz $1A02
	lda #63
	sec
	sbc scan_r
	and #63
	sta <zp_t2
	sta $1A03
	lda #$10
	sta $1A04
	jsr tia_bat_256

	stz <zp_t0
	ldy #127
	ldx #254
.s0_lp:
	lda [zp_p0],y
	and #$7F
	sty <zp_tmp
	tay
	lda code2idx,y
	bmi .s0_emp
	tya
	clc
	adc snb_lo
	sta bat_buf,x
	lda snb_hi
	adc #0
	sta bat_buf+1,x
	stz <zp_t0
	bra .s0_nx
.s0_emp:
	lda <zp_t0
	clc
	adc #2
	cmp #128
	bcc .s0_ok
	lda #128
.s0_ok:
	sta <zp_t0
	sta bat_buf,x
	lda #$FF
	sta bat_buf+1,x
.s0_nx:
	ldy <zp_tmp
	dex
	dex
	dey
	bpl .s0_lp

	stz $1A02
	lda <zp_t2
	sta $1A03
	lda #$11
	sta $1A04
	jsr tia_bat_256

.nx_scan_r:
	inc scan_r
	lda scan_r
	cmp #48
	bne .nsr_n48
	lda #64
	sta scan_r
.nsr_n48:
	cmp #128
	bcs .finish_st2
	dec <zp_r
	beq .ret_st2
	jmp .r_lp

.finish_st2:
	lda #3
	sta set_stage
.ret_st2:
	rts

get_or_add_pure:
	lda <zp_tl
	asl a
	eor <zp_tr
	asl a
	eor <zp_bl
	clc
	adc <zp_br
	and #$3F
	sta <zp_h
	tax
	ldy pq_head,x
.srch:
	cpy #$FF
	beq .add
	lda pq_tl,y
	cmp <zp_tl
	bne .nx
	lda tmp_pq_tr,y
	cmp <zp_tr
	bne .nx
	lda pq_bl,y
	cmp <zp_bl
	bne .nx
	lda tmp_pq_br,y
	cmp <zp_br
	bne .nx
	tya
	rts
.nx:
	lda pq_next,y
	tay
	bra .srch

.add:
	ldy pure_cnt
	cpy #239
	bcc .ok_add
	lda #$FF
	rts
.ok_add:
	lda <zp_tl
	sta pq_tl,y
	lda <zp_tr
	sta tmp_pq_tr,y
	lda <zp_bl
	sta pq_bl,y
	lda <zp_br
	sta tmp_pq_br,y

	ldx <zp_h
	lda pq_head,x
	sta pq_next,y
	tya
	sta pq_head,x

	tya
	cmp #200
	bcs .pq_ovf
	asl a
	sta d78_pq_md,y
	lda #2
	adc #0
	sta d78_pq_bk,y
	bra .pq_hp
.pq_ovf:
	sec
	sbc #200
	asl a
	clc
	adc #$B0
	sta d78_pq_md,y
	lda #$10
	sta d78_pq_bk,y

.pq_hp:
	phy
	lda <zp_tl
	sta <zp_t0
	lda <zp_tr
	sta <zp_t1
	jsr get_or_add_hpair
	ply
	sta pq_top_hp,y

	phy
	lda <zp_bl
	sta <zp_t0
	lda <zp_br
	sta <zp_t1
	jsr get_or_add_hpair
	ply
	sta pq_bot_hp,y

	inc pure_cnt
	tya
	rts

get_or_add_edge:
	lda <zp_tl
	asl a
	eor <zp_tr
	asl a
	eor <zp_bl
	clc
	adc <zp_br
	and #$3F
	sta <zp_h
	tax
	ldy d78_eq_head,x
.esrch:
	cpy #$FF
	beq .eadd
	lda d78_eq_tl,y
	cmp <zp_tl
	bne .enx
	lda d78_eq_tr,y
	cmp <zp_tr
	bne .enx
	lda d78_eq_bl,y
	cmp <zp_bl
	bne .enx
	lda d78_eq_br,y
	cmp <zp_br
	bne .enx
	tya
	rts
.enx:
	lda d78_eq_next,y
	tay
	bra .esrch

.eadd:
	ldy eq_cnt
	cpy #128
	bcc .eok
	ldy #127
	tya
	rts
.eok:
	lda <zp_tl
	sta d78_eq_tl,y
	lda <zp_tr
	sta d78_eq_tr,y
	lda <zp_bl
	sta d78_eq_bl,y
	lda <zp_br
	sta d78_eq_br,y

	ldx <zp_h
	lda d78_eq_head,x
	sta d78_eq_next,y
	tya
	sta d78_eq_head,x

	inc eq_cnt
	tya
	rts

get_or_add_hpair:
	ldx <zp_t0
	ldy hp_head,x
.lp:
	cpy #$FF
	beq .new_hp
	lda tmp_hp_r,y
	cmp <zp_t1
	beq .found
	lda tmp_hp_next,y
	tay
	bra .lp
.found:
	tya
	rts

.new_hp:
	ldy hpair_cnt
	lda <zp_t1
	sta tmp_hp_r,y
	ldx <zp_t0
	lda hp_head,x
	sta tmp_hp_next,y
	tya
	sta hp_head,x
	inc hpair_cnt

	phy
	lda <zp_t0
	jsr read_raw_tbuf0
	lda <zp_t1
	jsr read_raw_tbuf1

	ldx #31
.hp2:
	ldy c_tbuf0,x
	lda lut_shl2,y
	ldy c_tbuf1,x
	ora lut_shr6,y
	sta c_top_dx,x
	dex
	bpl .hp2

	ldx #31
.hp4:
	ldy c_tbuf0,x
	lda lut_shl4,y
	ldy c_tbuf1,x
	ora lut_shr4,y
	sta c_top_dx+32,x
	dex
	bpl .hp4

	ldx #31
.hp6:
	ldy c_tbuf0,x
	lda lut_shl6,y
	ldy c_tbuf1,x
	ora lut_shr2,y
	sta c_top_dx+64,x
	dex
	bpl .hp6

	pla
	pha
	jsr set_hpair_card_addr
	tia c_top_dx+0,  $1A00, 32
	tia c_top_dx+32, $1A00, 32
	tia c_top_dx+64, $1A00, 32

	pla
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
read_hpair96_top:
	ldx #>c_top_dx
	.db $2C                ; BIT abs skips next 2 bytes
read_hpair96_bot:
	ldx #>c_bot_dx
	stx hp_tai_op0+4
	stx hp_tai_op1+4
	stx hp_tai_op2+4
	jsr set_hpair_card_addr
hp_tai_op0:
	tai $1A00, c_top_dx+0,  32
hp_tai_op1:
	tai $1A00, c_top_dx+32, 32
hp_tai_op2:
	tai $1A00, c_top_dx+64, 32
	rts

set_hpair_card_addr:
	sta <zp_t2
	stz <zp_t3
	asl a
	rol <zp_t3              ; *2
	adc <zp_t2              ; *3
	bcc .nc
	inc <zp_t3
.nc:
	asl a
	rol <zp_t3
	asl a
	rol <zp_t3
	asl a
	rol <zp_t3
	asl a
	rol <zp_t3
	asl a
	rol <zp_t3              ; *96
	sta $1A02
	lda <zp_t3
	clc
	adc #$50
	sta $1A03
	lda #$10
	sta $1A04
	rts

cold_build_pure1:
	lda #BK_DATA
	tam #4
	ldy <zp_k
	lda pure_ready,y
	beq .go
	rts
.go:
	tma #3
	pha

	cpy #112
	bcs .no_spq_dst
	lda d78_eq_lo,y
	sta pq_scd_tii+3
	lda d78_eq_hi,y
	clc
	adc #$12
	sta pq_scd_tii+4
.no_spq_dst:

	lda pq_top_hp,y
	jsr read_hpair96_top
	ldy <zp_k
	lda pq_bot_hp,y
	jsr read_hpair96_bot

	ldy <zp_k
	lda pq_tl,y
	jsr read_raw_tbuf0
	ldy <zp_k
	lda pq_bl,y
	jsr read_raw_tbuf1

	; Seek Port 0 to pure quad base (lo=0, md=d78_pq_md[y], bk=d78_pq_bk[y])
	ldy <zp_k
	stz $1A02
	lda d78_pq_md,y
	sta $1A03
	lda d78_pq_bk,y
	sta $1A04

	tia c_tbuf0,     $1A00, 32
	tia c_top_dx+0,  $1A00, 32
	tia c_top_dx+32, $1A00, 32
	tia c_top_dx+64, $1A00, 32

	; Mirror shifts 1, 2, 3 (dx=2,4,6, dy=0) to SCD $69..$6B if zp_k < 112
	ldx #1
.scd_dx0:
	lda pq_p0_lo,x
	sta .scd_t+1
	lda pq_p0_hi,x
	sta .scd_t+2
.scd_t:	tii c_top_dx, tile_buf, 32
	txa
	jsr store_scd_pq_sh
	inx
	cpx #4
	bcc .scd_dx0

	lda #2
	sta <zp_t2
.dy_lp:
	stz <zp_c
.dx_sh_lp:
	ldx <zp_c
	lda pq_p0_lo,x
	sta <zp_p0
	lda pq_p0_hi,x
	sta <zp_p0+1
	lda pq_p1_lo,x
	sta <zp_p1
	lda pq_p1_hi,x
	sta <zp_p1+1
	lda <zp_t2
	jsr splice_vert_tile
	tia tile_buf, $1A00, 32
	lda <zp_t2
	asl a
	ora <zp_c
	jsr store_scd_pq_sh
	inc <zp_c
	lda <zp_c
	cmp #4
	bcc .dx_sh_lp

	lda <zp_t2
	clc
	adc #2
	sta <zp_t2
	cmp #8
	bcc .dy_lp
.dy_done:

	lda #BK_DATA
	tam #4
	ldy <zp_k
	lda #1
	sta pure_ready,y

	pla
	tam #3
	rts

pq_p0_lo: .db <c_tbuf0, <c_top_dx, <(c_top_dx+32), <(c_top_dx+64)
pq_p0_hi: .db >c_tbuf0, >c_top_dx, >(c_top_dx+32), >(c_top_dx+64)
pq_p1_lo: .db <c_tbuf1, <c_bot_dx, <(c_bot_dx+32), <(c_bot_dx+64)
pq_p1_hi: .db >c_tbuf1, >c_bot_dx, >(c_bot_dx+32), >(c_bot_dx+64)

splice_vert_tile:
	asl a
	tay
	sta <zp_tmp
	lda #16
	sec
	sbc <zp_tmp
	sta <zp_tmp
	ldx #0
	jsr .sv_copy
	lda <zp_p1
	sta <zp_p0
	lda <zp_p1+1
	sta <zp_p0+1
	cly
	lda #16
	sta <zp_tmp
.sv_copy:
	lda [zp_p0],y
	sta tile_buf,x
	tya
	ora #16
	tay
	lda [zp_p0],y
	sta tile_buf+16,x
	tya
	and #$0F
	tay
	iny
	inx
	cpx <zp_tmp
	bcc .sv_copy
	rts

store_scd_pq_sh:
	ldy <zp_k
	cpy #112
	bcs spq_ret
	clc
	adc #BK_EQ_BASE
	tam #3
pq_scd_tii:
	tii tile_buf, $7200, 32
spq_ret:
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_build_edge1:
	lda #BK_DATA
	tam #4
	ldy <zp_k
	lda d78_eq_ready,y
	beq .eg_go
	rts
.eg_go:
	tma #3
	pha

	stz <zp_t0
	lda <zp_k
	sta <zp_p0
	lda #$98
	sta <zp_p0+1
	lda #4
	sta <zp_tmp
.ep_lp:
	lda [zp_p0]
	bmi .ep_nx
	tax
	lda idx_grp_a,x
	ora <zp_t0
	sta <zp_t0
.ep_nx:
	lda <zp_p0
	clc
	adc #128
	sta <zp_p0
	bcc .ep_nc
	inc <zp_p0+1
.ep_nc:
	dec <zp_tmp
	bne .ep_lp
	lda #$37
	ldx <zp_t0
	beq .ep_set
	lda #$17
.ep_set:
	sta eq_cur_pal

	ldy <zp_k
	lda d78_eq_lo,y
	sta <zp_p0
	lda d78_eq_hi,y
	sta <zp_p0+1

	; Loop dx = 0, 2, 4, 6
	stz <zp_dx
.eg_dx_lp:
	ldy <zp_k
	lda d78_eq_tl,y
	ldx d78_eq_tr,y
	jsr .build_edge_row
	sta top_fmask
	tii c_bot_dx, c_top_dx, 32

	ldy <zp_k
	lda d78_eq_bl,y
	ldx d78_eq_br,y
	jsr .build_edge_row
	sta bot_fmask
	bra .eg_rows_ok

.build_edge_row:
	sta <zp_t0
	ldy <zp_dx
	beq .ber_z
	txa
.ber_z:
	sta <zp_t1
	jsr build_edge_hpair_fmask
	lda <zp_t3
	rts
.eg_rows_ok:

	; Loop dy = 0, 2, 4, 6
	stz <zp_dy
.eg_dy_lp:
	lda <zp_dx
	ora <zp_dy
	bne .eg_dy_go
	jmp .eg_dy_nx           ; skip (0, 0)
.eg_dy_go:

	lda <zp_dy
	bne .eg_dy_nz

	; dy == 0: all 8 rows come from c_top_dx & top_fmask!
	tii c_top_dx, c_eq_tmp, 32
	lda top_fmask
	cmp #$FF
	beq .ek_emp
	cmp #$00
	beq .ek_sol
	lda #1
	bra .ek_store

.eg_dy_nz:
	; dy != 0: top (16 - dy*2) bytes from c_top_dx + dy*2; bottom (dy*2) bytes from c_bot_dx + 0
	asl a
	tay                     ; Y = dy * 2
	sta <zp_tmp
	lda #16
	sec
	sbc <zp_tmp
	sta <zp_tmp
	ldx #0
.eg_top_r:
	lda c_top_dx,y
	sta c_eq_tmp,x
	lda c_top_dx+16,y
	sta c_eq_tmp+16,x
	iny
	inx
	cpx <zp_tmp
	bcc .eg_top_r

	cly
.eg_bot_r:
	lda c_bot_dx,y
	sta c_eq_tmp,x
	lda c_bot_dx+16,y
	sta c_eq_tmp+16,x
	iny
	inx
	cpx #16
	bcc .eg_bot_r

	lda top_fmask
	and bot_fmask
	cmp #$FF
	beq .ek_emp
	lda top_fmask
	ora bot_fmask
	beq .ek_sol
	lda #1
	bra .ek_store
.ek_emp:
	lda #$FF
	bra .ek_store
.ek_sol:
	cla
.ek_store:
	pha                     ; save eq_kind

	; Map SCD bank ($68 + sh) at MPR3 and store 32B pix + 4x1B metadata!
	lda <zp_dx
	lsr a
	sta <zp_t0
	lda <zp_dy
	asl a
	ora <zp_t0
	clc
	adc #BK_EQ_BASE
	tam #3

	ldy <zp_k
	pla
	sta $7000,y             ; eq_kind
	lda top_fmask
	sta $7080,y             ; eq_top_fm
	lda bot_fmask
	sta $7100,y             ; eq_bot_fm
	lda eq_cur_pal
	sta $7180,y             ; eq_pal

	lda <zp_p0
	sta .eq_tii+3
	lda <zp_p0+1
	sta .eq_tii+4
.eq_tii:
	tii c_eq_tmp, $6000, 32

.eg_dy_nx:
	lda <zp_dy
	clc
	adc #2
	sta <zp_dy
	cmp #8
	bcs .eg_dx_nx
	jmp .eg_dy_lp

.eg_dx_nx:
	lda <zp_dx
	clc
	adc #2
	sta <zp_dx
	cmp #8
	bcs .eg_done
	jmp .eg_dx_lp

.eg_done:
	lda #BK_DATA
	tam #4
	ldy <zp_k
	lda #1
	sta d78_eq_ready,y

	pla
	tam #3
	rts

build_edge_hpair_fmask:
	lda <zp_t0
	and <zp_t1
	cmp #$FF
	bne .ne
	stz zero_w
	stz zero_w+1
	tai zero_w, c_bot_dx, 32
	lda #$FF
	sta <zp_t3
	rts
.ne:
	lda <zp_dx
	bne .sh
	lda <zp_t0
	jsr read_remap_tbuf0
	tii c_tbuf0, c_bot_dx, 32
	stz <zp_t3
	rts
.sh:
	lsr a
	tax
	lda mask_left_lut,x
	sta <zp_t3

	lda <zp_dx
	clc
	adc #$B8                ; >lut_shl2 - 2 ($BA - 2 = $B8)
	sta .bl_s+2
	inc a
	sta .br_s+2

	stz zero_w
	stz zero_w+1
	stz <zp_tmp
	lda <zp_t0
	bmi .z0
	jsr read_remap_tbuf0
	bra .chk1
.z0:
	tai zero_w, c_tbuf0, 32
	lda <zp_t3
	sta <zp_tmp
.chk1:
	lda <zp_t1
	bmi .z1
	jsr read_remap_tbuf1
	bra .do_b
.z1:
	tai zero_w, c_tbuf1, 32
	lda <zp_t3
	eor #$FF
	sta <zp_tmp
.do_b:
	ldx #31
.b_lp:
	ldy c_tbuf0,x
.bl_s:	lda lut_shl2,y
	ldy c_tbuf1,x
.br_s:	ora lut_shr6,y
	sta c_bot_dx,x
	dex
	bpl .b_lp
	lda <zp_tmp
	sta <zp_t3
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_prep_zero:
	lda #BK_DATA
	tam #4

	stz <zp_t2
	lda #>d78_far_bat
	sta .cz_fb+2
	lda #>bat_buf
	sta .cz_fb+4
	sta .cz_hi+2
	sta .cz_rd0+2
	sta .cz_tai+4
	stz .cz_rd0+1
	lda #1
	sta .cz_hi+1

	lda <zp_nc0
	asl a
	sta <zp_t3

	lda prep_r1
	cmp #16
	bcs .cz_nsl
	lda #1
	sta sl_mode
.cz_nsl:
	stz <zp_r
cold_rz_lp = *
.rz_lp:
	lda <zp_t3
	sta $1A02
	lda <zp_nr0
	clc
	adc <zp_r
	sta $1A03
	lda #$11
	sta $1A04
	lda $1A00               ; col0 lo / skip0
	sta <zp_tmp
	lda $1A00               ; col0 hi / $FF
	bmi .rz_emp0

	lda <zp_t3
	sta $1A02
	stz <zp_tmp
	ldx <zp_r
	stz row_is_far,x
	stz row_x0,x
	stz bb_x0,x
	cla
	bra .rz_tai_off

.rz_emp0:
	lda <zp_tmp
	cmp #64
	bcc .rz_part
	ldx <zp_r
	lda #1
	sta row_is_far,x
	bra .rz_nx
.rz_part:
	clc
	adc <zp_t3
	sta $1A02
	ldx <zp_r
	stz row_is_far,x
	lda <zp_tmp
	sta row_x0,x
	ldy bb_x0,x
	sta bb_x0,x
	sty <zp_h
	cmp <zp_h
	beq .rz_no_fb
	bcc .rz_no_fb
	sec
	sbc <zp_h
	tax
	lda <zp_h
	jsr .cz_do_fb
.rz_no_fb:
	lda <zp_tmp
.rz_tai_off:
	sta <zp_h
	clc
	adc <zp_t2
	sta .cz_tai+3
	lda #64
	sec
	sbc <zp_h
	sta .cz_tai+5
.cz_tai:
	tai $1A00, bat_buf, 64
	ldx <zp_h
.cz_hi:	lda bat_buf+1,x
	bmi .cz_emp_run
	inx
	inx
	cpx #64
	bcc .cz_hi
	bra .rz_nx
.cz_emp_run:
.cz_rd0: lda bat_buf,x
	sta <zp_t0
	txa
	clc
	adc <zp_t0
	cmp #64
	bcs .cz_tail
	tay
	txa
	ldx <zp_t0
	jsr .cz_do_fb
	tya
	tax
	bra .cz_hi
.cz_tail:
	stx <zp_h
	lda #64
	sec
	sbc <zp_h
	tax
	lda <zp_h
	jsr .cz_do_fb

.rz_nx:
	lda <zp_t2
	clc
	adc #64
	bcc .rz_same_pg
	inc .cz_fb+2
	inc .cz_fb+4
	inc .cz_tai+4
	inc .cz_hi+2
	inc .cz_rd0+2
.rz_same_pg:
	sta <zp_t2
	sta .cz_rd0+1
	ora #1
	sta .cz_hi+1
	inc <zp_r
	lda <zp_r
	cmp prep_r1
	bcs .rz_done
	jmp .rz_lp
.rz_done:
	rts
.cz_do_fb:
	ora <zp_t2
	sta .cz_fb+1
	sta .cz_fb+3
	stx .cz_fb+5
.cz_fb:	tii d78_far_bat, bat_buf, 32
	rts

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_prep_frame:
	lda #BK_DATA
	tam #4
	lda <zp_sh
	clc
	adc #BK_EQ_BASE
	tam #3

	lda <zp_dy
	asl a
	eor #$FF
	sec
	adc #16
	sta frame_split         ; 16 - zp_dy * 2

	; Fast-path check: if (nc0, nr0, dx!=0, dy!=0) matches previous shifted frame,
	; bat_buf, pure_slots/md/bk, and edge_slots/es_eq/es_ft are 100% unchanged!
	stz <zp_t0
	lda <zp_dx
	beq .dx_z
	inc <zp_t0
.dx_z:
	stz <zp_t1
	lda <zp_dy
	beq .dy_z
	inc <zp_t1
.dy_z:
	lda grid_valid
	beq .full_grid
	lda <zp_nc0
	cmp grid_nc0
	bne .full_grid
	lda <zp_nr0
	cmp grid_nr0
	bne .full_grid
	lda <zp_t0
	cmp grid_dxnz
	bne .full_grid
	lda <zp_t1
	cmp grid_dynz
	bne .full_grid
	jmp cold_reprep_same_grid

.full_grid:
	lda <zp_nc0
	sta grid_nc0
	lda <zp_nr0
	sta grid_nr0
	lda <zp_t0
	sta grid_dxnz
	lda <zp_t1
	sta grid_dynz
	stz grid_valid
	lda prep_r1
	cmp #16
	bcs .fg_nsl
	lda #2
	sta sl_mode
.fg_nsl:
	stz b_grid_valid
	stz b_grid_valid+1
	stz buf_valid
	stz buf_valid+1

	inc cur_gen
	bne .gen_ok
	inc cur_gen
	clx
.z_pg_ef:
	stz pure_gen,x
	stz d78_ef_gen,x
	inx
	bne .z_pg_ef
.gen_ok:

	stz edge_slots
	stz pure_slots
	lda #<stage_buf
	sta st_ptr_lo
	lda #>stage_buf
	sta st_ptr_hi

	stz .bw0_lo+1
	stz .pw0_lo+1
	lda #1
	sta .bw0_hi+1
	sta .pw0_hi+1
	lda #>bat_buf
	sta .bw0_lo+2
	sta .bw0_hi+2
	sta .pw0_lo+2
	sta .pw0_hi+2
	sta .fb_row_tii+4
	lda #>d78_far_bat
	sta .fb_row_tii+2

	lda #>p0_tile_lo
	ldx #>p0_tile_hi
	ldy up_buf_idx
	beq .wb_sel
	lda #>p1_tile_lo
	ldx #>p1_tile_hi
.wb_sel:
	sta .wb_tlo+2
	stx .wb_thi+2
	sta .pw_tlo+2
	stx .pw_thi+2

	stz .fmr+1
	lda #>far_map_buf
	sta .fmr+2

	lda <zp_nc0
	asl a
	sta <zp_t3

	stz <zp_r
cold_row_lp = *
.row_loop:
	lda <zp_t3
	sta $1A02
	lda <zp_nr0
	clc
	adc <zp_r
	sta $1A03
	lda #$10
	sta $1A04

	; Peek first cell [kind0, skip0] to skip 100%-empty rows or leading empty runs!
	lda $1A00
	bne .row_col0_nz
	lda $1A00
	cmp #64
	bcc .row_part_far
	ldy <zp_r
	lda #1
	sta row_is_far,y
	jmp .next_row

.row_col0_nz:
	sta row_q
	lda $1A00
	sta row_q+1
	tai $1A00, row_q+2, 62
	stz <zp_tmp
	bra .do_row_fb_tii

.row_part_far:
	sta <zp_tmp
	clc
	adc <zp_t3
	sta $1A02
	lda #64
	sec
	sbc <zp_tmp
	sta .part_tai+5
	lda #<row_q
	clc
	adc <zp_tmp
	sta .part_tai+3
.part_tai:
	tai $1A00, row_q, 32

.do_row_fb_tii:
	ldx <zp_r
	stz row_is_far,x
	lda up_buf_idx
	sta row_pool,x
	lda <zp_tmp
	sta row_x0,x
	sta <zp_c
	ldy bb_x0,x
	sta bb_x0,x
	sty <zp_h
	cmp <zp_h
	beq .fb_skip
	bcc .fb_skip
	sec
	sbc <zp_h
	tax
	lda <zp_h
	jsr .fg_do_fb
.fb_skip:
	ldx <zp_tmp

.col_loop:
	lda row_q,x
	bne .non_empty
	lda row_q+1,x
	sta <zp_t0
	txa
	clc
	adc <zp_t0
	cmp #64
	bcs .fg_emp_tail
	tay
	txa
	ldx <zp_t0
	jsr .fg_do_fb
	tya
	tax
	bra .col_loop
.fg_emp_tail:
	stx <zp_h
	lda #64
	sec
	sbc <zp_h
	tax
	lda <zp_h
	jsr .fg_do_fb
	jmp .next_row
.fg_do_fb:
	ora .bw0_lo+1
	sta .fb_row_tii+1
	sta .fb_row_tii+3
	stx .fb_row_tii+5
.fb_row_tii:
	tii d78_far_bat, bat_buf, 64
	rts

.non_empty:
	stx <zp_c               ; zp_c = 2 * col (exact byte offset in bat_buf row!)
	cmp #$FF
	beq .do_edge_cell

	; --- Pure 2x2 near quad (id = A - 1, Pal 0) ---
	dec a
	tay
	lda pure_gen,y
	cmp cur_gen
	beq .pure_hit
	jmp .alloc_pure
.pure_hit:
	lda pure_slot,y
	tay
.pw_tlo: lda p0_tile_lo,y
.pw0_lo: sta bat_buf,x
.pw_thi: lda p0_tile_hi,y
.pw0_hi: sta bat_buf+1,x
	inx
	inx
	cpx #64
	bcc .col_loop
	jmp .next_row

	; --- Mixed Edge Quad (eq_id = row_q[x+1]) ---
.do_edge_cell:
	ldy row_q+1,x
	lda $7000,y             ; eq_kind ($FF=empty, $00=solid, $01=mixed)
	cmp #$FF
	bne .edge_not_emp
	txa
	ldx #2
	jsr .fg_do_fb
	jmp .skip_restore_x
.edge_not_emp:
	sta <zp_t2
	sty <zp_k
	lda $7180,y
	and #$F0
	sta <zp_pal             ; $10 (Pal 1) or $30 (Pal 3)

	; Read far tile code ft = far_map_buf[r*32 + col]
	lda <zp_c
	lsr a
	tay
.fmr:	lda far_map_buf,y
	sta <zp_ft

	; If eq_kind == 0 (100% solid) OR (p2_blk_ok && d78_ft_blk[ft] == 1),
	; far pixels are 100% black ($000) -> fast 32B TII + unified dedup key (eq, $FF)!
	lda <zp_t2
	beq .force_solid_eq
	lda p2_blk_ok
	beq .dedup_ef
	ldy <zp_ft
	lda d78_ft_blk,y
	beq .dedup_ef
	stz <zp_t2
.force_solid_eq:
	lda #$FF
	sta <zp_ft

.dedup_ef:
	lda <zp_k
	asl a
	eor <zp_ft
	and #$3F
	tax
	lda d78_ef_gen,x
	cmp cur_gen
	bne .ef_slot0_free
	lda d78_ef_eq,x
	cmp <zp_k
	bne .ef_try1
	lda d78_ef_ft,x
	cmp <zp_ft
	beq .ef_hit
.ef_try1:
	txa
	eor #1
	tax
	lda d78_ef_gen,x
	cmp cur_gen
	bne .ef_alloc
	lda d78_ef_eq,x
	cmp <zp_k
	bne .ef_alloc
	lda d78_ef_ft,x
	cmp <zp_ft
	bne .ef_alloc
.ef_hit:
	inc cnt_ec_hit
	bne .eh_nc
	inc cnt_ec_hit+1
.eh_nc:
	lda d78_ef_slot,x
	jmp .emit_edge_bat

.ef_slot0_free:
.ef_alloc:
	stx <zp_h               ; save hash slot
	lda edge_slots
	cmp #STAGE_MAX
	bcc .ef_ok
	jmp .skip_restore_x
.ef_ok:
	inc cnt_ec_miss
	bne .em_nc
	inc cnt_ec_miss+1
.em_nc:
	ldx <zp_h
	lda cur_gen
	sta d78_ef_gen,x
	lda <zp_k
	sta d78_ef_eq,x
	lda <zp_ft
	sta d78_ef_ft,x
	ldy edge_slots
	lda <zp_k
	sta es_eq,y
	lda <zp_ft
	sta es_ft,y
	tya
	sta d78_ef_slot,x
	inc edge_slots
	pha

	ldx <zp_k
	lda d78_eq_lo,x
	sta <zp_p0
	lda d78_eq_hi,x
	sta <zp_p0+1

	lda <zp_t2
	bne .do_mixed_comp

	lda <zp_p0
	sta es_src_lo,y
	lda <zp_p0+1
	sta es_src_hi,y
	pla
	bra .emit_edge_bat

.do_mixed_comp:
	lda st_ptr_lo
	sta es_src_lo,y
	lda st_ptr_hi
	sta es_src_hi,y
	jsr comp_mixed_to_stptr
	pla

.emit_edge_bat:
.write_bat_a:
	tay
	ldx <zp_c               ; X = 2 * col
.wb_tlo: lda p0_tile_lo,y
.bw0_lo: sta bat_buf,x
.wb_thi: lda p0_tile_hi,y
	ora <zp_pal
.bw0_hi: sta bat_buf+1,x
	inx
	inx
	cpx #64
	bcs .next_row
	jmp .col_loop

.next_row:
	ldx <zp_r
	lda row_is_far,x
	bne .nr_adv
	lda <zp_c
	clc
	adc #2
	sta row_x1,x
.nr_adv:
	lda .bw0_lo+1
	clc
	adc #64
	sta .bw0_lo+1
	sta .pw0_lo+1
	sta .fb_row_tii+1
	sta .fb_row_tii+3
	ora #1
	sta .bw0_hi+1
	sta .pw0_hi+1
	bcc .bwl_nc
	inc .bw0_lo+2
	inc .bw0_hi+2
	inc .pw0_lo+2
	inc .pw0_hi+2
	inc .fb_row_tii+2
	inc .fb_row_tii+4
.bwl_nc:
	lda .fmr+1
	clc
	adc #32
	sta .fmr+1
	bcc .fmr_nc
	inc .fmr+2
.fmr_nc:
	inc <zp_r
	lda <zp_r
	cmp prep_r1
	bcs .prep_done
	jmp .row_loop

.prep_done:
	ldx sl_idx
	lda edge_slots
	sta sl_edge,x
	lda pure_slots
	clc
	adc #PURE_BASE
	sta sl_pure,x
	lda <zp_r
	cmp #16
	bcc .prep_part_ret
	lda #1
	sta grid_valid
.prep_part_ret:
	lda edge_slots
	clc
	adc pure_slots
	sta nslots
	rts

.alloc_pure:
	lda pure_slots
	cmp #PURE_MAX
	bcs .skip_restore_x
	clc
	adc #PURE_BASE
	sta pure_slot,y
	tax
	inc pure_slots
	lda cur_gen
	sta pure_gen,y

	cpy #112
	bcs .pq_use_card
	lda d78_eq_lo,y
	sta pure_up_md,x
	lda d78_eq_hi,y
	clc
	adc #$12
	sta pure_up_bk,x
	bra .pq_bat
.pq_use_card:
	lda d78_pq_md,y
	sta pure_up_md,x
	lda d78_pq_bk,y
	sta pure_up_bk,x
.pq_bat:

	txa
	tay
	ldx <zp_c
	jmp .pw_tlo

.skip_restore_x:
	ldx <zp_c
.skip_col:
	inx
	inx
	cpx #64
	bcs .go_next_row
	jmp .col_loop
.go_next_row:
	jmp .next_row

cold_prep_cont:
	ldx sl_mode
	dex
	beq .cpc_rz
	dex
	beq .cpc_rl
	ldy sl_idx
	lda sl_edge,y
	sta reprep_end
	bra cold_reprep_range
.cpc_rz: jmp cold_rz_lp
.cpc_rl: jmp cold_row_lp

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
cold_reprep_same_grid:
	lda #<stage_buf
	sta st_ptr_lo
	lda #>stage_buf
	sta st_ptr_hi
	stz reprep_idx
	lda prep_r1
	cmp #16
	bcs .rp_unsliced
	lda #3
	sta sl_mode
	lda sl_edge
	sta reprep_end
	bra cold_reprep_range
.rp_unsliced:
	lda edge_slots
	sta reprep_end
cold_reprep_range:
	lda reprep_idx
	cmp reprep_end
	bcs .rp_done
	sta <zp_c
.rp_lp:
	ldx <zp_c
	lda es_ft,x
	cmp #$FF
	beq .rp_nx
	sta <zp_ft
	ldy es_eq,x
	sty <zp_k
	lda d78_eq_lo,y
	sta <zp_p0
	lda d78_eq_hi,y
	sta <zp_p0+1
	jsr comp_mixed_to_stptr
.rp_nx:
	inc <zp_c
	lda <zp_c
	cmp reprep_end
	bcc .rp_lp
	sta reprep_idx
.rp_done:
	rts

; Shared 16-byte near+far compositor into [st_ptr] (advances st_ptr += 32)
; Uses exact-length 6-cyc/byte TII slices for BOTH $00 (solid near) and $FF (pure far) halves!
comp_mixed_to_stptr:
	ldy <zp_k
	lda $7080,y             ; eq_top_fm
	sta <zp_t0
	lda $7100,y             ; eq_bot_fm
	sta <zp_t1

	lda st_ptr_lo
	sta <zp_p1
	clc
	adc #32
	sta st_ptr_lo
	lda st_ptr_hi
	sta <zp_p1+1
	adc #0
	sta st_ptr_hi

	stz <zp_tmp
	ldx frame_split
	lda <zp_t0
	cmp #$FF
	bne .top_nff
	ldy <zp_ft
	lda d78_ft_lo,y
	pha
	lda d78_ft_hi,y
	tay
	pla
	jsr .copy_slice_tii
	bra .do_bot
.top_nff:
	cmp #$00
	bne .top_mix
	lda <zp_p0
	ldy <zp_p0+1
	jsr .copy_slice_tii
	bra .do_bot

.top_mix:
	jsr .mix_setup
	ldy frame_split
	tya
	tax
	dex
	jsr .mn_lp

	lda <zp_dy
	beq .cm_ret
	asl a
	tax                     ; X = len = zp_dy * 2 (4, 8, or 12)
	lda frame_split
	sta <zp_tmp
	lda <zp_t1
	cmp #$FF
	beq .bot_is_ff
	cmp #$00
	beq .bot_is_00
	sta <zp_tmp             ; fmask = eq_bot_fm (pointers already configured!)
	txa
	tay                     ; Y = len
	ldx #15
	jmp .mn_lp

.do_bot:
	lda <zp_dy
	beq .cm_ret
	asl a
	tax                     ; X = len = zp_dy * 2 (4, 8, or 12)
	lda frame_split
	sta <zp_tmp
	lda <zp_t1
	cmp #$FF
	bne .bot_nff
.bot_is_ff:
	ldy <zp_ft
	lda d78_ft_lo,y
	pha
	lda d78_ft_hi,y
	tay
	pla
	jmp .copy_slice_tii
.bot_nff:
	cmp #$00
	bne .bot_mix
.bot_is_00:
	lda <zp_p0
	ldy <zp_p0+1
	jmp .copy_slice_tii
.bot_mix:
	jsr .mix_setup
	lda <zp_dy
	asl a
	tay                     ; Y = len
	ldx #15
.mn_lp:
.mr0:	lda d78_far_tiles,x
	and <zp_tmp
.mn0:	ora $6000,x
.md0:	sta stage_buf,x
.mr1:	lda d78_far_tiles+16,x
	and <zp_tmp
.mn1:	ora $6010,x
.md1:	sta stage_buf+16,x
	dex
	dey
	bne .mn_lp
.cm_ret:
	rts

; Copy slice (off = zp_tmp, len = X) of Planes 0/1 & 2/3 from (A=lo, Y=hi) -> [zp_p1] via TII!
.copy_slice_tii:
	ora <zp_tmp
	sta .cs0+1
	ora #$10
	sta .cs1+1
	sty .cs0+2
	sty .cs1+2
	lda <zp_p1
	ora <zp_tmp
	sta .cs0+3
	ora #$10
	sta .cs1+3
	lda <zp_p1+1
	sta .cs0+4
	sta .cs1+4
	stx .cs0+5
	stx .cs1+5
.cs0:	tii $6000, stage_buf, 8
.cs1:	tii $6010, stage_buf+16, 8
	rts

.mix_setup:
	sta <zp_tmp             ; fmask
	ldy <zp_ft
	lda d78_ft_lo,y
	sta .mr0+1
	ora #$10
	sta .mr1+1
	lda d78_ft_hi,y
	sta .mr0+2
	sta .mr1+2
	lda <zp_p0
	sta .mn0+1
	ora #$10
	sta .mn1+1
	lda <zp_p0+1
	sta .mn0+2
	sta .mn1+2
	lda <zp_p1
	sta .md0+1
	ora #$10
	sta .md1+1
	lda <zp_p1+1
	sta .md0+2
	sta .md1+2
	rts

near_pal_lut:
	.db 0, 1, 9, 10, 11, 12, 13, $8D, $8E, $8F, 0, 14, 15, 0, 0, 0

remap_near_tile:
	stz <zp_pal
	ldx #0
.row:
	lda c_tbuf0,x
	sta <zp_t0
	lda c_tbuf0+1,x
	sta <zp_t1
	lda c_tbuf0+16,x
	sta <zp_t2
	lda c_tbuf0+17,x
	sta <zp_t3

	stz <zp_tl
	stz <zp_tr
	stz <zp_bl
	stz <zp_br

	ldy #8
.px:
	cla
	asl <zp_t3
	rol a
	asl <zp_t2
	rol a
	asl <zp_t1
	rol a
	asl <zp_t0
	rol a
	stx <zp_h
	tax
	lda near_pal_lut,x
	bpl .map_c
	ldx #1
	stx <zp_pal
.map_c:
	ldx <zp_h
	lsr a
	rol <zp_tl
	lsr a
	rol <zp_tr
	lsr a
	rol <zp_bl
	lsr a
	rol <zp_br
	dey
	bne .px

	lda <zp_tl
	sta c_tbuf1,x
	lda <zp_tr
	sta c_tbuf1+1,x
	lda <zp_bl
	sta c_tbuf1+16,x
	lda <zp_br
	sta c_tbuf1+17,x

	inx
	inx
	cpx #16
	bcc .row
	rts

	.if (* > $D500)
	.fail "Bank 1 code exceeded $D500 scratch boundary!"
	.endif

pq_top_hp       = $D600         ; 256 B (Stages 2..3 only)
pq_bot_hp       = $D700         ; 256 B (Stages 2..3 only)
pq_tl           = $D800         ; 256 B (Stages 2..3 only)
pq_bl           = $D900         ; 256 B (Stages 2..3 only)
pq_next         = $DA00         ; 256 B (Stages 2..3 only)
; Stage 5 runtime reuse of dead $D500-$DFFF tables:
p1_tile_lo      = $D500         ; 142 B ($D500-$D58D: Pool 1 tile ID lo byte per slot)
xlat_0to1_lo    = $D600         ; 256 B ($D600-$D6FF: Pool 0 lo byte -> Pool 1 lo byte)
xlat_0to1_hi    = $D700         ; 256 B ($D700-$D7FF: Pool 0 lo byte -> Pool 1 hi byte)
xlat_1to0_lo    = $D800         ; 256 B ($D800-$D8FF: Pool 1 lo byte -> Pool 0 lo byte)
xlat_1to0_hi    = $D900         ; 256 B ($D900-$D9FF: Pool 1 lo byte -> Pool 0 hi byte)
p1_tile_hi      = $DA00         ; 142 B ($DA00-$DA8D: Pool 1 tile ID hi byte per slot)
row_x1          = $DA90
bb_x0           = $DAA0
tmp_pq_tr       = $DB00         ; 256 B (Stage 2 only; reused at runtime for es_*!)
es_eq           = $DB00         ; 64 B  ($DB00-$DB3F)
es_ft           = $DB40         ; 64 B  ($DB40-$DB7F)
es_src_lo       = $DB80         ; 64 B  ($DB80-$DBBF)
es_src_hi       = $DBC0         ; 64 B  ($DBC0-$DBFF)
tmp_pq_br       = $DC00         ; 256 B (Stage 2 only; reused at runtime for c2b_lo/c2b_hi!)
c2b_lo          = $DC00         ; 128 B ($DC00-$DC7F: stock near BAT lo byte)
c2b_hi          = $DC80         ; 128 B ($DC80-$DCFF: stock near BAT hi byte, $FF if empty)
tmp_hp_r        = $DD00         ; 128 B ($DD00-$DD7F, hpair_cnt = 117 <= 128)
c_top_dx        = $DD80         ; 96 B  ($DD80-$DDDF)
p0_tile_lo      = $DD00         ; 142 B ($DD00-$DD8D: Stage 5 Pool 0 tile ID lo byte)
tmp_hp_next     = $DE00         ; 128 B ($DE00-$DE7F)
c_bot_dx        = $DE80         ; 96 B  ($DE80-$DEDF)
p0_tile_hi      = $DE00         ; 142 B ($DE00-$DE8D: Stage 5 Pool 0 tile ID hi byte)

c_eq_tmp        = $DF00         ; 64 B  ($DF00-$DF3F)
pq_head         = $DF40         ; 64 B  ($DF40-$DF7F, contiguous with hp_head!)
hp_head         = $DF80         ; 32 B  ($DF80-$DF9F)
c_tbuf0         = $DFA0         ; 32 B  ($DFA0-$DFBF)
c_tbuf1         = $DFC0         ; 32 B  ($DFC0-$DFDF)
row_x0          = $DFE0
row_pool        = $DFF0         ; 16 B  ($DFF0-$DFFF: Stage 5 pool index 0/1 in bat_buf row)
