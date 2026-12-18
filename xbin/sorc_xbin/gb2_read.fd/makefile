SHELL=/bin/sh
#
SRCS=   gb2_read.f grange.f makepds.f makepdsens.f putgbexn.f setbit.f
OBJS=   gb2_read.o grange.o makepds.o makepdsens.o putgbexn.o setbit.o

# Tunable parameters
#
# FC		Name of the fortran compiling system to use
# LDFLAGS	Flags to the loader
# LIBS		List of libraries
# CMD		Name of the executable
# PROFLIB	Library needed for profiling
#
FC =		ifort
#LDFLAGS = -p -bnoquiet -bloadmap:mug
#LDFLAGS = -pg

INC= /nwprod/lib/incmod/g2_4
LIBS= -L/nwprod/lib -lg2_4 -lw3nco_4 -lbacio_4 \
	-ljasper -lpng -lz

CMD =		/u/Bo.Cui/xbin/gb2_read
PROFLIB =	-lprof

# To perform the default compilation, use the first line
# To compile with flowtracing turned on, use the second line
# To compile giving profile additonal information, use the third line
# WARNING:  SIMULTANEOUSLY PROFILING AND FLOWTRACING IS NOT RECOMMENDED 
FFLAGS =        -O3 -g -convert big_endian -I $(INC)
#FFLAGS =	 -F
#FFLAGS =	 -Wf"-ez"

# Lines from here on down should not need to be changed.  They are the
# actual rules which make uses to build a.out.
#
all:		$(CMD)

$(CMD):		$(OBJS)
	$(FC) $(LDFLAGS) -o $(@) $(OBJS) $(LIBS)
	rm -f $(OBJS)

# Make the profiled version of the command and call it a.out.prof
#
$(CMD).prof:	$(OBJS)
	$(FC) $(LDFLAGS) -o $(@) $(OBJS) $(PROFLIB) $(LIBS)
# $(FC) -standard-semantics -assume nostd_mod__proc_name $(LDFLAGS) -o $(@) $(OBJS) $(PROFLIB) $(LIBS)
clean:
	-rm -f $(OBJS)

clobber:	clean
	-rm -f $(CMD) $(CMD).prof

void:	clobber
	-rm -f $(SRCS) makefile
