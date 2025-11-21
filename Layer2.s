
MMU_SLOT2 equ $52
MMU_SLOT3 equ $53


ex_page: db 0

set_screen_page_ex: macro \0
	ld a,\0+%10000
	ld (ex_page),a
	push bc

    ld bc, $123b   
	out (c), a

	pop bc
	endm


set_screen_page_de_ex_no_push: macro
	ld b,6
	bsra de,b
	ld a,e
	and 7
	or %10000
	ld (ex_page),a

    ld bc, $123b   
	out (c), a

	endm

set_screen_page_a_ex: macro
	rlc a
	rlc a
	and 3
	set_screen_page_a_ex_inplace
	endm

set_screen_page_a_ex_inplace: macro
	or %10000
	ld (ex_page),a
	push bc

    ld bc, $123b   
	out (c), a

	pop bc
	endm



set_screen_page_ex_have_bc_hl macro \0
	ld a,\0+%10000
	ld (hl),a
	out (c), a
	endm

	
set_screen_page_ex_have_bc macro \0
	ld a,%10000+\0
	ld (ex_page),a
	out (c), a
	endm


inc_screen_page_ex:  macro
	ld a,(ex_page)
	inc a
	ld (ex_page),a
	push bc
    ld bc, $123b   
	out (c), a
	pop bc
	endm


;   ld bc, $123b   
;	ld hl,ex_page
inc_screen_page_ex_have_bc_hl: macro
	inc (hl)
	ld a,(hl)
	out (c), a
	endm

inc_screen_page_ex_have_bc: macro
	ld a,(ex_page)
	inc a
	ld (ex_page),a
	out (c), a
	endm

set_background_screen_macro macro
	ld a,(shadow_layer_2_page)
	add a,\0
	add a,a
	nextreg MMU_SLOT2,a
	inc a
	nextreg MMU_SLOT3,a
	endm

Fill_Lines	macro
	push bc
	push de
	push hl


	ld a,(_colour)
	ld h,b
	ld d,h
	ld l,e

	ld (hl),a

	ld a, iyl	; length

	sub e
	ld b, 0
	ld c, a

	inc bc
	ld e,l
	inc l

	ldir
	pop hl
	pop de
	pop bc

	endm


flip_screens:
	ld hl, (first_layer_2_page)
	ld a ,h
	ld h,l
	ld l ,a
	ld	(first_layer_2_page),hl

	call set_front_back_buffers

	ret

dma_cls:
	; transfer the DMA "program" to the port
	push hl
	push bc
	ld      hl,CLSDMA_Start
	ld      b,CLSDMA_End - CLSDMA_Start
	ld      c,DMA_PORT
	otir
	pop bc
	pop hl
	ret

dma_copy:
	; transfer the DMA "program" to the port
	push hl
	push bc
	ld      hl,COPYDMA_Start
	ld      b,COPYDMA_End - COPYDMA_Start
	ld      c,DMA_PORT
	otir
	pop bc
	pop hl
	ret

COPY:
    ld bc,$123b  
	ld hl,ex_page 
	set_screen_page_ex_have_bc_hl 0

	set_screen_page_ex_have_bc 0
	call dma_copy

	inc_screen_page_ex_have_bc_hl
	set_background_screen_macro 1
	call dma_copy

	inc_screen_page_ex_have_bc_hl
	set_background_screen_macro 2
	call dma_copy

if LAYER_2_320 == 1

	inc_screen_page_ex_have_bc_hl
	set_background_screen_macro 3
	call dma_copy

	inc_screen_page_ex_have_bc_hl
	set_background_screen_macro 4
	call dma_copy
endif
	set_screen_page_ex_have_bc 0

	call reset_background

	ret


CLS:
	ld a,0
	ld (CLSDMA_SOURCEVALUE),a

    ld bc,$123b  
	ld hl,ex_page 


	border 1

	set_screen_page_ex 0
	set_screen_page_ex_have_bc_hl 0
	call dma_cls

	inc_screen_page_ex_have_bc_hl
	call dma_cls

	inc_screen_page_ex_have_bc_hl
	call dma_cls


if LAYER_2_320 == 1

	border 2


	inc_screen_page_ex_have_bc_hl
	call dma_cls


	inc_screen_page_ex_have_bc_hl
	call dma_cls

endif
	set_screen_page_ex_have_bc 0
	border 0
	ret


set_screen_page_noB4:
	push af
	push bc
    or %00001010      ; shadow layer2 , is visible and layer 2 write paging

    ld bc, $123b   
	out (c), a
	pop bc
	pop af
    ret





save_background:
	ld d,MMU_SLOT2
	call get_CR
	ld (page2),a

	ld d,MMU_SLOT3
	call get_CR
	ld (page3),a

	ret

reset_background
	ld a,(page2)
	nextreg MMU_SLOT2,a
	ld a,(page3)
	nextreg MMU_SLOT3,a
	ret;


page2: db 0
page3: db 0
layer_2_flipped: db %00001000


CLSDMA_SourceValue:  db 0

CLSDMA_Start:
	db $83
	db  %01111101                           ; R0-Transfer mode, A -> B
	dw  CLSDMA_SourceValue                 ; R0-Port A, Start address (source)
	dw  $4000                                           ; R0-Block length

	db  %00100100                    ; R1 - A fixed memory

	db  %00010000                    ; R2 - B incrementing memory

	db      %10101101                 ; R4-Continuous
	dw      $0000                     ; R4-Block Address

	db      $cf                                                     ; R6 - Load
	db      $87                                                     ; R6 - enable DMA;
CLSDMA_End:

COPYDMA_Start:
	db $83
	db  %01111101                           ; R0-Transfer mode, A -> B
	dw  $4000                 				; R0-Port A, Start address (source)
	dw  $4000                               ; R0-Block length

	db  %00010100                    ; R1 - A fixed memory
;        db  %01010100                    ; R1 - A incrementing memory

	db  %00010000                    ; R2 - B incrementing memory

	db      %10101101                 ; R4-Continuous
	dw      $0000                     ; R4-Block Address

	db      $cf                                                     ; R6 - Load
	db      $87                                                     ; R6 - enable DMA;
COPYDMA_End:


if LAYER_2_320 == 1

first_layer_2_page: db 9
shadow_layer_2_page: db 9+(320/64)*(FB_DIFFERENT)

else

first_layer_2_page: db 9
shadow_layer_2_page: db 9+((192/64)*FB_DIFFERENT)

endif


video_setup:
	call save_background

	call set_front_back_buffers

if LAYER_2_320 == 1
	; layer 2 control 320x256
	nextreg $70, %00010000

	; layer 2 clip window to 320x256
	nextreg $1c ,%00000001
	nextreg $18,0
	nextreg $18,300/2-1
	nextreg $18,0
	nextreg $18,256-1

else
	; layer 2 control 256x192
	nextreg $70, %00000000

	; layer 2 clip window to 256 x 192
	nextreg $1c ,%00000001
	nextreg $18,0
	nextreg $18,-1+256
	nextreg $18,0
	nextreg $18,-1+192
endif

	ld a, %00000101     ; bank 0 / W+R	
	call set_screen_page_nob4

	set_screen_page_ex 0

    nextreg $15,%00000011 ; no low rez , LSU , sprites over border , sprite visible

    ret

set_front_back_buffers:
    ld a,(first_layer_2_page)
    nextreg $12 , a ; what was hidden is now visible
	ld a,(shadow_layer_2_page)
    nextreg $13 , a ; so this will now be hidden
	ret


show_p