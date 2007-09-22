include "galaksija.inc"

org g_user_mem

	jp main

str_roma:
	dm "ROMA: ", 0
str_romb:
	dm "ROMB: ", 0
str_latch:
	dm "LTCH: ", 0
str_keyb:
	dm "KEYB: ", 0
str_video:
	dm "VIDR: ", 0
str_sys:
	dm "SYSR: ", 0
str_user:
	dm "USRR: ", 0
str_topmem:
	dm "HIGH: ", 0
str_chksum:
	dm "      SUM ", 0
str_cons:
	dm "CSNT ", 0
str_ones:
	dm "ONES ", 0
str_zeros:
	dm "ZROS ", 0
str_mem:
	dm "MMRY", 0
str_nl:
	db 13
str_separator:
	dm "================================", 0
str_genuine:
	dm "GENUINE GALAKSIJA", 13
str_fake:
	dm "FAKE OR EMULATED GALAKSIJA", 13

area_roma:
	dw str_roma
	dw g_roma_base
	dw g_romb_base
	db 0 		; flags
	db 0		; checksum

area_romb:
	dw str_romb
	dw g_romb_base
	dw g_kbd_base
	db 0, 0

area_keyb:
	dw str_keyb
	dw g_kbd_base
	dw g_latch_base
	db 0, 0

area_latch:
	dw str_latch
	dw g_latch_base
	dw g_latch_base+1
	db 0, 0

area_video:
	dw str_video
	dw g_video_mem
	dw g_video_mem+0x0200
	db 0, 0

area_sys:
	dw str_sys
	dw g_video_mem+0x0200
	dw g_user_mem
	db 0, 0

area_user:
	dw str_user
	dw g_user_mem
	dw g_user_mem+0x1800
	db 0, 0

area_topmem:
	dw str_topmem
	dw g_user_mem+0x1800
	dw 0xffff
	db 0, 0

buff:
	dw 0

; ****************************************************************************
; PRINT INTEGER
; params: DE
; returns: 

print_int:
	ex de,hl
	ld (buff),hl
	ex de,hl

	ld de,buff
	call g_print_word_f

	ld de,str_nl
	call g_printstr_f

	ret

; ****************************************************************************
; COMPARE HL TO DE
; params: HL, DE
; returns: ZF set if equal

cmp_hlde:
	ld a,h		
	cp d	
	ret nz
	ld a,l
	cp e	
	ret

; ****************************************************************************
; DETECT ADDRESS
; params: HL
; returns: address flags in C
;
; bit | flag
; 7   | consistent
; 6   | ones
; 5   | zeros
; 4   | write

detect_addr:
	ld c,0

; check if we get 256 consistent reads from this address

	ld a,(hl)
	ld b,0
detect_addr_1:
	cp (hl)
	jr nz,detect_addr_2
	djnz detect_addr_1

	set 7,c

; check if value is all ones

detect_addr_2:

	ld a,(hl)
	cp 0xff
	jr nz,detect_addr_3

	set 6,c

detect_addr_3:

; check if value is all zeros

	ld a,(hl)
	cp 0x00
	jr nz,detect_addr_4
	
	set 5,c

; check if we can write to this address and read it back

detect_addr_4:

	ld a,(hl)
	push af

; bit 7 must be set, or we could trigger A7 clamp in latch

	ld a,0xaa
	ld (hl),a

	ld a,(hl)
	cp 0xaa 

	jr nz,detect_addr_5

	set 4,c

	pop af
	ld (hl),a
	ret

detect_addr_5:

	pop af
	ret

; ****************************************************************************
; CHECK SUM
; params: HL start, DE end
; returns: checksum in B

chksum:
	ld b,0

chksum_1:
	ld a,(hl)
	add b
	ld b,a

	inc hl
	call cmp_hlde

	ret z
	jr chksum_1

; ****************************************************************************
; PRINT FLAGS
; params: C
; returns:

print_flags:
	bit 7,c
	jr z,print_flags_1
	ld de,str_cons
	call g_printstr_f
print_flags_1:
	bit 6,c
	jr z,print_flags_2
	ld de,str_ones
	call g_printstr_f
print_flags_2:
	bit 5,c
	jr z,print_flags_3
	ld de,str_zeros
	call g_printstr_f
print_flags_3:
	bit 4,c
	jr z,print_flags_4
	ld de,str_mem
	call g_printstr_f
print_flags_4:
	ld de,str_nl
	call g_printstr_f
	ret

; ****************************************************************************
; LD DE,(HL+B)

ld_de_hl_off:
	push hl
	push bc
	push af

	inc b
	dec hl

ld_de_hl_off_1:
	inc hl
	djnz ld_de_hl_off_1

	ld e,(hl)
	inc hl
	ld d,(hl)

	pop af
	pop bc
	pop hl
	ret

; ****************************************************************************
; LD (HL+B),C

ld_hl_off_c:
	push hl
	push bc
	push af

	inc b
	dec hl

ld_hl_off_c_1:
	inc hl
	djnz ld_hl_off_c_1

	ld (hl),c

	pop af
	pop bc
	pop hl
	ret

; ****************************************************************************
; AREA STATUS
; params: HL pointer to area struct

area_status:
	; DE = section name

	ld b,0
	call ld_de_hl_off

	push hl
	call g_printstr_f
	pop hl

	; HL = section start

	ld b,2
	call ld_de_hl_off

	push hl
	
	push de
	pop hl

	call detect_addr
	call print_flags

	pop hl

	ld b,6
	call ld_hl_off_c
	
	; if consistent and not memory, calculate checksum

	bit 7,c
	ret z
	bit 4,c
	ret nz
	
	push hl

	ld de,str_chksum
	call g_printstr_f

	pop hl

	push hl

	; HL = section start
	; DE = section stop

	ld b,4
	call ld_de_hl_off

	push de

	ld b,2
	call ld_de_hl_off

	push de
	pop hl

	pop de

	call chksum

	pop hl

	ld c,b
	ld b,7
	call ld_hl_off_c

	ld e,c
	ld d,0
	call print_int

	ret

; ****************************************************************************
; IS GENIUNE

is_genuine:
	
	ld de,str_separator
	call g_printstr_f

	ld a,(area_roma+6)
	cp 10000000b
	jr nz,is_genuine_1

	ld a,(area_roma+7)
	cp 50
	jr nz,is_genuine_1

	ld a,(area_romb+6)
	cp 10000000b
	jr nz,is_genuine_1

	ld a,(area_romb+7)
	cp 62
	jr nz,is_genuine_1

	ld a,(area_keyb+6)
	cp 00000000b
	jr nz,is_genuine_1

	ld a,(area_latch+6)
	cp 00000000b
	jr nz,is_genuine_1

	ld a,(area_video+6)
	bit 7,a
	jr z,is_genuine_1
	bit 4,a
	jr z,is_genuine_1

	ld a,(area_sys+6)
	bit 7,a
	jr z,is_genuine_1
	bit 4,a
	jr z,is_genuine_1

	ld a,(area_user+6)
	bit 7,a
	jr z,is_genuine_1
	bit 4,a
	jr z,is_genuine_1

	ld a,(area_topmem+6)
	cp 00000000b
	jr nz,is_genuine_1

	ld de,str_genuine
	call g_printstr_f

	ret

is_genuine_1:

	ld de,str_fake
	call g_printstr_f

	ret

; ****************************************************************************
; MAIN

main:
	ld hl,area_roma
	call area_status

	ld hl,area_romb
	call area_status

	ld hl,area_keyb
	call area_status

	ld hl,area_latch
	call area_status

	ld hl,area_video
	call area_status

	ld hl,area_sys
	call area_status

	ld hl,area_user
	call area_status

	ld hl,area_topmem
	call area_status

	call is_genuine

	ret

ds 0,20
