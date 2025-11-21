;in: DE - x0,y0; HL - x1,y1 
LineDraw:

if LAYER_2_320

	ld a,d
    ld d,e
    ld e,a

	ld a,h
    ld h,l
    ld l,a

endif

	ld a,(_colour)
	ld iyh,a

	ld	a,h
	sub	d
	jp z, .horizontal

	jr	nc,.setdy

    // flip coords so always going down

    ex de,hl

	neg
.setdy:	
    ld	h,a	; abs dy


	ld	a,l
	sub	e
	jp	c,.goingleft
	jp z,.vertical
.setdx:	
	ld l,a

    push af ; save if going left or right

	ld a,d
	and %11000000
if LAYER_2_320 == 0
	cp %11000000
	jr nz,.ok
	pop af
	ret
.ok:
endif

	set_screen_page_a_ex

    pop af


    cp	h	; cp dx and dy
    jr c,.loop2_pre

	srl	a	; a = max(dx , dy)/ 2	;
	ld	c,l	; loop by max abs(dx , dy)
	inc	c

	ex af,af'

	ld a,63
	and d
	ld d,a

.loop1
	ld a, iyh
	ld (de) , a

	ex af,af'
	sub	h
	jr	nc,.next1
	add	a,l

	inc	d

.next1:	
	inc	e

	ex af,af'

	bit 6,d
	jr z,.same_page1
	res 6,d
if LAYER_2_320 == 0
	ld a,(ex_page)
	cp $13
	ret z
endif
	inc_screen_page_ex
.same_page1

	dec	c
	jr	nz,.loop1
	ret

 .loop2_pre:
	ld	l,h	; swap dx and dy
	ld	h,a
	srl	a	; a = max(dx , dy)/ 2	;
	ld	c,l	; loop by max abs(dx , dy)
	inc	c

	ex af,af'
	ld a,63
	and d
	ld d,a

 .loop2:
	ld a, iyh
	ld (de) , a

	ex af,af'
	sub	h
	jr	nc,.next2
	add	a,l

	inc	e           ; inc d means  move down the screen
.next2:	
	ex af,af'
	inc	d

	bit 6,d
	jr z,.same_page2

	res 6,d
if LAYER_2_320 == 0
	ld a,(ex_page)
	cp $13
	ret z
endif
	inc_screen_page_ex
.same_page2
	dec	c
	jr	nz,.loop2
	ret

.goingleft

;/////////////////////////////////
	neg

    ld	l,a	
	
    cp	h	; cp dx and dy
	push af
	jr	nc,.noswap_x
	ld	l,h	; swap dx and dy
	ld	h,a
.noswap_x:	

	srl	a	; a = max(dx , dy)/ 2	;
	ld	c,l	; loop by max abs(dx , dy)
	inc	c

	ld a,d
	and %11000000
if LAYER_2_320 == 0
	cp %11000000
	jr nz,.not11
	pop af
	ret
.not11:
	endif

	set_screen_page_a_ex

	ld a,63
	and d
	ld d,a

    pop af
    
    // are we going left or right
    jr nc,.preloop4

	ex af,af'
.loop3
	ld a,iyh
	ld (de) , a

	ex af,af'
	sub	h
	jr	nc,.next3
	add	a,l

	dec	e
.next3:	
	ex af,af'
	inc	d

	bit 6,d
	jr z,.same_page3

	res 6,d
if LAYER_2_320 == 0
	ld a,(ex_page)
	cp $13
	ret z
endif
	inc_screen_page_ex
.same_page3
	dec	c
	jr	nz,.loop3
	ret

.preloop4:
	ex af,af'
 .loop4:

	ld a, iyh
	ld (de) , a

	ex af,af'
	sub	h
	jr	nc,.next4
	add	a,l

	inc	d           ; inc d means  move down the screen

.next4:	
	dec	e
	ex af,af'

	bit 6,d

	jr	z,.same_page4
	res 6,d
if LAYER_2_320 == 0
	ld a,(ex_page)
	cp $13
	ret z
endif
	inc_screen_page_ex
.same_page4

	dec	c
	jr	nz,.loop4
	ret

.vertical:
; always going down

	ld a,d					;start y
	and %11000000
	set_screen_page_a_ex

	ld a,h					; h is length
	or a
	jr z,.vdot
	ld b,a

	ld a,63					; y in the 64 bank
	and d
	ld d,a

	ld a,(_colour)			; set colour

.vert_next:
	ld (de),a				; write pixel
	inc d					; inc y

	bit 6,d					; see if 64
	jr z,.same

	res 6,d					; bit likee and 63
	ex af,af'				
	inc_screen_page_ex		; change 64 screen bank
	ex af,af'

	
.same:
	djnz .vert_next			; do the reest
	ret
.vdot:
	ld a,(_colour)			; just a sgnle pixel
	ld (hl),a
	ret

.horizontal
	ld a,l
	sub e
	jp nc,.fine 
	ex de,hl
.fine:
	push hl
	or a
	sbc hl,de
	ld b,h
	ld c,l
	pop hl

	ret c
	ret z


	ld a,d
	and %11000000

	set_screen_page_a_ex

	ld a,d
	and 63
	ld d,a

	ld a,iyh
	ld (de),a
	ld h,d
	ld l,e
	inc de

	ldir
	ret
	