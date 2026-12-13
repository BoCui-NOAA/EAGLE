SHELL=/bin/bash

FC      =$(FCMP)
FC90    =$(FCMP95)
LDR     =$(FCMP)

INCS    =$(INCSM)
LIBS    =$(LIBSM)

FFLAGS  =$(FFLAGSM)
OMPFLAG =$(OMPFLAGM)
LDFLAGS =$(LDFLAGSM)

# Fallback library variables if LIBSM is not pre-populated by a build script
W3LIB   ?=$(if $(W3EMC_LIB4),$(W3EMC_LIB4),$(W3NCO_LIB4))
DEFAULT_LIBS =$(W3LIB) $(G2_LIB4) $(BACIO_LIB4) $(JASPER_LIB) $(PNG_LIB) $(Z_LIB)

SRCSf90 = ensstat.f90 init_parm.f90 printinfr.f90 isrchne.f90
SRCSf   = EPDF.f SORTMM.f

SRCS    = $(SRCSf90) $(SRCSf)
OBJS    = $(SRCSf:.f=.o) $(SRCSf90:.f90=.o)
CMD     = aigefs_ensstat

.PHONY: allclean clean clobber install

$(CMD): $(OBJS)
	$(LDR) $(LDFLAGS) $(OBJS) $(if $(strip $(LIBS)),$(LIBS),$(DEFAULT_LIBS)) -o $(CMD)

%.o: %.f90
	$(FC90) $(FFLAGS) $(OMPFLAG) $(INCS) -c $< -o $@

%.o: %.f
	$(FC) $(FFLAGS) $(OMPFLAG) $(INCS) -c $< -o $@

allclean: clean all

clean:
	-rm -f $(OBJS) *.lst *.mod

clobber: clean
	-rm -f $(CMD)

install: $(CMD)
	cp $(CMD) ../../exec/$(CMD)
