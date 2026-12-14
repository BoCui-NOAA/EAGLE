help([[
Load environment to build aigefs on Ursa (spack-stack-1.9.2)
]])

prepend_path("MODULEPATH", "/contrib/spack-stack/spack-stack-1.9.2/envs/ue-oneapi-2024.2.1/install/modulefiles/Core")

local stack_oneapi_ver = os.getenv("stack_oneapi_ver") or "2024.2.1"
load(pathJoin("stack-oneapi", stack_oneapi_ver))

local stack_mpi_ver = os.getenv("stack_mpi_ver") or "2021.13"
load(pathJoin("stack-intel-oneapi-mpi", stack_mpi_ver))

local cmake_ver = os.getenv("cmake_ver") or "3.27.9"
load(pathJoin("cmake", cmake_ver))

local zlib_ver = os.getenv("zlib_ver") or "1.2.13"
load(pathJoin("zlib", zlib_ver))

local libpng_ver = os.getenv("libpng_ver") or "1.6.37"
load(pathJoin("libpng", libpng_ver))

local jasper_ver = os.getenv("jasper_ver") or "2.0.32"
load(pathJoin("jasper", jasper_ver))

local libjpeg_ver = os.getenv("libjpeg_ver") or "2.1.0"
load(pathJoin("libjpeg", libjpeg_ver))

local netcdf_c_ver = os.getenv("netcdf_c_ver") or "4.9.2"
load(pathJoin("netcdf-c", netcdf_c_ver))

local netcdf_fortran_ver = os.getenv("netcdf_fortran_ver") or "4.6.1"
load(pathJoin("netcdf-fortran", netcdf_fortran_ver))

local ip_ver = os.getenv("ip_ver") or "5.1.0"
load(pathJoin("ip", ip_ver))

local g2c_ver = os.getenv("g2c_ver") or "2.1.0"
load(pathJoin("g2c", g2c_ver))

local g2_ver = os.getenv("g2_ver") or "3.5.1"
load(pathJoin("g2", g2_ver))

local w3emc_ver = os.getenv("w3emc_ver") or "2.10.0"
load(pathJoin("w3emc", w3emc_ver))

local bacio_ver = os.getenv("bacio_ver") or "2.4.1"
load(pathJoin("bacio", bacio_ver))

setenv("CC", "mpiicx")
setenv("CXX", "mpiicpx")
setenv("FC", "mpiifx")
setenv("I_MPI_CC", "icx")
setenv("I_MPI_CXX", "icpx")
setenv("I_MPI_FC", "ifx")
setenv("I_MPI_F90", "ifx")
setenv("I_MPI_F77", "ifx")

whatis("Description: aigefs build environment on Ursa")
