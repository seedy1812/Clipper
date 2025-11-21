
; https://en.wikipedia.org/wiki/Bresenham%27s_line_algorithm

a_dx:	dw 0
a_dy:	dw 0		; only vaalues 0 to 255

// hmm x and y swaped in 320 ... 
// paging happeens every 64 pixels across and not down as in 256

a_p0_x:	dw 0
a_p0_y:	dw 0
a_p1_x:	dw 0
a_p1_y:	dw 0

INC_RP_X	equ $1c ;inc e
DEC_RP_X	equ $1d	;dec e


;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////

_plotLine:
;linedraw.c:93: if(p0_y > p1_y)
	ld	hl,(a_p1_y)
	ld	de,(a_p0_y)
	xor a
	sbc hl,de

	jr	z,horizontal
	jr	NC,.donotflip

;hl  = -hl
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a

	ld	bc,(a_p1_y)
	ld	(a_p1_y),de
	ld	(a_p0_y),bc

	ld	bc,(a_p1_x)
	ld	de,(a_p0_x)
	ld	(a_p1_x),de
	ld	(a_p0_x),bc

.donotflip:
	ld	(a_dy),hl

	ld	hl,(a_p1_x)
	ld	de,(a_p0_x)
	xor a
	sbc hl,de

	ld	bc, (a_dy)	; bc is 16 bit y
	ld a,INC_RP_X

	jr z, vertical
	jr nc, .going_right

	ex af,af'
	xor a			; dx = -dx (hl)
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
	ex af,af'
	
	inc a
	;ld a,DEC_RP_X



.going_right
	ld (a_dx),hl
	
	ld d,h
	ld e,l

	or a
	sbc hl,bc
	jp	c,draw_high

	ld b,d
	ld c,e
	jp draw_low

horizontal:

	ld	de, (a_p0_y) 
	set_screen_page_de_ex_no_push

	ld	a,(a_p0_y)			; a' = y
	and 63
	ld	d,a

	ld	a, (a_p1_x) 
	ld	e,a

	ld	a,(a_p0_x)
	ld b,a
	sub e

	ret z
	jr nc,.going_right

	neg
	ld e,b

.going_right

	ld b,0
	ld c,a

	ld a,(_COLOUR)

	ld h,d
	ld l,e
	inc de
	ld (hl),a
	ldir
	ret

vertical:

	ld	de, (a_p0_y) 
	set_screen_page_de_ex_no_push

	ld	a,(a_p0_y)			; a' = y
	and 63
	ld	d,a

	ld	a, (a_p0_x) 
	ld	e,a

	ld a,(a_dy)
	ld b,a

	ld a,(_COLOUR)

.loop:
	ld (de),a				; write pixel
	inc d					; inc y

	bit 6,d					; see if 64
	jr z,.same

	res 6,d					; bit likee and 63
	ex af,af'				
	inc_screen_page_ex		; change 64 screen bank
	ex af,af'
	
.same:
	djnz .loop			; do the reest
	ret




;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////

draw_high:

	ld (.step),a			; going left or right inc / dec e
	push bc ; save _l

	ld hl,(a_dx)			; 2*short
	add hl,hl
	push hl

	ld de, (a_dy)			;(2 * short) - long
	or a
	sbc hl,de
	push hl

	or a					;2dy -  2dx
	sbc hl,de
	push hl


	ld	de, (a_p0_y) 
	set_screen_page_de_ex_no_push

	ld	a, (a_p0_x) 
	ld	e,a

	ld	a,(a_p0_y)			; a' = y
	and 63
	ld	d,a

	exx
	pop de; 2*short
	pop hl; 2*short - long
	pop bc; 2*short - 2*long
	exx

	pop bc

	ld a,(_COLOUR)
	ex af,af'
.loop:
	ex af,af'
	ld (de),a
	ex af,af'

	exx
	bit 7,H
	jp	z, .lessthan

	add hl,bc
	exx

	jr	.continue
.lessthan:
	add hl,de				
	exx
.step:
	inc e
.continue:
	inc	d
	bit 6,d
	jr z,.same_page
	res 6,d

	inc_screen_page_ex
.same_page:

	dec bc
	bit 7,b
	jr z,.loop
	ret
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////
;//////////////////////////////////////////////////////////////

draw_low:

	ld (.step),a			; going left or right inc / dec e
	push bc ; save _l

	ld hl,(a_dy)			; 2*short
	add hl,hl
	push hl

	ld de, (a_dx)
	or a
	sbc hl,de
	push hl

	or a
	sbc hl,de
	push hl


	ld	de, (a_p0_y) 
	set_screen_page_de_ex_no_push

	ld	a, (a_p0_x) 
	ld	e,a

	ld	a,(a_p0_y)
	and 63
	ld	d,a

	exx
	pop de
	pop hl
	pop bc
	exx

	pop bc

	ld a,(_COLOUR)
	ex af,af'
.loop:
	ex af,af'
	ld (de),a
	ex af,af'

	exx
	bit 7,H
	jp	z, .lessthan

	add hl,bc
	exx

	jr	.continue
.lessthan:
	add hl,de
	exx

	inc	d
	bit 6,d
	jr z,.same_paage
	res 6,d

	inc_screen_page_ex
.same_paage
.continue:
.step:
	inc e
	dec bc
	bit 7,b
	jp z,.loop
	ret




; b  = count;
;hl = out points
; colour = a

draw_lines_16:

	ld (_colour),a
	ld a,b
	or a
	ret z
.loop:
	push bc

	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl

if	LAYER_2_320 == 0
	ld (a_p0_x),de
else
	ld (a_p0_y),de
endif
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
if	LAYER_2_320 == 0
	ld (a_p0_y),de
else
	ld (a_p0_x),de
endif

	push hl

	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
if	LAYER_2_320 == 0
	ld (a_p1_x),de
else
	ld (a_p1_y),de
endif

	ld e,(hl)
	inc hl
	ld d,(hl)
if	LAYER_2_320 == 0
	ld (a_p1_y),de
else
	ld (a_p1_x),de
endif

	call _plotLine
	
	pop hl

	pop bc
	djnz .loop
	ret 
