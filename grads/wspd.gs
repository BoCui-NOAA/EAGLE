* wind_spread_plot.gs
* Plots wind spread (shaded), wind speed (contours), and wind vectors (arrows)
'reinit'

* 1. Open the data files
* File 1: Contains u, v, and spd (wind speed)
'open wind_data.ctl'
* File 2: Contains the spread of the wind speed
'open spread_data.ctl'

* 2. Set up the graphics environment
'set display color white'
'c'

* Optional: Set specific domain, level, or time step
* 'set lon -120 -70'
* 'set lat 20 50'
* 'set lev 850'
* 'set t 1'
* Ensure mapping is aligned if grids are different (usually GrADS handles this if domains match)

* 3. Plot the Wind Speed Spread (Shaded background from File 2)
'set gxout shaded'
* Optional: define color intervals for the spread
* 'set clevs 1 2 3 4 5'
'd spread.2'

* Display the color bar for the shaded spread data
'run cbarn'

* 4. Plot the Wind Speed (Contours from File 1)
'set gxout contour'
* Set contour color to black (color 1) and make them slightly thicker (default is 3)
'set ccolor 1'
'set cthick 4'
* Optional: define contour intervals for wind speed
* 'set cint 5'
'd spd.1'

* 5. Plot the Wind Vectors (Overlaid arrows from File 1)
'set gxout vector'
'set ccolor 1'
* Optional: skip some grid points if arrows are too dense (e.g., skip every 2nd point)
* 'set skip 2 2'
'd u.1;v.1'

* 6. Add Titles and Labels
'draw title Wind Spread (Shaded), Speed (Contour), and Vectors'
'draw xlab Longitude'
'draw ylab Latitude'

* 7. Export the plot to an image file (PNG)
'printim wind_spread_plot.png x1024 y768 white'

'say Plot generation complete. Saved as wind_spread_plot.png'
