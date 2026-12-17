grib2ctl=/u/$LOGNAME/xbin/grib2ctl
g2ctl=/u/$LOGNAME/xbin/g2ctl
GXGIF=/u/$LOGNAME/xbin/gxgif


outmodel=gefs

COM=/lfs/h1/ops/prod/com/naefs/v7.0

#CDATE=2025091500

hourlist="000 006 012 018 024 030 036 042 048 054 060 066 072 \
          078 084 090 096 102 108 114 120 126 132 138 144 150 \
          156 162 168 174 180 186 192 198 204 210 216 222 228 \
          234 240 246 252 258 264 270 276 282 288 294 300 306 \
          312 318 324 330 336 342 348 354 360 366 372 378 384"

hourlist="024 048 120 240 "
#hourlist="024"

ndays=1 
iday=1


DATA=/lfs/h2/emc/ptmp/$LOGNAME/plot       
mkdir -p $DATA/plot_${outmodel}_$CDATE
cd $DATA/plot_${outmodel}_$CDATE
rm *
cp /lfs/h2/emc/vpppg/noscrub/bo.cui/hgefs.v1.0.0/grads/*gs .

problist="avg 10pt 50pt 90pt mode"
#problist="avg"

#while [ $iday -le $ndays ]; do
  export PDY=`echo $CDATE | cut -c1-8`
  export cyc=`echo $CDATE | cut -c9-10`
  export MMDD=`echo $CDATE | cut -c5-8`
  echo " day " $PDY$cyc

for prob in $problist; do
  for nfhrs in $hourlist; do
      rm *.gr *ctl

      infile=ge${prob}.t${cyc}z.pgrb2s.0p25.f$nfhrs                        
      cp $COM/${outmodel}.$PDY/${cyc}/atmos/pgrb2sp25/$infile .
      $g2ctl -verf $infile  > avg.ctl
      /u/$LOGNAME/xbin/gribmap -i avg.ctl

      infile=gespr.t${cyc}z.pgrb2s.0p25.f$nfhrs                        
      cp $COM/${outmodel}.$PDY/${cyc}/atmos/pgrb2sp25/$infile .
      $g2ctl -verf $infile  > spr.ctl
      /u/$LOGNAME/xbin/gribmap -i spr.ctl

      rm grads.gs
      sed -e "s/PDY/$PDY/" \
        -e "s/cyc/$cyc/" \
        -e "s/CDATE/$CDATE/" \
        -e "s/fhr/$nfhrs/" \
        -e "s/MMDD/$MMDD/" \
        ${outmodel}.gs  >grads.gs
#      grads -bcl "grads.gs"

#      mv t2m_me.png            ${outmodel}_t2m.f${nfhrs}.png
#      mv u10m_me.png           ${outmodel}_u10m.f${nfhrs}.png
#      mv v10m_me.png           ${outmodel}_v10m.f${nfhrs}.png
#      mv apcp_interval.png     ${outmodel}_apcp_6hourly.f${nfhrs}.png
#      mv spfh_500mb.png        ${outmodel}_spfh500.f${nfhrs}.png

  done

  for nfhrs in $hourlist; do
      rm *.gr *ctl

      infile=ge${prob}.t${cyc}z.pgrb2a.0p50_bcf$nfhrs                        
      cp $COM/${outmodel}.$PDY/${cyc}/pgrb2ap5_bc/$infile .
      $g2ctl -verf $infile  > avg.ctl
      /u/$LOGNAME/xbin/gribmap -i avg.ctl

      infile=gespr.t${cyc}z.pgrb2a.0p50_bcf$nfhrs                        
      cp $COM/${outmodel}.$PDY/${cyc}/pgrb2ap5_bc/$infile .
      $g2ctl -verf $infile  > spr.ctl
      /u/$LOGNAME/xbin/gribmap -i spr.ctl

      rm grads.gs
      sed -e "s/PDY/$PDY/" \
        -e "s/cyc/$cyc/" \
        -e "s/CDATE/$CDATE/" \
        -e "s/fhr/$nfhrs/" \
        -e "s/MMDD/$MMDD/" \
        -e "s/prob/$prob/" \
        ${outmodel}bc.gs  >grads.gs
       grads -bcl "grads.gs"

       mv z500_me.png     ${outmodel}bc_${prob}_z500.f${nfhrs}.png
       mv z250_me.png     ${outmodel}bc_${prob}_z250.f${nfhrs}.png
       mv t850_me.png     ${outmodel}bc_${prob}_t850.f${nfhrs}.png
       mv t2m_me.png      ${outmodel}bc_${prob}_t2m.f${nfhrs}.png
       mv u10m_me.png     ${outmodel}bc_${prob}_u10m.f${nfhrs}.png
       mv v10m_me.png     ${outmodel}bc_${prob}_v10m.f${nfhrs}.png

  done

  rm t2m_me.png    u10m_me.png   v10m_me.png apcp_interval.png

done

# iday=`expr $iday + 1`
# CDATE=`$NDATE +24 $CDATE`

#done

dir_main=/home/people/emc/www/htdocs/gmb/wx20cb/hgefs               
dir_new=${outmodel}bc_prob.$CDATE  

ssh -l bocui emcrzdm "mkdir ${dir_main}/${dir_new}"
ssh -l bocui emcrzdm "cp ${dir_main}/al* ${dir_main}/${dir_new}"
ssh -l bocui emcrzdm "cp ${dir_main}/in* ${dir_main}/${dir_new}"
ssh -l bocui emcrzdm "cp ${dir_main}/gefsbc_prob.html ${dir_main}/${dir_new}"
ssh -l bocui emcrzdm "echo $dir_new > ${dir_main}/dir_new.txt"
ssh -l bocui emcrzdm "cat ${dir_main}/dir_new.txt >> ${dir_main}/allow.cfg"
scp *.png      bocui@emcrzdm:${dir_main}/$dir_new

