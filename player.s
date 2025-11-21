
MY_BREAK	macro
        db $fd,00
		endm

border macro   
    ld a, \0
    out ($fe),a 
endm

include "options.s"

 DMA_PORT    equ $6b ;//: zxnDMA

    OPT Z80
    OPT ZXNEXTREG   

    seg     CODE_SEG, 4:$0000,$8000
    seg     STNICC_SEG, $30:$0000,$0000 
    

    seg     CODE_SEG

	include "irq.s"


    org $8200                    ; Start of application
StackEnd:
	ds	128
StackStart:
    ds  2

wow: db 1

StartAddress:
start:
    ld sp , StackStart

    nextreg 7,%11 ;/ 28mhz
    
   call video_setup

    call init_vbl

	call init_joystick

.loop
if 1
    call _test_loop
else
	call cls
    border 7

    ld hl,255
    ld (a_p0_x),hl
    ld hl,0
    ld (a_p0_y),hl
    ld hl,0
    ld (a_p1_x),hl
    ld hl,191
    ld (a_p1_y),hl
    ld a,3
    ld (_colour),a
    call    _plotLine

    border 1
    ld hl,16
    ld (a_p0_x),hl
    ld hl,100
    ld (a_p0_y),hl
    ld hl,16+16
    ld (a_p1_x),hl
    ld hl,128+8
    ld (a_p1_y),hl
    ld a,2
    ld (_colour),a
    call    _plotLine

    border 2
    ld hl,255
    ld (a_p0_x),hl
    ld hl,129
    ld (a_p0_y),hl
    ld hl,0
    ld (a_p1_x),hl
    ld hl,129
    ld (a_p1_y),hl
    ld a,1
    ld (_colour),a
    call    _plotLine


    border 4
endif


    call read_sticks

    call wait_vbl
    call flip_screens

    jr .loop

flash: db 0

_COLOUR: ds 1

min_max_y: ds 2


include  "Layer2.s"
include "linedraw.s"
include "linedraw_16.s"

include "midpoint.s"
include "test.s"

//include "nulinedraw.s"

// this is the address of the first part of the scene koaded in

   seg STNICC_SEG
 _1:
 	savenex "player.nex",start


