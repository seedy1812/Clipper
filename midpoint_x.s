;---------------------------------
; Function clip_xmin
;---------------------------------
_clip_xmin:
	ld	a,(_in_count)
	or	a
	ret	z
	ld	hl,(_in)
	ld	de,__d5
	ldi
	ldi
;	ld	de,__d6
	ldi
	ldi
	ld	(_in),hl
	ld	hl,(_xmin)
	ld	(__d0),hl
	or a
	ex de,hl
	ld hl,(__d5)
	sbc hl,de
	jp	m, .min_update
	jp	.min_save
.min_next:
	ld	hl, (_in)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	(__d3),bc
	ld	(__d5),bc

	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	(__d4), bc
	ld	(__d6), bc
	ld	(_in),hl
	

	ld	hl,(__d3)
	ld	bc,(__d0)
	xor	a
	sbc	hl,bc
	ld	(__d3),hl
	bit	7,h
	jr	Z,.min_2in

	ld	hl,(__d1)
;	ld	bc,(__d0)	;; bc already d0
	xor	a
	sbc	hl,bc
	ld	(__d1),hl
	bit	7,h
	jr	NZ,.min_update

	call	_y_intercept
	jr	.min_update
.min_2in:

	ld	hl,(__d1)
;	ld	bc,(__d0)	;; bc already d0
	xor	a
	sbc	hl,bc
	ld	(__d1),hl
	bit	7,h
	jr	Z,.min_save

	ld	hl,(__d3)
	ld	bc,(__d1)
	ld	(__d3),bc
	ld	(__d1),hl

	ld	hl,(__d4)
	ld	bc,(__d2)
	ld	(__d4),bc
	ld	(__d2),hl

	call	_y_intercept
.min_save:
	ld	de, (_out)
	ld  hl, __d5
	ldi
	ldi
;;	ld  hl, __d6
	ldi
	ldi
	ld	(_out),de

	ld	hl,_out_count
	inc	(hl)
.min_update:
	ld	hl,(__d5)
	ld	(__d1),hl
	ld	hl,(__d6)
	ld	(__d2),hl
	ld	hl,_in_count
	ld	a,(hl)
	dec	a
	ld	(hl),a
	inc	a
	jp	NZ,.min_next


	ld	hl,(_out)
	add hl, -4
	ld	(_out),hl
;stuff.c:96: if ((out->x != saved_out->x) || (out->y != saved_out->y))
;	ld	hl, (_out)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	hl, (_saved_out)
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	xor	a
	ex	de,hl
	sbc	hl,bc
	jr	NZ,.min_out_not_saved
	ld	hl, (_out)
	inc	hl
	inc	hl
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	hl, (_saved_out)
	inc	hl
	inc	hl
	ld	a, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, a
	xor	a
	sbc	hl,bc
	jr	Z,.min_dec
.min_out_not_saved:
	ld	de,(_out)
	add	de,$0004
	ld	hl, (_saved_out)
	ldi
	ldi
	ldi
	ldi
	ret
.min_dec:
	ld	hl,_out_count
	ld	a, (hl)
	or	a
	ret	Z
	dec	(hl)
	ret


;---------------------------------
; Function clip_xmax
;---------------------------------
_clip_xmax:
	ld	a,(_in_count)
	or	a
	ret z

	ld	hl,(_in)
	ld	de,__d5
	ldi
	ldi
;	ld	de,__d6
	ldi
	ldi
	ld	(_in),hl

	ld	hl,(_xmax)
	ld	(__d0),hl

	ld	de,(__d5)
	ld	hl,(__d0)
	xor a
	sbc hl,de
	jp	M, .max_update
	jp	.max_save
.max_next:

	ld	hl, (_in)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc hl
	ld	(__d3),bc
	ld	(__d5),bc

	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	(__d4), bc
	ld	(__d6), bc
	ld	(_in),hl

	ld	hl,(__d0)
	ld	de,(__d3)
	xor	a
	sbc	hl,de
	ld	(__d3),hl

	bit	7,h
	jr	Z,.max_2in

	ld	hl,(__d0)
	ld	bc,(__d1)
	xor	a
	sbc	hl,bc
	ld (__d1),hl

	bit	7,h
	jr	nZ,.max_update

	call	_y_intercept
	jr	.max_update

.max_2in:
	ld	hl,(__d0)
	ld	bc,(__d1)
	xor	a
	sbc	hl,bc
	ld (__d1),hl 
	bit	7,h
	jr	Z,.max_save

	ld	hl,(__d3)
	ld	bc,(__d1)
	ld	(__d3),bc
	ld	(__d1),hl

	ld	hl,(__d4)
	ld	bc,(__d2)
	ld	(__d4),bc
	ld	(__d2),hl
	call	_y_intercept

.max_save:
	ld	de, (_out)
	ld  hl, __d5
	ldi
	ldi
;	ld  hl, __d6
	ldi
	ldi
	ld	(_out),de

	ld	hl,_out_count
	inc	(hl)

.max_update:
	ld	hl,(__d5)
	ld	(__d1),hl
	ld	hl,(__d6)
	ld	(__d2),hl
	ld	hl,_in_count
	ld	a,(hl)
	dec	a
	ld	(hl),a
	inc	a
	jp	NZ,.max_next

	ld	hl,(_out)
	add hl, -4
	ld	(_out),hl
;stuff.c:164: if ((out->x != saved_out->x) || (out->y != saved_out->y))
;	ld	hl, (_out)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	hl, (_saved_out)
	ld	a, (hl)
	inc	hl
	ld	h, (hl)
	ld l,a
	xor	a
	sbc	hl,bc
	jr	NZ,.max_out_not_saved
	ld	hl, (_out)
	inc	hl
	inc	hl
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	hl, (_saved_out)
	inc	hl
	inc	hl
	ld	a, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, a
	xor	a
	sbc	hl,bc
	jr	Z,.max_dec
	
.max_out_not_saved:
	ld	de,(_out)
	add	de,4
	ld	hl, (_saved_out)
	ldi
	ldi
	ldi
	ldi
	ret
.max_dec:
	ld	hl,_out_count
	ld	a, (hl)
	or	a
	ret	Z
	dec	(hl)
	ret

;---------------------------------
; Function y_intercept
;---------------------------------
_y_intercept:
	ld	hl,(__d1)
	ld	a,h
	or	l
	ret z
	ld	hl,(__d3)
	ld	a,h
	or	l
	ret z
.while1:
	ld	hl,(__d2)
	ld	de,(__d4)
	add	hl,de
	ex de,hl
	ld b,1
	bsra de,b
	bit 7,d
	jr z ,.meh1
	inc de
.meh1:
	ld	(T_D6),de

	ld	hl,(__d3)
	ld	de,(__d1)
	add	hl,de
	ex de,hl
	ld b,1
	bsra de,b
	bit 7,d
	jr z ,.meh2
	inc de
.meh2:
	ld	(T_D5),de

	inc de
	ld a,d
	or e
	jr	z,.iend
	dec de

	ld a,d
	or e
	jr	z,.iend

	bit 7 ,d
	ld de,(t_D5)
	ld hl,(t_D6)
	jr nz , .loop

	ld	(__d1),de
	ld	(__d2),hl
	jp	.while1
.loop:
	ld	(__d3),de
	ld	(__d4),hl
	jp	.while1

.iend:
	ld	de, (_out)
	ld  hl, __d0
	ldi
	ldi
	ld  hl, t_d6
	ldi
	ldi
	ld	(_out),de
	ld	hl,_out_count
	inc	(hl)
	ret


