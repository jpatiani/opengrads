#
# GNU makefile fragment for making dynamic libraries for GrADS
#

SHELL = /bin/bash

ARCH := $(shell uname -s)
MACH := $(shell uname -m)
ifeq ($(ARCH),Darwin)
   OS := MacOSX
else
ifeq ($(ARCH),FreeBSD)
   OS := FreeBSD
else
   OS := $(shell uname -o)
endif
endif

bintype=#        On windows this will be c, nc, nc4, dods, hdf
bindir = ../../bin

ifneq ($(wildcard ../include),)
       bindir = ../bin
       GAINC = ../include
else
ifneq ($(wildcard ../../include),)
       GAINC = ../../include
else
       GAINC = ../../cola/src
endif
endif

gexdir = $(bindir)/gex/$(bintype)

#
#                          C  Compiler Check
#                          -----------------

hintCC = /usr/bin/gcc    # user can suggest something different
CC = $(hintCC)

# Look for a C compiler
# ---------------------
ifeq ($(shell which $(CC)),)
   CC_ = $(CC)
   override CC := gcc
   ifeq ($(shell which $(CC)),)
         $(warning Cannot find CC = [$(CC_)], not even gcc can be found )
         HAS_CC = no#
   else
         $(warning Cannot find CC = [$(CC)], using gcc instead )
         HAS_CC = yes#   
         CC = gcc
   endif
else
   HAS_CC = yes   
endif

# Must have a C compiler
# ----------------------
ifeq ($(HAS_CC),no)
      $(error Cannot proceed without a C compiler )
endif

CPPFLAGS := -D___GAUDX___ -I. -I$(GAINC) -I/usr/local/include
CFLAGS   := $(LDFLAGS) -O -fno-common -fPIC 

# C compiler library
# ------------------
CLIBS    := $(shell gcc -print-file-name=libgcc.a )

#
#                       Fortran Compiler Check
#                       ----------------------

hintF90 = gfortran#   user can suggest something different
hintF77 = gfortran#        user can suggest something different

F77 = $(hintF77)
F90 = $(hintF90)
FC  = $(F77)
FFLAGS = $(FOPT) -I. -I$(GAINC) -fallow-argument-mismatch -fallow-invalid-boz

# FOPT = -g -fbounds-check

FOPT = -O

# Look for F77
# ------------
ifeq ($(shell which $(F90)),)
   HAS_F90 = no#
else
   HAS_F90 = yes#
endif 

# Look for F77
# ------------
ifeq ($(shell which $(F77)),)
   HAS_F77 = no#
   ifeq ($(HAS_F90),yes)
#           $(warning Cannot find F77 = [$(F77)] --- using [$(F90)] instead )
           F77 = $(F90)
           HAS_F77 = yes#
   else
           $(warning Cannot find F77 = $(F77) )
   endif 
else
   HAS_F77 = yes#
endif 

# Make sure we have what we need: F77
# -----------------------------------
ifeq ($(NEED_F77),yes)
  ifeq ($(HAS_F77),yes)
        FC = $(F77)
  else 
     $(error Cannot proceed without a F77 compiler )
 endif 
endif 

# Make sure we have what we need: F90
# -----------------------------------
ifeq ($(NEED_F90),yes)
  ifeq ($(HAS_F90),yes)
        FC = $(F90)
  else
     $(error Cannot proceed without a F90 compiler )
  endif
endif 

# Fortran compiler libraries
# --------------------------
ifeq ($(FC),g77)
# FLIBS := $(shell g77 -print-file-name=libg2c.a )
  FLIBS := -L$(shell dirname `g77 -print-file-name=libg2c.a` ) \
           -lg2c
else
ifeq ($(FC),g95) # does not yet work on Mac
  FLIBS := -L$(shell dirname `g95 -print-file-name=libf95.a` ) -lf95
  EXTENDED_SOURCE := -ffixed-line-length-132
else
ifeq ($(patsubst gfortran%,gfortran,$(FC)),gfortran)
  FLIBS := -L$(shell dirname `$(FC) -print-file-name=libgfortran.a` ) \
           -lgfortran
  EXTENDED_SOURCE := -ffixed-line-length-132
else
ifeq ($(ARCH),AIX)
  EXTENDED_SOURCE = -qfixed=132
else
  EXTENDED_SOURCE = -extend_source # ifort, osf1, 
endif
endif
endif
endif

#
#                          Libraries, etc
#                          --------------

LD := $(CC)
LDFLAGS := -shared 
DLLEXT:=so

LIBS += $(CLIBS) $(FLIBS) 

#                            -----------------------
#                            Platform Specific Stuff
#                            -----------------------

# Mac OS
# ------
ifeq ($(ARCH),Darwin)
	CLIBS = 
        LD = ../../cola/libtool
        CFLAGS := -O -fno-common -fPIC -mmacosx-version-min=10.9 
        FFLAGS += -mmacosx-version-min=10.9 
        DLLEXT=dylib
        LDFLAGS = -dynamiclib -Wl,-flat_namespace -Wl,-undefined -Wl,suppress
        #LIBS += -L/usr/local/lib -lreadline -lncurses -lgrib2c -ljasper /usr/local/lib/libpng16.dylib /usr/local/lib/libmfhdf.a /usr/local/lib/libdf.a -ludunits /usr/local/lib/libnetcdf.dylib -lzip -lbz2 /usr/local/lib/libxml2.dylib -liconv /usr/local/lib/libhdf5_hl.dylib /usr/local/lib/libhdf5.dylib -lsz -lssl -lcrypto /usr/local/lib/libgeotiff.dylib /usr/local/lib/libproj.dylib /usr/local/lib/libsqlite3.dylib -lcurl -ldl /usr/local/lib/libtiff.dylib /usr/local/lib/libwebp.dylib -lzstd /usr/local/lib/liblzma.dylib -lpthread -lLerc -ljbig /usr/local/lib/libjpeg.dylib -lz /usr/local/lib/libshp.dylib -lm  -mmacosx-version-min=10.9 -O2 -compatibility_version 2 -current_version 2.0 #-lSystemStubs 
	LIBS += -L/usr/local/Cellar/libXaw3dxft-1.6.4/lib -L/usr/local/Cellar/fontconfig-2.17.1/lib -L/usr/local/Cellar/freetype-2.14.3/lib -L/usr/local/Cellar/libsx-2.0.8/lib -L/usr/local/Cellar/libdap-3.21.1/lib -L/usr/local/Cellar/lzo-2.10.0/lib -L/usr/local/Cellar/zlib-1.3.2/lib -L/usr/local/Cellar/libaec-1.1.6/lib -L/usr/local/Cellar/libxml2-2.15.3/lib -L/usr/local/Cellar/hdf5-2.1.1/lib -L/usr/local/Cellar/netcdf-c-4.10.0/lib -L/usr/local/Cellar/netcdf-f-4.6.2/lib -L/usr/local/Cellar/libgeotiff-1.7.4/lib -L/usr/local/Cellar/gd-2.3.3/lib -L/usr/local/Cellar/tiff-4.7.1/lib -L/usr/local/Cellar/libjpeg-turbo3-1.4.1/lib -L/usr/local/Cellar/openjpeg-2.5.4/lib -L/usr/local/Cellar/nceplibs/lib -L/usr/local/Cellar/hdf4-4.3.1/lib -L/usr/local/Cellar/cairo-1.18.4/lib -L/usr/local/Cellar/pixman-0.46.4/lib -L/usr/local/Cellar/png-1.6.58/lib -L/usr/local/Cellar/libheif-1.21.2/lib -L/usr/local/Cellar/avif-1.4.1/lib -L/usr/local/Cellar/libwebp-1.6.0/lib -L/usr/local/Cellar/libiconv-1.19.0/lib -L/usr/local/Cellar/aom-3.13.3/lib -L/usr/local/Cellar/jasper-2.0.33/lib -L/usr/local/Cellar/shapelib-1.6.3/lib -L/usr/local/Cellar/libgeotiff-1.7.4/lib -L/usr/local/Cellar/udunits-1.12.11/lib -L/usr/local/Cellar/libgeotiff-1.7.4/lib -L/usr/local/Cellar/readline-8.3.0/lib -lreadline -lhistory -lgrib2c -ljasper -lpng16 -lz -lmfhdf -ldf -ljpeg -lz -lsz -ludunits  -lhdf5 -ljpeg -lz -lnetcdf -ludunits  -lgeotiff -ltiff -lshp -L/usr/local/Cellar/libdap-3.21.1/lib -L/usr/local/Cellar/openssl-3.5.6/lib -lgadap -ldapclient -ldap -lcurl -lxml2 -lssl -lcrypto -lz -L/usr/local/Cellar/libsx-2.0.8/lib -L/opt/X11/lib -lsx -lXaw -lXpm -lXmu -lXt -lXrender -lX11 -lz -ldl -lpthread -lm -mmacosx-version-min=10.9 -O2 -compatibility_version 2 -current_version 2.0

# AIX
# ---
else
ifeq ($(ARCH),AIX)
	CC = gcc -maix64
	FC = f95 -qextname
        FLIBS = 
	EXTENDED_SOURCE = -qfixed=132
        LD = ld
        CFLAGS := -O -fno-common -fPIC 
        DLLEXT=so
        LDFLAGS = -G -bnoentry -bexpall
        LIBS = -lc $(shell gcc -maix64 -print-file-name=libgcc_s.a ) -lxlf90 -lm

# Linux
# -----
else
ifeq ($(ARCH),Linux)
	FFLAGS += -fPIC
	DLLEXT=so
	LD = $(CC)
	LDFLAGS += -nostartfiles
#        CLIBS=
#        FLIBS=
else
ifeq ($(ARCH),FreeBSD)
	FFLAGS += -fPIC
endif
endif
endif
endif

# Cygwin
# ------
ifeq ($(OS),Cygwin)
	bintype=#dods
	LIBGRADS = ../../src/libgrads$(bintype).dll
	CFLAGS := $(LDFLAGS) -O -fno-common
	DLLEXT=dll
	LD = $(CC)
	LDFLAGS += -nostartfiles $(LIBGRADS)
endif

CFLAGS   += $(XCFLAGS)
CPPFLAGS += $(XCPPFLAGS)
LDFLAGS  += $(XLDFLAGS)
FFLAGS   += $(XFFLAGS)

#                            -----------------------
#                                 Building Rules
#                            -----------------------

CSRC := $(wildcard *.c) 
UDXS := $(addsuffix .gex,$(basename $(CSRC)))
HTMS := $(addsuffix .html,$(basename $(PODS)))
UDXT := $(wildcard *.udxt)

ifneq ($(XDLLS),)
	XDLLS_ = $(wildcard $(XDLLS).$(DLLEXT))
endif

all : $(UDXS) $(UDXT) $(PODS)

install : $(UDXS) $(UDXT) $(PODS)
	@/bin/mkdir -p $(bindir) $(gexdir) 
	/bin/cp -p $(UDXS) $(UDXT) $(XDLLS_) $(gexdir)
        ifneq ($(XBINS), )
	    /bin/cp -p $(XBINS)              $(bindir)
        endif
        ifneq ($(PODS), )
	    /bin/cp -p $(PODS)               $(bindir)
        endif
        ifneq ($(GSFS), )
	    /bin/cp -p $(GSFS)               $(gexdir)
        endif

html : $(HTMS)

clean distclean:
	@/bin/rm -rf $(UDXS) $(XBINS) \
                     *~ *.o *.pyc *.tmp *.pod *.html *.wiki *.[Mm][Oo][Dd]\
                     .grads.lats.table output/

% : ;
#	@echo Target $@ not defined in `pwd`

%.o : %.F
	$(FC) -c $(EXTENDED_SOURCE) $(FFLAGS) $(XFLAGS) $*.F

%.o : %.f
	$(FC) -c $(EXTENDED_SOURCE) $(FFLAGS) $*.f

%.o : %.f90
	$(FC) -c $(FFLAGS) $*.f90

%.o : %.F90
	$(FC) -c $(FFLAGS) $*.F90

%.pod : %.pod_
	cpp -ansi -DPOD $*.pod_ >$*.pod

%.pod : %.c
	cpp -DPOD $*.c >$*.pod

%.html : %.pod_
	cpp -ansi -DPOD $*.pod_ | pod2html --css=/pod.css --header > $*.html

%.html : %.pod
	cpp -ansi -DPOD $*.c | pod2html --css=/pod.css --header > $*.html

%.html : %.pl
	pod2html --css=/pod.css --header $*.pl > $*.html

%.wiki : %.c
	cpp -ansi -DPOD $*.c | pod2wiki --style mediawiki > $*.wiki

%.gex : %.o $(EXTRAS)
	$(LD) --tag=CC --mode=link $(CC) $(LDFLAGS) -o $@ $*.o $(EXTRAS) -I/usr/local/include $(LIBS) $(LDFLAGS)

%.x : %.o
	$(FC) $(FFLAGS) -o $@ $*.f


