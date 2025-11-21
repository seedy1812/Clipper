
init_set_min_max:
	ld hl,32
	ld (_xmin),hl

	ld hl,180
	ld (_xmax),hl

	ld hl,32
	ld (_ymin),hl

	ld hl,128+32
	ld (_ymax),hl

	ret



_test:
	my_break
	call init_set_min_max

	ld a,(object_index)
	ld e,a
	add a,e
	add a,e

	ld hl,object_table
	add hl,a

	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	ex de,hl


_test_with_object:

	ld	(_out_count),a
	ld	de, _in
.loop:
	ex af,af'
	// x 
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	push hl
	ld hl,(object_dx);
	add hl,bc

	ld a,l
	ld (de),a
	inc de
	ld a,h
	ld (de),a
	inc de

	pop hl
	// y
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	push hl
	ld hl,(object_dy);
	add hl,bc

	ld a,l
	ld (de),a
	inc de
	ld a,h
	ld (de),a
	inc de

	pop hl
	ex af,af'
	dec a
	jr nz,.loop

	ret


_test_loop:

	call cls

	border 7

	call make_border

	border 6

	call wait_vbl

	ld a,1
	ld b, 5-1
	ld hl, _border
if DRAW_16
	call draw_lines_16
else
	call draw_lines
endif
	border 7

	call get_current_object

	ld c,(hl)
	inc hl
	ld b, (hl)
	inc hl
	ld (object_ptr),bc

	ld e,(hl)
	inc hl
	ld d,(hl)

	ld b,2
	bsra de,b
	dec e
	push de

	ld b,e

	border 5

	ld a,2
	ld hl, (object_ptr)
if DRAW_16
	call draw_lines_16
else
	call draw_lines
endif


	pop bc

	ld a,c
	ld	(_out_count),a

	border 7
	ld de,(object_ptr)

	call clip

	border 6


	ld a, (_out_count)
	ld b,a
	ld a,3
	ld hl, (_saved_out)
if DRAW_16
	call draw_lines_16
else
	call draw_lines
endif


	border 0

	ret

;in: DE - x0,y0; HL - x1,y1 
draw_lines:


	ld (_colour),a
	ld a,b
	or a
	ret z
.loop:
	push bc
 
	ld e,(hl)
	add hl,2
	ld d,(hl)
	add hl,2

	push hl

	ld a,(hl)
	add hl,2
	ld h,(hl)
	ld l,a

	call LineDraw

	pop hl

	pop bc
	djnz .loop
	ret 

__object_data:
	dw 200,20
	dw 255,80
	dw 220,180
	dw 140,180
	dw 20,100
	dw 200,20
__object_end:

__object_data1:
	dw 40+50,40-10
	dw 40+60,40+40
	dw 40+140,40+10
	dw 40+70,40+50
	dw 40+160,40+75
	dw 40+30,40+120
	dw 40+20,40+60
	dw 40-10,40+30
	dw 40+50,40-10
__object_end1:


__object_data2:
	dw 0,0
	dw 319,254
	dw 156,254
	dw 0,0
__object_end2:


object_dx: dw 0
object_dy: dw 0

object_index db 0
object_ptr: dw 0

get_current_object:
	ld a,(object_index)
	ld hl, object_table
	add a,a
	add a,a
	add hl,a
	ret


object_table:
	dw __object_data
	dw (__object_end-__object_data)

	dw __object_data1
	dw (__object_end1-__object_data1)
if LAYER_2_320
	dw __object_data2
	dw (__object_end2-__object_data2)
endif
object_table_end:

_border:
	ds 2*2*5

make_border:
	ld hl,(_xmin)
	ld de,(_xmax)

	ld (_border+0*4+0),hl	; p0.x
	ld (_border+1*4+0),de	; p1.x
	ld (_border+2*4+0),de	; p1.x
	ld (_border+3*4+0),hl	; p3.x
	ld (_border+4*4+0),hl	; p4.x



	ld hl,(_ymin)
	ld de,(_ymax)
	ld (_border+0*4+2),hl	; p0.y
	ld (_border+1*4+2),hl	; p1.y
	ld (_border+2*4+2),de	; p2.y
	ld (_border+3*4+2),de	; p3.y
	ld (_border+4*4+2),hl	; p4.y


	ret

_palette:
			db 0
			db %11100000
			db %00011100
			db %11111111
			db %00000011
_palette_end:

_test_palette:
    nextreg $43,%00010001 ; layer 2 first palette
.set_palette16
    nextreg $40,0         ; start at colour 0 and auto increment
    ld b, _palette_end-_palette           ; 16 colours 
    ld hl,_palette
_next:
    ld a,(hl)
    inc hl
    nextreg $41,a
	djnz _next
    ret


init_joystick:
	call init_set_min_max

	call _test_palette



	ld a, 0
	ld (just_pressed_md2),a
	ld a, %01001000	;  stick 1 - MD1 
	ld b, %00100010  ; stick 2 - MD2
	or b
	nextreg 5,a

if 0
	my_break
	nextreg $28,128
	nextreg $29,$00		; left strick - pad 1

	ld hl,pad_table
	ld b,12
.loop:
	ld a,(hl)
	inc hl
	nextreg $2b,a
	djnz .loop
	ret
pad_table:
	db %000_000		;mode
	db %000_001		;X
	db %000_010		;Z
	db %000_011		;Y

	db %111_111		; start
	db %111_111		; A
	db %111_111		; C
	db %111_111		; B
	db %111_111		; dU
	db %111_111		; dD
	db %111_111		; dL
	db %111_111		; dR
endif

stick_md1:db 0
stick_md1_just_Pressed:db 0
stick_md2:db 0
stick_md2_just_Pressed:db 0
stick_mdX:db 0
stick_mdX_just_Pressed:db 0

just_pressed_md2: db 0




read_nextrag:
	ld bc,$243b
	out (c),a
    inc b
	in a,(c)
	ret

read_sticks
	ld a,(stick_md1)	; what was pressed
	ld (stick_md1_just_Pressed),a

	in a,($1f)
	ld (stick_md1),a

	ld a,(stick_md2)	; what was pressed
	ld (stick_md2_just_Pressed),a

	in a,($37)
	ld (stick_md2),a

	ld a,(stick_mdx)	; what was pressed
	ld (stick_mdx_just_Pressed),a

	ld a,$B2
	call read_nextrag
	ld (stick_mdX),a

	// what was NOT pressed AND what is just pressed

	ld a,(stick_mdX)	; what is pressed
	ld d,a
	ld a,(stick_mdX_just_Pressed)	; what was not pressed
	cpl
	and d

	bit 0,a
	jr z , .nowt

	ld a,(object_index)
	inc a
	cp +(object_table_end-object_table)/4

	jr nz,.no_loop
	xor a
.no_loop:
	ld (object_index),a

.nowt:
	call do_input
	ret


do_input:
	ld a,(stick_mdX)	; right shoulder 
	bit 1,a
	jr z,normal

	ld a,(stick_md1)
	ld d,a

	ld bc,(_ymin)
	call handle_updown
	ld (_ymin),bc
	ld bc,(_ymax)
	call handle_updown
	ld (_ymax),bc
	ld bc,(_xmin)
	call handle_leftright 
	ld (_xmin),bc
	ld bc,(_xmax)
	call handle_leftright
	ld (_xmax),bc
.not_a1:



normal
	ld a,(stick_md1)
	ld d,a

	bit 7,d
	jr z, .not_y
	ld bc,(_ymin)
	call handle_updown
	ld (_ymin),bc
.not_y:
	bit 4,d
	jr z, .not_x
	ld bc,(_ymax)
	call handle_updown
	ld (_ymax),bc
.not_x:
	bit 6,d
	jr z, .not_b
	ld bc,(_xmin)
	call handle_leftright
	ld (_xmin),bc
.not_b:
	bit 5,d
	jr z, .not_a
	ld bc,(_xmax)
	call handle_leftright
	ld (_xmax),bc
.not_a:
	ret

handle_updown:
	bit 3,d
	jr z, .not_u
	ld a,b
	or c
	ret z
	dec bc
	ret
.not_u:
	bit 2,d
	jr z, .not_d
	ld a,b
	or a
	ret nz
if LAYER_2_320
	ld a,255
else
	ld a,191
endif
	cp c
	ret z
	inc bc
.not_d:
	ret

handle_leftright:
	bit 1,d
	jr z, .not_u
	ld a,b
	or c
	ret z
	dec bc
	ret
.not_u:
	bit 0,d
	jr z, .not_d
if LAYER_2_320
	ld a,1
	cp b
	jr nz,.is_d
	ld a, 319-256
	cp c
	ret z
else
	ld a,0
	cp b
	jr nz,.is_d
	ld a, 255
	cp c
	ret z
endif
.is_d:
	inc bc
.not_d:
	ret



