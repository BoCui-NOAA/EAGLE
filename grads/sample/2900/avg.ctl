dset ^m030_aigefs.t00z.pres.f024.grib2
index ^m030_aigefs.t00z.pres.f024.grib2.idx
undef 9.999E+20
title m030_aigefs.t00z.pres.f024.grib2
* produced by g2ctl v0.0.4q
* command line options: -verf m030_aigefs.t00z.pres.f024.grib2
* griddef=1:0:(1440 x 721):grid_template=0:winds(N/S): lat-lon grid:(1440 x 721) units 1e-06 input WE:NS output WE:SN res 48 lat 90.000000 to -90.000000 by 0.250000 lon 0.000000 to 359.750000 by 0.250000 #points=1038240:winds(N/S)

dtype grib2
ydef 721 linear -90.000000 0.25
xdef 1440 linear 0.000000 0.250000
tdef 1 linear 00Z30sep2025 1mo
* PROFILE hPa
zdef 13 levels 100000 92500 85000 70000 60000 50000 40000 30000 25000 20000 15000 10000 5000
options pascals
vars 6
HGTprs    13,100  0,3,5 ** (1000 925 850 700 600.. 250 200 150 100 50) Geopotential Height [gpm]
SPFHprs    13,100  0,1,0 ** (1000 925 850 700 600.. 250 200 150 100 50) Specific Humidity [kg/kg]
TMPprs    13,100  0,0,0 ** (1000 925 850 700 600.. 250 200 150 100 50) Temperature [K]
UGRDprs    13,100  0,2,2 ** (1000 925 850 700 600.. 250 200 150 100 50) U-Component of Wind [m/s]
VGRDprs    13,100  0,2,3 ** (1000 925 850 700 600.. 250 200 150 100 50) V-Component of Wind [m/s]
VVELprs    13,100  0,2,8 ** (1000 925 850 700 600.. 250 200 150 100 50) Vertical Velocity (Pressure) [Pa/s]
ENDVARS
EDEF 1
e1 1  00Z30sep2025 3,30
ENDEDEF
