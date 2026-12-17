'open spr.ctl'
'open avg.ctl'

'run rgbset.gs'
'set display color white'
'clear'

'set strsiz 0.14'
'set string 1 tl 6'
'set dfile 1'
'set map 15 3 2'
'set vpage 0.0 10.0 0.0 8.0'
'set grads off'
'set gxout shaded'
'set ccols 0 0 21 22 23 24 25 26 27 28 29'
*'set clevs 0.0 0.5 1 2 4 6 8 10 15 20'
*'set clevs 0.0 0.25 0.5 0.75 1 1.25 1.5 2 2.5 5'
'set clevs 0.0 0.5 1 2 3 4 6 8 10 15'
'set cint 1'
'd apcpsfc.1'
'set gxout contour'
'd apcpsfc.2'
'run cbarn.gs'
'draw title EAGLE Ens 6 Hourly Precipitation\ Avg (contours) Spread (colors) ini CDATE fcst fhr hr '
'gxprint apcp_interval.png x1100 y850'
'c'

quit

