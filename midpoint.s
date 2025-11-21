;_a:			ds 2
__d0:		ds 2
__d1:		ds 2
__d2:		ds 2
__d3:		ds 2
__d4:		ds 2
__d5:		ds 2
__d6:		ds 2	; d6 follows in mmemory d5
_xmin:		ds 2
_xmax:		ds 2
_ymin:		ds 2
_ymax:		ds 2
_in_count:	ds 1
_out_count:	ds 1
_in:		ds 2
_out:		ds 2
_saved_out:	ds 2
_crds_in:	ds 128
_crds_out:	ds 128
t_d5:		ds 2
t_d6:		ds 2


include	"midpoint_x.s" 
include	"midpoint_y.s" 

;	---------------------------------
; Function clear_out
; ---------------------------------
_clear_out:
	ld hl,(_out)
	ld d,h
	ld e,l
	inc de
	ld bc, -1+(_crds_out-_crds_in)
	ld (hl),0
	ldir
	ret



;---------------------------------
; Function clip_ld1
; ---------------------------------
_clip_ld0:
; de = input address
;	ld	de,_crds_in
	ld	hl,_crds_out
	jr _clip_cont

;---------------------------------
; Function clip_ld1
; ---------------------------------
_clip_ld1:
	ld	de,_crds_in
	ld	hl,_crds_out
	jr _clip_cont

;---------------------------------
; Function clip_ld2
; ---------------------------------
_clip_ld2:
	ld	de,_crds_out
	ld	hl,_crds_in
_clip_cont:
	ld	(_out), hl
	ld	(_saved_out), hl
	ld	(_in), de
	ld	a,(_out_count)
	ld	(_in_count),a
	xor	a
	ld	(_out_count),a
	ret

	jp	_clear_out


clip:
	border 4
	call	_clip_ld0
	call	_clip_xmin
	border 3
	call	_clip_ld2
	call	_clip_xmax
	border 4
	call	_clip_ld1
	call	_clip_ymin
	border 3
	call	_clip_ld2
	call	_clip_ymax
	border 4
	ret

