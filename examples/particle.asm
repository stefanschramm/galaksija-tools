include "galaksija.inc"

star_num:	equ	25

	org g_user_mem

	jp main

star_buff:
	ds star_num*5,4

renew_cnt:
	db 42

rnd_cnt:
	dw 0

; align dot_loopup

	ds 02d00h-$,0

dot_lookup:
	db 0x01, 0x00	; line 0
	db 0x04, 0x00	; line 1
	db 0x10, 0x00	; line 2
	db 0x01, 0x10	; line 3
	db 0x04, 0x10	; line 4
	db 0x10, 0x10	; line 5
	db 0x01, 0x20	; line 6
	db 0x04, 0x20	; line 7
	db 0x10, 0x20	; line 8
	db 0x01, 0x30	; line 9
	db 0x04, 0x30	; line 10
	db 0x10, 0x30	; line 11
	db 0x01, 0x40	; line 12
	db 0x04, 0x40	; line 13
	db 0x10, 0x40	; line 14
	db 0x01, 0x50	; line 15
	db 0x04, 0x50	; line 16
	db 0x10, 0x50	; line 17
	db 0x01, 0x60	; line 18
	db 0x04, 0x60	; line 19
	db 0x10, 0x60	; line 20
	db 0x01, 0x70	; line 21
	db 0x04, 0x70	; line 22
	db 0x10, 0x70	; line 23
	db 0x01, 0x80	; line 24
	db 0x04, 0x80	; line 25
	db 0x10, 0x80	; line 26
	db 0x01, 0x90	; line 27
	db 0x04, 0x90	; line 28
	db 0x10, 0x90	; line 29
	db 0x01, 0xa0	; line 30
	db 0x04, 0xa0	; line 31
	db 0x10, 0xa0	; line 32
	db 0x01, 0xb0	; line 33
	db 0x04, 0xb0	; line 34
	db 0x10, 0xb0	; line 35
	db 0x01, 0xc0	; line 36
	db 0x04, 0xc0	; line 37
	db 0x10, 0xc0	; line 38
	db 0x01, 0xd0	; line 39
	db 0x04, 0xd0	; line 40
	db 0x10, 0xd0	; line 41
	db 0x01, 0xe0	; line 42
	db 0x04, 0xe0	; line 43
	db 0x10, 0xe0	; line 44
	db 0x01, 0xf0	; line 45
	db 0x04, 0xf0	; line 46
	db 0x10, 0xf0	; line 47

; DOT
; ===
; FAST dot routine

; Parameters:
;	L,B
; Destroys:
; 	AF,BC
; Returns:
;	HL: memory address of the dot
dot:
	ld h,dot_lookup>>8	;				7
	sla l			; L = Y coordinate [0 - 47]	8
				; clears Cf

	ld c,(hl)		; C = bitmask of the pixel	7

	inc l			;				4

	ld a,(hl)		;				7
	rla			;				4
	ld h,g_video_mem>>9	;				7
	rl h			; Add highest bit to H		8

	srl b			; B = X coordinate [0 - 64]	8
	jr nc,dot_even		;				12/7

	add a,b			; 				4
	ld l,a			;				4
	
	ld a,c			;				4
	rla			;				4
	or (hl)			;				7
	ld (hl),a		;				7
	ret			;				10

dot_even:
	add a,b
	ld l,a
	
	ld a,c
	or (hl)
	ld (hl),a
	ret

				;				===
				;				107+1

; CLEAR SCREEN 
; ============
; Clears the video RAM

; Destroys:
;	F,B,HL
clrscr:
	ld hl,g_video_mem
	ld b,0
clrscr_loop1:
	ld (hl),0xc0
	inc hl
	djnz clrscr_loop1
clrscr_loop2:
	ld (hl),0xc0
	inc hl
	djnz clrscr_loop2
	ret

; NEW STAR
; ========

; Destroys:
;	AF,DE
new_star:
	ex de,hl
	ld hl,(rnd_cnt)
	ex de,hl

	dec hl
	ld (hl),127		; ttl

	dec hl
	ld (hl),40*4		; fountain y pos

	ld a,(de)
	xor 055h
	inc de
	rrca
	rrca
	and 31
	add a,10
	neg
;	sub 16

	dec hl
	ld (hl),a

	dec hl
	ld (hl),32*4

	ld a,(de)
	xor 055h
	inc de
	rlca
	rlca
	and 31
	sub 16

	dec hl
	ld (hl),a

	ld a,d
	and 00fh
	ld d,a

	ex de,hl
	ld (rnd_cnt),hl
	ex de,hl

	ld de,005h
	add hl,de

	ret

; MAIN
; ====
main:
	call clrscr

	
	ld hl,star_buff
	ld b,star_num
new_loop:
	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	call new_star

	dec hl

	ex de,hl
	ld hl,(rnd_cnt)
	ld a,(hl)
	and 127
	ld (de),a
	ex de,hl

	inc hl
	djnz new_loop


main_loop:
	exx
	ld hl,star_buff
	exx
	ld b,star_num

draw_loop:
	exx
	
	ld a,(hl)

	sra a
	sra a

	inc hl
	add a,(hl)
	ld (hl),a

	srl a
	srl a

	ld b,a

	cp 1
	jr c,nkx1
	cp 63
	jr nc,nkx2

contx:
	inc hl
	ld a,(hl)
	inc a
	cp 15
	jp m,speedok
	ld a,15
speedok:
	ld (hl),a

	sra a
	sra a

	inc hl
	add a,(hl)
	ld (hl),a

	srl a
	srl a

	cp 1
	jr c,nky1
	cp 47
	jr nc,nky2

conty:
	inc hl

	ex de,hl

	ld l,a

	call dot

	push hl
	ex de,hl

	ld a,(hl)
	dec a
	ld (hl),a
	inc hl

	call z,new_star
	
	exx
	djnz draw_loop

	halt

	ld b,star_num
	ld a,0c0h
clear_loop:
	pop hl
	ld (hl),a
	djnz clear_loop

; reset if SPACE pressed

	ld hl,0x2000+31
	ld a,(hl)
	and 0x01
	jp z,0x0066

	jp main_loop

nkx1:
	ld a,1*4
	ld (hl),a

	dec hl
	ld a,(hl)
	neg
	ld (hl),a
	inc hl
	jr contx

nkx2:
	ld a,62*4
	ld (hl),a

	dec hl
	ld a,(hl)
	neg
	ld (hl),a
	inc hl
	jr contx


nky1:
	ld e,a

	ld a,1*4
	ld (hl),a

	dec hl
	ld a,(hl)
	neg
	ld (hl),a
	inc hl

	ld a,e
	jr conty

nky2:
	ld e,a

	ld a,46*4
	ld (hl),a

	dec hl
	ld a,(hl)
	neg
	ld (hl),a
	inc hl

	ld a,e
	jr conty

	ds 15
