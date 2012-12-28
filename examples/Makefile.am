EXTRA_DIST = 	hello.asm \
		fire.asm \
		particle.asm \
		stars.asm \
		demon.asm \
		demon-scripts.inc \
		demon-frames.inc \
		chariots.asm \
		hardware.asm \
		29c3.asm \
		29c3-banner.pgm \
		29c3-sin.py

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

29c3.bin: 29c3-banner.inc 29c3-sin.inc 29c3.asm

29c3-banner.inc: 29c3-banner.pgm
	pgm2scr -a $< > $@

29c3-sin.inc: 29c3-sin.py
	python $< > $@
