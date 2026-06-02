#
# GNU makefile for sample Dynamically Linked UDFs.
#

include ../supplibs.mk

export PODS=liblats.pod
export XCFLAGS="-DUSELATS=1 -DGOT_NETCDF -I/usr/local/Cellar/netcdf-c-4.10.0/include -I/usr/local/Cellar/hdf4-4.3.1/include"
export EXTRAS=galats.o lats.o  latsgrib.o  latsgribmap.o  latsint.o  \
              latsnc.o  latssd.o latsstat.o  latstime.o \
              fgutil.o fgbds.o ShaveMantissa.o
export GSFS=lats4d.gs

ifeq ($(ARCH),AIX)
export XLDFLAGS = /usr/local/Cellar/netcdf-c-4.10.0/lib/libnetcdf.a /usr/local/Cellar/hdf4-4.3.1/lib/libmfhdf.a 
endif

%:
	@$(MAKE) -f ../gex.mk $@ CSRC="liblats.c"

html:
	./lats4d.sh -h | ./mkhtml.pl -t >  lats4d.html
	./lats4d.sh -h | ./mkhtml.pl    >> lats4d.html
	@$(MAKE) -f ../gex.mk html CSRC="liblats.c"

VERSION:
	./lats4d.sh -h | grep '(Version' | cut -d' ' -f12 > VERSION

BASEN = lats4d-$(shell cat VERSION)

dist: html VERSION
	/bin/rm -rf $(BASEN)
	mkdir -p $(BASEN)
	cp ChangeLog README NEWS lats4d.html \
           lats4d.gs lats4d.sh $(BASEN)
	cp INSTALL.txt $(BASEN)/INSTALL # so that make install works
	tar cvfz $(BASEN).tar.gz $(BASEN)
 
