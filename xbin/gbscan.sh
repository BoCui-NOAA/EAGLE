
if [[ $# != 1 ]];then
  echo "Usage: $0 need pgb file input "
  exit 8
fi

gbescn=$HOME/xbin/gbscan 
WINDEX=/nwprod/util/exec/grbindex
TMPINDEX=$PTMP/$LOGNAME/tmpindex

if [ -s $TMPINDEX ]; then
   rm $TMPINDEX
fi

export gbescn WINDEX
$WINDEX $1 $TMPINDEX                 

echo "&namin"       >$PTMP/$LOGNAME/input
echo " cpgb='$1',cpgi='$TMPINDEX'"  >>$PTMP/$LOGNAME/input
echo "/"        >>$PTMP/$LOGNAME/input

#cat input

$gbescn <$PTMP/$LOGNAME/input                          
