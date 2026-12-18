      program gbescn
!CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
!                                                                            C
!     USAGE: READ OR SCAN ENSEMBLE GRIB FORMAT EXTENSION                     C
!     CODE : F77 on IBMSP --- Yuejian Zhu (05/10/99)                         C
!                                                                            C
!     INPUT: unblocked GRIB FORMAT PRESSURE FILE                             C
!                                                                            C
!     OUTPUT: NONE ( ONLY MESSAGE )                                          C
!                                                                            C
!     Arguments:                                                             C
!               1. cpgb ( pgb file input )                                   C
!               2. cpgi ( pgb index file input )                             C
!                                                                            C
!CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
!--------+----------+----------+----------+----------+----------+----------+--
!     parameter(mdata=739267)
!     parameter(mdata=65160)
      parameter(mdata=1200000)
!     dimension kpds(25),kgds(22),kens(5),jpds(25),jgds(22),jens(5)
      dimension kpds(200),kgds(200),kens(5),jpds(200),jgds(200),jens(5)
      dimension data(mdata)               
      dimension iens2(17),iens3(17)
      character*120 cpgb,cpgi    
      logical*1   lb(mdata)
      namelist /namin/ cpgb,cpgi
!
      read (5,namin)
      lpgb=len_trim(cpgb)
      lpgi=len_trim(cpgi)
      print *, 'PGB=',cpgb(1:lpgb),' INDEX=',cpgi(1:lpgi)   
      call baopenr(11,cpgb(1:lpgb),iretb)
!     call baopenr(21,cpgi(1:lpgi),ireti)
!
      icnt    = 0
      jj      = 0
  100 continue
      jpds    = -1
      jgds    = -1
      jens    = -1
      kpds    = -1
      kgds    = -1
      kens    = -1
!     call getgbe(11,21,mdata,jj,jpds,jgds,jens,
      call getgbe(11,0,mdata,jj,jpds,jgds,jens,kf,k,kpds,kgds,kens,lb,data,iret)
!     call getgb(11,0,mdata,jj,jpds,jgds,
!    .           kf,k,kpds,kgds,lb,data,iret)
      jj = k
      if(iret.eq.0) then
        call grange(kf,lb,data,dmin,dmax)
       if (icnt.eq.0) then
        write(*,886)
        icnt=1
       endif
!      write(*,*) kpds(22)
!      write(*,888) k,(kpds(i),i=5,11),kpds(13),kpds(14),kpds(15),kpds(16),(kens(i),i=2,5),kf,dmax,dmin,data(8601)
       write(*,888) k,(kpds(i),i=5,11),kpds(14),kpds(15),kpds(16),(kens(i),i=2,4),kf,dmax,dmin,data(8601)
      else if (iret.eq.99) then
        goto 881
      else
        goto 991
      endif
      goto 100
  881 continue
      call baclose(11,iret)
      call baclose(21,iret)
      stop  
  778 format(10(3x,a))
  887 format(10i7)
! 886 format('  Irec  pd5 pd6 pd7 pd8 pd9 p10 p11 p13 p14 p15 p16 en2 en3 en4 en5  ndata  Maximun    Minimum   Sample')
! 888 format (i4,2x,11i4,4i4,i8,3f10.2)
  886 format(' REC  PD5 PD6 PD7 YEAR MN  DY  HR  F1  F2  FU  ',  &
             'E2  E3  E4   LEN      MAX        MIN       Sample ')
  888 format(3i4,i5,7i4,3i4,i8,3f11.2)
  991 print *, ' there is a problem to open pgb file !!! '
      stop   
  992 print *, ' idate =',idate,' is not acceptable, please check!!!'
      stop  
  993 print *, ' level =',ilev,' is not acceptable, please check!!!'
      stop    
      end

      subroutine grange(n,ld,d,dmin,dmax)
!CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
!                                                                    C
!     USAGE: DETERMINE THE MAXIMUM AND MINIMUM VALUES OF ARRAY       C
!     CODE : F77 on IBMSP --- Yuejian Zhu (05/10/99)                 C
!                                                                    C
!     INPUT: one dimension array d and ld                            C
!                                                                    C
!     OUTPUT:maximum and minimum values                              C
!                                                                    C
!     Arguments:                                                     C
!               1. n ( int number of dimension of d and ld )         C
!               2. ld ( logical array of dimension n )               C
!               3. d  ( real array of dimension n )                  C
!                                                                    C
!CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
      logical*1   ld
      dimension ld(n),d(n)
      dmin=  1.e30
      dmax= -1.e30
      icnt=0
      do i=1,n
       if(ld(i)) then
        dmin=min(dmin,d(i))
        dmax=max(dmax,d(i))
       endif
      enddo
      return
      end

