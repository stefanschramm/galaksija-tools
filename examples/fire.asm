include "galaksija.inc"

	org g_user_mem

	jp main		;2c3a

fuel1:
	dw 5		;2c3d

	ds 1		;2c3f	padding (spare bytes)

patterns:		;2c40	pattern buffer
	db 10000000b
	db 10000000b
	db 10000000b
	db 10000000b
	db 10000000b
	db '.'
	db ','
;	db 10000000b
;	db 10010000b
	db 10000010b
	db 10000100b
	db 10010000b
	db 10000001b
	db 10010000b
	db 10000010b
	db 10100000b
	db 10000100b
	db 10010000b
	db 10011000b
	db 10011000b
	db 10000011b
	db 10100010b
	db 10000011b
	db 10001100b
	db 10001100b
	db 10011000b
	db 10010001b
	db 10100001b
	db 10010100b
	db 10010110b
	db 10001101b
	db 10011001b
	db 10100011b
	db 10011100b
	db 10011010b
	db 10001101b
	db 10010110b
	db 10100101b
	db 10101100b
	db 10011100b
	db 10101101b
	db 10111010b
	db 10100111b
	db 10001111b
	db 10101101b
	db 10011110b
	db 10010111b
	db 10010111b
	db 10100111b
	db 10001111b
	db 10101111b
	db 10101111b
	db 10011111b
	db 10111011b
	db 10011111b
	db 10111011b
	db 10111101b
	db 10011111b
	db 10101111b
	db 10101111b
	db 10101111b
	db 10111111b
	db 10111111b
	db 10111111b
	db 10111111b
	db 10111111b

fuel2: 
	dw 0
	
fireplace:
	ds 512+33	; back buffer

burn:
	ld hl,fireplace
	ld de,31
	ld bc,0002h

	exx

	ld b,00h
	ld h,(patterns>>8)&00ffh
	ld de,g_video_mem

	exx

; 00xxxxxx

burn_loop:
	push hl
	ld a,(hl)

	add hl,de
	add a,(hl)

	inc hl
	add a,(hl)

	inc hl
	add a,(hl)

	srl a
	srl a

	pop hl
	ld (hl),a

	exx

	add patterns&00ffh
	ld l,a

	ld a,(hl)
	ld (de),a

	inc e

	exx

	inc hl

	djnz burn_loop

	exx
	inc d
	exx
	dec c

	jr nz,burn_loop

	ret


fuel_me:
	ld e,(hl)	; de=(hl)
	inc hl
	ld d,(hl)

	inc de

	ld a,d		; and de,0fffh
	and 0fh
	ld d,a

	ld (hl),d	; (hl)=de
	dec hl 
	ld (hl),e

	ld h,d		; hl=de
	ld l,e

	ld a,(hl)
	and 3eh
	srl a

	ld b,0
	ld c,a
	ld hl,fireplace+512

	add hl,bc

	ld a,(hl)
	xor 3fh
	ld (hl),a

;	ld (hl),3fh

	ret

main:

main_loop:
	call burn

; reset if SPACE pressed

	ld hl,0x2000+31
	ld a,(hl)
	and 0x01
	jp z,0x0066

	ld hl,fuel1
	call fuel_me

	ld hl,fuel2
	call fuel_me

	jr main_loop
