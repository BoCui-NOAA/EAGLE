      program gb2inv 
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C  
C MAIN PROGRAM:  gb2inv 
C   PRGMMR: Gilbert        ORG: NP11        DATE: 2003-06-06
C
C PROGRAM HISTORY LOG:
C 2003-06-06  Gilbert
C 2007-09-25  Zhu      
C
C USAGE:
C   INPUT FILES:
C     UNIT 10  - Input GRIB file
C
C   SUBPROGRAMS CALLED: (LIST ALL CALLED FROM ANYWHERE IN CODES)
C     UNIQUE:    - gb2list                        
C     LIBRARY:
C       W3LIB    - errexit
C       BACIO    - baopenr, baopenw, baclose
C
C   EXIT STATES:
C     COND =   0 - SUCCESSFUL RUN
C          =   2 - Problem processing command line arguments
C          =   3 - Problem opening input GRIB file
C          =   4 - Problem opening output GRIB file
C          =   5 - Unknown conversion option
C
C REMARKS: LIST CAVEATS, OTHER HELPFUL HINTS OR INFORMATION
C
C ATTRIBUTES:
C   LANGUAGE: Fortran 90
C   MACHINE:  IBM SP
C
C$$$

      integer :: inver=0,outver=0,ipack=-1
      character(len=500) :: gfilein
      INTEGER(4) NARG,IARGC
      logical :: usemiss=.false., uvvect=.true.
C - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
C  GET ARGUMENTS
      NARG=IARGC()
         !   get filenames from first argument
         CALL GETARG(NARG,gfilein)
         if (NARG.ne.1) then
          print *, 'gb2inv: needs input file name'
          call errexit(3)
         endif
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  Open input and output grib files
!
      IFL1=10
      NCGB=LEN_TRIM(gfilein)
      CALL BAOPENR(ifl1,gfilein(1:NCGB),IOS)
      if (IOS.NE.0) then
         call errmsg('gbwrite: cannot open input GRIB file '//
     &               gfilein(1:NCGB))
         call errexit(3)
      endif
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  convert grib file
!
         call gb2list(ifl1)
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  close grib files
!
      CALL BACLOSE(ifl1,IOS)

      stop
      end

      subroutine gb2list(ifl1)
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    cnv21 
C   PRGMMR: Gilbert        ORG: W/NP11    DATE: 2003-06-11
C
C ABSTRACT: This subroutine converts every GRIB2 field in a file
C   to a GRIB1 field.  If a GRIB2 message contains more than one
C   data field, then each field is saved in individual GRIB1
C   messages.
C
C PROGRAM HISTORY LOG:
C 2003-06-11  Gilbert
C 2007-09-25  Zhu     
C
C USAGE:    CALL gb2list(ifl1)
C   INPUT ARGUMENT LIST:
C     ifl1   - Fortran unit number of input GRIB2 file
C
C   INPUT FILES:   See ifl1
C
C REMARKS: None
C
C ATTRIBUTES:
C   LANGUAGE: Fortran 90
C   MACHINE:  IBM SP
C
C$$$

      use grib_mod
      use params
      integer,intent(in) :: ifl1

      CHARACTER(len=1),allocatable,dimension(:) :: cgrib
      CHARACTER(len=8) :: ctemp
      type(gribfield) :: gfld
      integer,dimension(200) :: jids,jpdt,jgdt
      integer :: kpds(200),kgds(200),kens(200),kprob(2)
      integer :: kclust(16),kmembr(80)
      integer :: currlen=0
      integer :: igds(5)=(/0,0,0,0,0/)
      real :: xprob(2)
      logical*1,target,dimension(1) :: dummy
      logical :: unpack=.true.
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!in general, using four numbers jpdt(1),jpdt(2),jpdt(10),jpdt(12)
!to search any parameter.
!     temperature:          jpdt(1)=0,  jpdt(2)=0
!     geopotential height:  jpdt(1)=3,  jpdt(2)=5
!     wind-u:               jpdt(1)=2,  jpdt(2)=2
!     wind-v:               jpdt(1)=2,  jpdt(2)=3
!     relative humidity:    jpdt(1)=1,  jpdt(2)=1
!     2 meter temperature:  jpdt(1)=0,  jpdt(2)=0, jpdt(10)=103, jpdt(12)=2
!need to check GFS max/min temperature definition, it is not the same as 
!following ensemble definition
!     maximum temperature:  jpdt(1)=0,  jpdt(2)=4
!     mimimum temperature:  jpdt(1)=0,  jpdt(2)=5
      ifli1=0
      jdisc=-1
      jids=-9999
      jpdt=-9999    ! jpdt=-9999 for wildcard search
      jpdt(1)=3     ! Section 4, Octet 10 (Category=3:mass)
      jpdt(2)=5     ! Section 4, Octet 11 (table 4.2-0-3: parameter=5:Z)
!     jpdt(1)=0     
!     jpdt(2)=4    
!     jpdt(3)=2
!     jpdt(3)=4
!     jpdt(4)=0
!     jpdt(5)=96
!     jpdt(6)=0 
!     jpdt(7)=0 
!     jpdt(8)=1 
!     jpdt(9)=24
!     jpdt(10)=100  ! Section 4, Octet 23 & 29 (table 4.5: type=100: isobar)
!     jpdt(10)=103                                                          
!     jpdt(11)=0
!     jpdt(12)=100000
!     jpdt(13)=255   
!     jpdt(14)=0     
!     jpdt(15)=0     
      jgdt=-9999
!     how to use jpdtnum, check table 4.0
      jpdtn=0      ! jpdtn=0 for sinhle forecast/analysis match only
      jpdtn=1      ! jpdtn=1 for ensemble forecast match only
      jpdtn=-1     ! jpdtn=-1 for no match of pdt information
      jgdtn=-1
!      
      icount=1
      jskp=0

      print *, 'jpdt(1) = ', jpdt(1)
      do 
         call getgb2(ifl1,ifli1,jskp,jdisc,jids,jpdtn,jpdt,jgdtn,jgdt,
     &               unpack,jskp,gfld,iret)
         if ( iret.ne.0) then
            if ( iret.eq.99 ) exit
            print *,' getgb2 error = ',iret
            cycle
            !call errexit(17)
         endif
         
          print *, ' ====== Record = ', icount, ' ======'
          print *, 'gfld%version       =',gfld%version
          print *, 'gfld%discipline    =',gfld%discipline
          print *, 'gfld%idsectlen     =',gfld%idsectlen   
          print *, 'gfld%idsect(n)     =',(gfld%idsect(i),
     &              i=1,gfld%idsectlen)
          print *, 'gfld%locallen      =',gfld%locallen   
          print *, 'gfld%local(n)      =',(gfld%local(i),
     &              i=1,gfld%locallen)
          print *, 'gfld%ifldnum       =',gfld%ifldnum    
          print *, 'gfld%griddef       =',gfld%griddef    
          print *, 'gfld%ngrdpts       =',gfld%ngrdpts    
          print *, 'gfld%numoct_opt    =',gfld%numoct_opt 
          print *, 'gfld%interp_opt    =',gfld%interp_opt 
          print *, 'gfld%igdtnum       =',gfld%igdtnum    
          print *, 'gfld%igdlen        =',gfld%igdtlen    
          print *, 'gfld%igdtmpl(n)    =',(gfld%igdtmpl(i),
     &              i=1,gfld%igdtlen)
          print *, 'gfld%num_opt       =',gfld%num_opt
          print *, 'gfld%list_opt(n)   =',(gfld%list_opt(i),
     &              i=1,gfld%num_opt)
          print *, 'gfld%ipdtnum       =',gfld%ipdtnum
          print *, 'gfld%ipdlen        =',gfld%ipdtlen
          print *, 'gfld%ipdtmpl(n)    =',(gfld%ipdtmpl(i),
c    &              i=1,gfld%ipdtlen)
     &              i=1,36)
          print *, 'gfld%num_coord     =',gfld%num_coord
          print *, 'gfld%coord_list(n) =',(gfld%coord_list(i),
     &              i=1,gfld%num_coord)
          print *, 'gfld%ndpts         =',gfld%ndpts
          print *, 'gfld%idrtnum       =',gfld%idrtnum
          print *, 'gfld%idrtlen       =',gfld%idrtlen
          print *, 'gfld%idrtmpl(n)    =',(gfld%idrtmpl(i),
     &              i=1,gfld%idrtlen)
          print *, 'gfld%unpacked      =',gfld%unpacked
          print *, 'gfld%expanded      =',gfld%expanded
          print *, 'gfld%ibmap         =',gfld%ibmap   
         icount=icount+1
         call gf_free(gfld)

      enddo

      if (allocated(cgrib)) deallocate(cgrib)

      return
      end

