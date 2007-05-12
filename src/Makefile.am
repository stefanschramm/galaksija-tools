bin_PROGRAMS = bin2gtp chargendump

if HAS_SNDFILE
bin_PROGRAMS += gtp2wav
endif

if HAS_NETPBM
bin_PROGRAMS += pgm2scr
endif

gtp2wav_SOURCES = 	gtp2wav.c \
			endian.c \
			endian.h \
			gtp.c \
			gtp.h \
			loader.c \
			loader.h \
			modulation.c \
			modulation.h

gtp2wav_LDADD = @SNDFILE_LIBS@
#gtp2wav_CPPFLAGS = @SNDFILE_CFLAGS@

bin2gtp_SOURCES =	bin2gtp.c \
			endian.c \
			endian.h

chargendump_SOURCES =	chargendump.c

pgm2scr_SOURCES =	pgm2scr.c

pgm2scr_LDADD = -lnetpbm
