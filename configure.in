AC_INIT(src/gtp.c)
AM_INIT_AUTOMAKE(galaksija-tools, 0.2.2)

AM_CONFIG_HEADER(config.h)

AC_PROG_CC()

PKG_CHECK_MODULES(SNDFILE, sndfile >= 1.0.2, ac_cv_sndfile="true", 
	AC_MSG_WARN([libsndfile not found. Some tools will not be built.]))

AM_CONDITIONAL(HAS_SNDFILE, test x$ac_cv_sndfile = xtrue)

AC_SUBST(SNDFILE_CFLAGS)
AC_SUBST(SNDFILE_LIBS)

AC_CHECK_LIB(netpbm, pgm_init, ac_cv_netpbm="true",
	AC_MSG_WARN([libnetpbm not found. Some tools will not be built.]))
AM_CONDITIONAL(HAS_NETPBM, test x$ac_cv_netpbm = xtrue)

AC_OUTPUT(	Makefile 
		src/Makefile 
		include/Makefile 
		examples/Makefile 
		doc/Makefile)
