*'open spr.ctl'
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
*'set gxout shaded'
*'set ccols  0 0 49 48 47 46 45 44 43 42 41 21 22 23 24 25 26 27 28 29'
*'set clevs  0.0 0.25 0.5 0.75 1 1.25 1.5 1.75 2 2.25 2.5 2.75 3 3.5 4 5 6 7 8'
'set z 5'
'd spfhprs'
*'set gxout contour'
*'d tmp2m.2'
*'run cbarn.gs'
'draw title AIGEFS SPFH 500mb ' 
'gxprint spfh.png x1100 y850'
'c'

quit

