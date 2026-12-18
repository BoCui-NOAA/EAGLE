      program gb2scan
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C  
C MAIN PROGRAM:  gb2scan
C   PRGMMR: Gilbert        ORG: NP11        DATE: 2003-06-06
C
C PROGRAM HISTORY LOG:
C 2003-06-06  Gilbert
C 2007-02-27  Zhu      
C
C USAGE:
C   INPUT FILES:
C     UNIT 10  - Input GRIB file
C
C   SUBPROGRAMS CALLED: (LIST ALL CALLED FROM ANYWHERE IN CODES)
C     UNIQUE:    - gb2read                        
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
         !
         !   get filenames from last two arguments
         !
!        CALL GETARG(NARG-1,gfilein)
         CALL GETARG(NARG,gfilein)
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  Open input and output grib files
!
      IFL1=10
      NCGB=LEN_TRIM(gfilein)
      CALL BAOPENR(ifl1,gfilein(1:NCGB),IOS)
      if (IOS.NE.0) then
         call errmsg('gb2scan: cannot open input GRIB file '//
     &               gfilein(1:NCGB))
         call errexit(3)
      endif
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  convert grib file
!
         call gb2read(ifl1)
!
! - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
!  close grib files
!
      CALL BACLOSE(ifl1,IOS)

      stop
      end
      subroutine gb2read(ifl1)
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    gb2read
C   PRGMMR: Gilbert        ORG: W/NP11    DATE: 2003-06-11
C
C PROGRAM HISTORY LOG:
C 2003-06-11  Gilbert
C 2007-02-27  Zhu      
C
C USAGE:    CALL gb2read(ifl1)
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
!
      IFLI1=0
      jdisc=-1
      jids=-9999
      jpdt=-9999
      jgdt=-9999
      jpdtn=-1
      jgdtn=-1
!      
      icount=0
      jskp=0
      do 
          print *,' test'      
          print *,' jskp=',jskp      

         call getgb2(ifl1,ifli1,jskp,jdisc,jids,jpdtn,jpdt,jgdtn,jgdt,
     &               unpack,jskp,gfld,iret)
         if ( iret.ne.0) then
            if ( iret.eq.99 ) exit
            print *,' getgb2 error = ',iret
            cycle
            !call errexit(17)
         endif
         icount=icount+1
         !
         !  Ensure that cgrib array is large enough
         !

         newlen=4*gfld%ngrdpts
         if ( newlen.gt.currlen ) then
            if (allocated(cgrib)) deallocate(cgrib)
            allocate(cgrib(newlen),stat=is)
            currlen=newlen
         endif
         !
         !   Construct GDS
         !
         igds(1)=gfld%griddef
         igds(2)=gfld%ngrdpts
         igds(3)=gfld%numoct_opt
         igds(4)=gfld%interp_opt
         igds(5)=gfld%igdtnum
         if ( .NOT. associated(gfld%list_opt) ) 
     &              allocate(gfld%list_opt(1))
         call gdt2gds(igds,gfld%igdtmpl,gfld%num_opt,gfld%list_opt,
     &                kgds,igrid,iret)
         if (iret.ne.0) then
           print *,'cnv21: could not create gds'
           cycle
         endif
         !print *,' SAGT: NCEP GRID: ',igrid
         !
         !   Construct PDS
         !
         call makepds(gfld%discipline,gfld%idsect,gfld%ipdtnum,
     &                gfld%ipdtmpl,gfld%ibmap,gfld%idrtnum,
     &                gfld%idrtmpl,kpds,iret)
         if (iret.ne.0) then
           print *,'cnv21: could not create pds'
           cycle
         endif
         kpds(3)=igrid
         !
         !   Construct Ensemble info, if necessary
         !
         if ( (gfld%ipdtnum.ge.1.AND.gfld%ipdtnum.le.6).OR.
     &        (gfld%ipdtnum.ge.9.AND.gfld%ipdtnum.le.14) ) then
            call makepdsens(gfld%ipdtnum,gfld%ipdtmpl,kpds,kens,kprob,
     &                     xprob,kclust,kmembr,iret)
         endif
         !
         !   If not using bit-map, must assign dummy bit-map
         !
         if (gfld%ibmap.ne.0 .AND. gfld%ibmap.ne.254) then
            !gfld%bmap => dummy
            if ( (gfld%idrtnum.eq.2 .OR. gfld%idrtnum.eq.3) .AND.
     &            gfld%idrtmpl(7).ne.0 ) then       ! convert missings to bitmap
                allocate(gfld%bmap(gfld%ngrdpts))
                kpds(4)=ior(kpds(4),64)
                if ( gfld%idrtmpl(7).eq.1 ) then
                   call rdieee(gfld%idrtmpl(8),rmiss1,1)
                   do i=1,gfld%ngrdpts
                      if ( gfld%fld(i) .eq. rmiss1 ) then
                         gfld%bmap(i)=.false.
                      else
                         gfld%bmap(i)=.true.
                      endif
                   enddo
                endif
                if ( gfld%idrtmpl(7).eq.2 ) then
                   call rdieee(gfld%idrtmpl(8),rmiss1,1)
                   call rdieee(gfld%idrtmpl(9),rmiss2,1)
                   do i=1,gfld%ngrdpts
                      if ( gfld%fld(i).eq.rmiss1 .OR. 
     &                     gfld%fld(i).eq.rmiss2) then
                         gfld%bmap(i)=.false.
                      else
                         gfld%bmap(i)=.true.
                      endif
                   enddo
                endif
            endif
         endif
         !
         !   Pack and write GRIB 1 field
         !
         ibs=gfld%idrtmpl(2)
         !print *,'SAGT:before putgbexn'
         if ( .NOT. associated(gfld%bmap) ) allocate(gfld%bmap(1))
         imug=0
! print out
       kf=gfld%ngrdpts
       dmin=gfld%fld(1)
       dmax=gfld%fld(1)
       do j=2,kf
         if (gfld%fld(j).gt.dmax) dmax=gfld%fld(j) 
         if (gfld%fld(j).lt.dmin) dmin=gfld%fld(j) 
       enddo
!      call grange(kf,lb,gfld%fld,dmin,dmax)
!      call grange(kf,gfld%bmap,gfld%fld,dmin,dmax)
!--------+----------+----------+----------+----------+----------+----------+--
       if (icnt.ne.1) then
       write(*,887) 
       icnt=1
       endif
       write(*,888) jskp,(kpds(i),i=5,11),kpds(14),kpds(15),kpds(16),
     &               (kens(i),i=2,4),kf,
     &               dmax,dmin,gfld%fld(8601)

  887 format(' REC  PD5 PD6 PD7 YEAR MN  DY  HR  F1  F2  FU  ', 
     &       'E2  E3  E4   LEN      MAX        MIN       Sample ')
  888 format(3i4,i5,7i4,3i4,i8,3f11.2)


!        call putgbexn(ifl2,gfld%ngrdpts,kpds,kgds,kens,kprob,
!    &                 xprob,kclust,kmembr,ibs,imug,gfld%bmap,
!    &                 gfld%fld,iret)
         !print *,'SAGT:after putgbexn'
!        if ( iret.ne.0) then
!           print *,' putgbexn error = ',iret
!           cycle
            !call errexit(17)
!        endif

         call gf_free(gfld)

      enddo

      if (allocated(cgrib)) deallocate(cgrib)

      return
      end

