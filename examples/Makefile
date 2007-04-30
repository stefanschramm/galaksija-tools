all:

%.bin: %.asm
	z80asm -I../include -o $@ $<

%.gtp: %.bin
	bin2gtp -o $@ $<

%.wav: %.gtp
	gtp2wav -o $@ $<

%.hex: %.bin
	hexdump -C $< > $@

clean:
	rm -f *.wav
	rm -f *.bin
	rm -f *.hex
	rm -f *.gtp

.PHONY: clean
