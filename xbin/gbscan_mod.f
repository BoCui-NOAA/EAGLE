      program gbescn
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
C                                                                            C
C     USAGE: READ OR SCAN ENSEMBLE GRIB FORMAT EXTENSION                     C
C     CODE : F77 on IBMSP --- Yuejian Zhu (05/10/99)                         C
C                                                                            C
C     INPUT: unblocked GRIB FORMAT PRESSURE FILE                             C
C                                                                            C
C     OUTPUT: NONE ( ONLY MESSAGE )                                          C
C                                                                            C
C     Arguments:                                                             C
C               1. cpgb ( pgb file input )                                   C
C               2. cpgi ( pgb index file input )                             C
C                                                                            C
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
c--------+----------+----------+----------+----------+----------+----------+--
      parameter(mdata=739267)
      dimension kpds(25),kgds(22),kens(5),jpds(25),jgds(22),jens(5)
      dimension glb(1073,689,17),data(mdata)               
      dimension iens2(17),iens3(17)
      character*80 cpgb,cpgi    
      logical*1   lb(mdata)
      namelist /namin/ cpgb,cpgi
c
      read (5,namin)
      lpgb=len_trim(cpgb)
      lpgi=len_trim(cpgi)
      print *, 'PGB=',cpgb(1:lpgb),' INDEX=',cpgi(1:lpgi)   
      call baopenr(11,cpgb(1:lpgb),iretb)
      call baopenr(21,cpgi(1:lpgi),ireti)
c
      icnt    = 0
      jj      = 0
  100 continue
      jpds    = -1
      jgds    = -1
      jens    = -1
      call getgbe(11,21,mdata,jj,jpds,jgds,jens,
     .           kf,k,kpds,kgds,kens,lb,data,iret)
c     print *, kpds,kens,iret
      jj = k
      if(iret.eq.0) then
c      if (kpds(5).eq.59) then
c       write(*,777) (data(ij),ij=1,10512)
c       write(*,778) (lb(ij),ij=1,10512)
c      endif
        call grange(kf,lb,data,dmin,dmax)
       if (icnt.eq.0) then
        write(*,886)
        icnt=1
       endif
c--------+----------+----------+----------+----------+----------+----------+--
c      write(*,888) k,(kpds(i),i=5,11),kpds(14),kpds(15),kpds(16),
c    .               (kens(i),i=2,4),kf,
c    .               kf,
c    .               dmax,dmin,data(29999)
       write(*,888) k,(kgds(i),i=1,18)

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
  777 format(10f8.7)
  778 format(10(3x,a))
  886 format('  Irec  pd5 pd6 pd7 pd8 pd9 p10 p11 p14 p15 p16',
     .       ' en2 en3 en4  ndata  Maximun    Minimum  data29999')
c 888 format (i4,2x,18i4,i8,3f10.2)
  888 format (i4,2x,18i7)
  991 print *, ' there is a problem to open pgb file !!! '
      stop   
  992 print *, ' idate =',idate,' is not acceptable, please check!!!'
      stop  
  993 print *, ' level =',ilev,' is not acceptable, please check!!!'
      stop    
      end

      subroutine grange(n,ld,d,dmin,dmax)
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
C                                                                    C
C     USAGE: DETERMINE THE MAXIMUM AND MINIMUM VALUES OF ARRAY       C
C     CODE : F77 on IBMSP --- Yuejian Zhu (05/10/99)                 C
C                                                                    C
C     INPUT: one dimension array d and ld                            C
C                                                                    C
C     OUTPUT:maximum and minimum values                              C
C                                                                    C
C     Arguments:                                                     C
C               1. n ( int number of dimension of d and ld )         C
C               2. ld ( logical array of dimension n )               C
C               3. d  ( real array of dimension n )                  C
C                                                                    C
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
      logical   ld
      dimension ld(n),d(n)
      dmin=  1.e40
      dmax= -1.e40
      do i=1,n
c      if(ld(i)) then
        dmin=min(dmin,d(i))
        dmax=max(dmax,d(i))
c      endif
      enddo
      return
      end

