#!/usr/bin/env bash
set -eux

module purge
cwd=$(pwd)

progname=aigefs_ensstat

if [[ -f ../versions/build.ver ]]; then
  source ../versions/build.ver
fi

module use "${cwd}/../modulefiles/aigefs"
module load "${progname}"
module list

# Check final exec folder exists
mkdir -p ../exec

cd "${progname}.fd"

export FCMP=${FCMP:-mpiifx}
export FCMP95=${FCMP95:-$FCMP}

if [[ "${DEBUG:-N}" == "Y" ]]; then
  export FFLAGSM="-O0 -traceback -g -check all -ftrapuv -convert big_endian"
else
  export FFLAGSM="-O3 -traceback -convert big_endian"
fi

export RECURS=""
export LDFLAGSM=${LDFLAGSM:-""}
export OMPFLAGM=${OMPFLAGM:-""}

export INCSM="-I${G2_INC4}${W3EMC_INC4:+ -I${W3EMC_INC4}}"

export LIBSM="${G2_LIB4} ${W3EMC_LIB4} ${BACIO_LIB4} \
  ${JASPER_LIB:--L${jasper_ROOT}/lib64 -L${jasper_ROOT}/lib -ljasper} \
  ${PNG_LIB:--L${libpng_ROOT}/lib64 -L${libpng_ROOT}/lib -lpng} \
  ${Z_LIB:--L${zlib_ROOT}/lib64 -L${zlib_ROOT}/lib -lz}"

make -f Makefile clobber
make -f Makefile
make -f Makefile install
make -f Makefile clobber

exit 0
