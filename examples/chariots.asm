; Chariots of Fire, by Dragan Vujkov
; (see http://retrospec.sgn.net/users/tomcat/yu/Galaksija/Misc/Html/ChariotsOfFire.php)

; This program demonstrates the use of Galaksija's audio output for simple
; music playback.

; Disassembly made with z80dasm, version 1.0.1
; command line: z80dasm -g 0x2c3a -lat -s chariots.sym -o chariots.zsm -b chariots.blk -S chariots.sym chariots.bin

	org	02c3ah

	di			;2c3a
	push ix			;2c3b
	ld ix,data_start		;2c3d	Pointer to the sound data

	ld bc,(data_end-data_start)/3	;2c41	Number of notes

checkbreak:
	ld a,(02031h)		;2c44	If BREAK is pressed 
	rrca			;2c47	
	jr c,loadnote		;2c48	

l2c4ah:
	ld a,(02031h)		;2c4a		Wait until BREAK is relased
	rrca			;2c4d	
	jr nc,l2c4ah		;2c4e	

	pop ix			;2c50		Return to BASIC
	ei			;2c52
	ret			;2c53

loadnote:
	push bc			;2c54
	ld h,(ix+000h)		;2c55	H = pitch
	inc ix			;2c58	
	ld e,(ix+000h)		;2c5a	DE = duration (in H-1 cycles)
	inc ix			;2c5d	
	ld d,(ix+000h)		;2c5f	
	inc ix			;2c62	

	ld a,003h		;2c64	If (DE > 03ff) || (DE == 0000)
	cp d			;2c66	
	jr c,soundloop_end	;2c67		Skip sound loop

	ld a,d			;2c69	
	or e			;2c6a	
	jr nz,soundloop_start	;2c6b

soundloop_end:
	pop bc			;2c6d	
	dec bc			;2c6e		BC--
	ld a,b			;2c6f		If BC == 0 Then
	or c			;2c70	
	jr nz,checkbreak	;2c71	

	pop ix			;2c73			Return to BASIC
	ei			;2c75
	ret			;2c76

; This loop produces a waveform like this:
 
; _____ ____  ___   __                    __   ___  ____ __________ __
; |   |_|  |__| |___||____|__________|____||___| |__|  |_|        |_|

; |     |     |     |     |     |     |     |     |     |     |     |
; |    |    |    |    |    |    |    |    |    |    |    |    |    |

; Two counters: H with period H' and L with H' - 1.

; Major period:  2*H*(H-1) * loop duration

; Frequency: 18 kHz/(2*H*(H-1))

soundloop_start:
	ld a,h			;2c77	Update "ld h,nn" and "ld l,nn"
	ld (02c8fh),a		;2c78	instructions below
	dec a			;2c7b	
	ld (02c9eh),a		;2c7c	H = H', L = H' - 1

	ld a,0b8h		;2c7f	Initial latch value			

soundloop:

	ld b,004h		;2c81	Pause					7
pause1:
	nop			;2c83							4
	djnz pause1		;2c84						63	13/8

	dec h			;2c86	H--					4

	jr nz,l2c90h		;2c87	If H == 0 Then				12
	
	ld (02038h),a		;2c89		Change output state
	xor 004h		;2c8c	
	ld h,07fh		;2c8e		Restore H to original value
l2c90h:


	ld b,004h		;2c90	Pause					7
pause2:
	nop			;2c92		
	djnz pause2		;2c93						63

	dec l			;2c95	L--					4
	jr nz,soundloop		;2c96	If L == 0 Then				12
	ld (02038h),a		;2c98		Change output state		===
	xor 004h		;2c9b						172 T states
	ld l,07eh		;2c9d		Restore L to original value

	dec de			;2c9f		DE--

	ld c,a			;2ca0	
	ld a,d			;2ca1		If DE == 0 	
	or e			;2ca2	
	ld a,c			;2ca3	
	jr nz,soundloop		;2ca4	

	jr soundloop_end	;2ca6			End loop

data_start:
	defb 07fh		;2ca8	7f 	 
	defb 065h		;2ca9	65 	e 
	defb 000h		;2caa	00 	. 

	defb 05fh		;2cab	5f 	_ 
	defb 04bh		;2cac	4b 	K 
	defb 000h		;2cad	00 	. 

	defb 055h		;2cae	55 	U 
	defb 043h		;2caf	43 	C 
	defb 000h		;2cb0	00 	. 

	defb 04bh		;2cb1	4b 	K 
	defb 03bh		;2cb2	3b 	; 
	defb 000h		;2cb3	00 	. 
	
	defb 055h		;2cb4	55 	U 
	defb 0aah		;2cb5	aa 	. 
	defb 000h		;2cb6	00 	. 
	
	defb 066h		;2cb7	66 	f 
	defb 065h		;2cb8	65 	e 
	defb 001h		;2cb9	01 	. 
	
	defb 07fh		;2cba	7f 	 
	defb 065h		;2cbb	65 	e 
	defb 000h		;2cbc	00 	. 
	
	defb 05fh		;2cbd	5f 	_ 
	defb 04bh		;2cbe	4b 	K 
	defb 000h		;2cbf	00 	. 
	
	defb 055h		;2cc0	55 	U 
	defb 043h		;2cc1	43 	C 
	defb 000h		;2cc2	00 	. 
	
	defb 04bh		;2cc3	4b 	K 
	defb 03bh		;2cc4	3b 	; 
	defb 000h		;2cc5	00 	. 
	
	defb 055h		;2cc6	55 	U 
	defb 029h		;2cc7	29 	) 
	defb 001h		;2cc8	01 	. 
	
	defb 07fh		;2cc9	7f 	 
	defb 065h		;2cca	65 	e 
	defb 000h		;2ccb	00 	. 
	
	defb 05fh		;2ccc	5f 	_ 
	defb 04bh		;2ccd	4b 	K 
	defb 000h		;2cce	00 	. 
	
	defb 055h		;2ccf	55 	U 
	defb 043h		;2cd0	43 	C 
	defb 000h		;2cd1	00 	. 
	
	defb 04bh		;2cd2	4b 	K 
	defb 03bh		;2cd3	3b 	; 
	defb 000h		;2cd4	00 	. 
	
	defb 055h		;2cd5	55 	U 
	defb 0aah		;2cd6	aa 	. 
	defb 000h		;2cd7	00 	. 
	
	defb 066h		;2cd8	66 	f 
	defb 065h		;2cd9	65 	e 
	defb 001h		;2cda	01 	. 
	
	defb 066h		;2cdb	66 	f 
	defb 051h		;2cdc	51 	Q 
	defb 000h		;2cdd	00 	. 
	
	defb 05fh		;2cde	5f 	_ 
	defb 0aah		;2cdf	aa 	. 
	defb 000h		;2ce0	00 	. 
	
	defb 066h		;2ce1	66 	f 
	defb 051h		;2ce2	51 	Q 
	defb 000h		;2ce3	00 	. 
	
	defb 07fh		;2ce4	7f 	 
	defb 0bch		;2ce5	bc 	. 
	defb 001h		;2ce6	01 	. 
	
	defb 03fh		;2ce7	3f 	? 
	defb 02ch		;2ce8	2c 	, 
	defb 000h		;2ce9	00 	. 
	
	defb 043h		;2cea	43 	C 
	defb 02eh		;2ceb	2e 	. 
	defb 000h		;2cec	00 	. 
	
	defb 04bh		;2ced	4b 	K 
	defb 034h		;2cee	34 	4 
	defb 000h		;2cef	00 	. 
	
	defb 055h		;2cf0	55 	U 
	defb 03bh		;2cf1	3b 	; 
	defb 000h		;2cf2	00 	. 
	
	defb 043h		;2cf3	43 	C 
	defb 086h		;2cf4	86 	. 
	defb 000h		;2cf5	00 	. 
	
	defb 055h		;2cf6	55 	U 
	defb 03bh		;2cf7	3b 	; 
	defb 000h		;2cf8	00 	. 
	
	defb 04bh		;2cf9	4b 	K 
	defb 096h		;2cfa	96 	. 
	defb 000h		;2cfb	00 	. 
	
	defb 05fh		;2cfc	5f 	_ 
	defb 042h		;2cfd	42 	B 
	defb 000h		;2cfe	00 	. 
	
	defb 055h		;2cff	55 	U 
	defb 0aah		;2d00	aa 	. 
	defb 000h		;2d01	00 	. 
	
	defb 07fh		;2d02	7f 	 
	defb 058h		;2d03	58 	X 
	defb 000h		;2d04	00 	. 
	
	defb 043h		;2d05	43 	C 
	defb 02eh		;2d06	2e 	. 
	defb 000h		;2d07	00 	. 
	
	defb 04bh		;2d08	4b 	K 
	defb 034h		;2d09	34 	4 
	defb 000h		;2d0a	00 	. 
	
	defb 055h		;2d0b	55 	U 
	defb 03bh		;2d0c	3b 	; 
	defb 000h		;2d0d	00 	. 
	
	defb 043h		;2d0e	43 	C 
	defb 086h		;2d0f	86 	. 
	defb 000h		;2d10	00 	. 
	
	defb 043h		;2d11	43 	C 
	defb 086h		;2d12	86 	. 
	defb 000h		;2d13	00 	. 
	
	defb 07fh		;2d14	7f 	 
	defb 058h		;2d15	58 	X 
	defb 000h		;2d16	00 	. 
	
	defb 043h		;2d17	43 	C 
	defb 02eh		;2d18	2e 	. 
	defb 000h		;2d19	00 	. 
	
	defb 04bh		;2d1a	4b 	K 
	defb 034h		;2d1b	34 	4 
	defb 000h		;2d1c	00 	. 
	
	defb 055h		;2d1d	55 	U 
	defb 03bh		;2d1e	3b 	; 
	defb 000h		;2d1f	00 	. 
	
	defb 043h		;2d20	43 	C 
	defb 086h		;2d21	86 	. 
	defb 000h		;2d22	00 	. 
	
	defb 055h		;2d23	55 	U 
	defb 03bh		;2d24	3b 	; 
	defb 000h		;2d25	00 	. 
	
	defb 04bh		;2d26	4b 	K 
	defb 096h		;2d27	96 	. 
	defb 000h		;2d28	00 	. 

	defb 05fh		;2d29	5f 	_ 
	defb 042h		;2d2a	42 	B 
	defb 000h		;2d2b	00 	. 
	
	defb 055h		;2d2c	55 	U 
	defb 0aah		;2d2d	aa 	. 
	defb 000h		;2d2e	00 	. 
	
	defb 066h		;2d2f	66 	f 
	defb 047h		;2d30	47 	G 
	defb 000h		;2d31	00 	. 
	
	defb 05fh		;2d32	5f 	_ 
	defb 042h		;2d33	42 	B 
	defb 000h		;2d34	00 	. 
	
	defb 066h		;2d35	66 	f 
	defb 047h		;2d36	47 	G 
	defb 000h		;2d37	00 	. 
	
	defb 07fh		;2d38	7f 	 
	defb 058h		;2d39	58 	X 
	defb 000h		;2d3a	00 	. 
	
	defb 07fh		;2d3b	7f 	 
	defb 0feh		;2d3c	fe 	. 
	defb 000h		;2d3d	00 	. 
data_end:
