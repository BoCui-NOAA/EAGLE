       subroutine printinfr(gfld,ivar)

c SUBPROGRAM:    printinfr         
c
c PRGMMR: Bo Cui         DATE: 2013-06-11
c
c USAGE:   print grib2 data information
c
c INPUT:  gfld,ivar 

       use grib_mod
       use params

       type(gribfield) :: gfld

       integer,dimension(200) :: jids,jpdt,jgdt,ipdt,igdt
       integer :: currlen=0
       logical :: unpack=.true.

       kf=gfld%ngrdpts

       fldmin=gfld%fld(1)

       do j=2,kf               
         if (gfld%fld(j).gt.fldmax) fldmax=gfld%fld(j)
         if (gfld%fld(j).lt.fldmin) fldmin=gfld%fld(j)
       enddo

c print out

       write(6,887) 
       write(6,888) ivar,(gfld%ipdtmpl(i),i=1,2),gfld%ipdtmpl(10),
     1           gfld%ipdtmpl(11),gfld%ipdtmpl(12),
     2           (gfld%idsect(i),i=6,9),
     2           gfld%ipdtmpl(9),(gfld%ipdtmpl(i),i=16,17),
     3           kf,fldmax,fldmin,gfld%fld(8601)


       write(6,*) 

887     format(' REC PD1 PD2 PD10 PD11  PD12  YEAR MN DY HR FHR ',
     &        'E16 E17   LEN      MAX      MIN      EXAMPLE')
888     format(5i4,i8,i7,4i3,2i4,i8,3f11.2)

        return
        end
