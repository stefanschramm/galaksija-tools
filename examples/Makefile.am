EXTRA_DIST = 	hello.asm \
		fire.asm \
		particle.asm \
		stars.asm \
		demon.asm \
		demon-scripts.inc \
		demon-frames.inc \
		chariots.asm \
		hardware.asm

%.bin: %.asm
	z80asm -I../include -o $@ $<

%.z80: %.bin
	echo -ne "Z80ASM\0032\0012\0072\0054" > $@
	cat $< >> $@

%.gtp: %.bin
	bin2gtp -o $@ $<

%.wav: %.gtp
	gtp2wav -o $@ $<

%.hex: %.bin
	hexdump -C $< > $@

demon.bin: demon.asm demon-scripts.inc demon-frames.inc
