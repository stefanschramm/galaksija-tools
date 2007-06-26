EXTRA_DIST = 	hello.asm \
		fire.asm

%.bin: %.asm
	z80asm -I../include -o $@ $<

%.gtp: %.bin
	bin2gtp -o $@ $<

%.wav: %.gtp
	gtp2wav -o $@ $<

%.hex: %.bin
	hexdump -C $< > $@
