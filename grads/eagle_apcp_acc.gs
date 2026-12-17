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
'set clevs 0.0 2 4 6 8 10 15 20 25 30'
'd apcpsfc.1'
'set gxout contour'
'd apcpsfc.2'
'run cbarn.gs'
'draw title AIGEFS Accumulated Precipitation\ Avg (contours) Spread (colors) ini CDATE fcst fhr hr '                          
'gxprint apcp_acc.png x1100 y850'
'c'

quit

