SNDFILE_CFLAGS = $(shell pkg-config --cflags sndfile)
SNDFILE_LIBS = $(shell pkg-config --libs sndfile)

NETPBM_CFLAGS =
NETPBM_LIBS = -lnetpbm

CFLAGS = -g -O2 -Wall $(SNDFILE_CFLAGS) $(NETPBM_CFLAGS)
LDFLAGS = $(SNDFILE_LIBS) $(NETPBM_LIBS)

PREFIX ?= /usr/local

BINDIR = $(PREFIX)/bin

GTP2WAV_OBJS = gtp2wav.o endian.o gtp.o loader.o modulation.o
BIN2GTP_OBJS = bin2gtp.o endian.o
PGM2SCR_OBJS = pgm2scr.o

BINS = gtp2wav bin2gtp pgm2scr

all: $(BINS)

%.o: %.c
	gcc -c -o $@ $(CFLAGS) $<
	
bin2gtp: $(BIN2GTP_OBJS)
	gcc -o $@ $^ $(LDFLAGS)

gtp2wav: $(GTP2WAV_OBJS)
	gcc -o $@ $^ $(LDFLAGS)

pgm2scr: $(PGM2SCR_OBJS)
	gcc -o $@ $^ $(LDFLAGS)

clean:
	rm -f $(GTP2WAV_OBJS)
	rm -f $(BIN2GTP_OBJS)
	rm -f gtp2wav
	rm -f bin2gtp

install: $(BINS)
	install -d $(BINDIR)
	install $^ $(BINDIR)

.PHONY: clean all install
