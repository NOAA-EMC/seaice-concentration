#!/bin/bash

#Parameters have been set up by J job
#Robert Grumbine
# 9 Oct 2025

# Note that the analysis job can run without any contents in the output from this.
# That is what the 'touch' at the end is ensuring.

# J job sets comout based on cycle, = COMOUTbase.$day for 00, 06, 12 cycles
#                                   = COMOUTbase.$daym1 for 18z cycle
#
#

# Environment to run: COMOUT, DCOMROOT, PDY, PDYm1, PDYm2
#                     USHseaice_analysis
set -x

echo zzz entered exseaice_viirs

#export PYTHONPATH=$PYTHONPATH:$PACKAGEROOT/seaice_analysis.v4.5.1/sorc/mmablib/py
#if [ ! -d $PACKAGEROOT/seaice_analysis.v4.5.1/sorc/mmablib/py ] ; then
if [ ! -d $HOMEseaice_analysis/sorc/mmablib/py ] ; then
  echo could not find mmablib/py
  exit 1
fi
export PYTHONPATH=$PYTHONPATH:$HOMEseaice_analysis/sorc/mmablib/py
echo zzz prepared python

day=$PDY
if [ $cyc == '00' ] ; then
  hours='21 22 23 00 01 02'
# hours='10 09 08 07 06 05'
elif [ $cyc == '06' ] ; then
  hours='03 04 05 06 07 08 09 10'
# hours='03 04 05 06 07 08'
# hours='16 15 14 13 12 11'
elif [ $cyc == '12' ] ; then
  hours='09 10 11 12 13 14'
# hours='22 21 20 19 18 17'
elif [ $cyc == '18' ] ; then
  hours='15 16 17 18 19 20'
# day=$PDYm1
# hours='04 03 02 01 00' #handle 23 separately, PDYm2
else
  err_exit exseaice_viirs: illegal cycle $cyc, exiting
#  exit 1
fi


echo zzzzz working on viirs $PDY cycle=$cyc
for inst in j01 npp n21
do
  for hh in $hours
  do
     day=$PDY
     if [[ $hh == '21' || $hh == '22' || $hh == '23' ]]; then
       echo set day=$PDYm1 for hh=$hh cyc=$cyc
       day=$PDYm1
     fi

     echo " $USHseaice_analysis/seaice_viirs.sh ${day} ${hh} ${inst} " >> poe.viirs

#    $USHseaice_analysis/composite.py \
#    $DCOMROOT/$day/wgrdbul/IST/JRR-IceConcentration*_${inst}_s${day}${hh}*.nc \
#    > viirs.$inst.$cyc.${day}$hh 
#    # Handle no file case 
#    if [ ! -f viirs.$inst.$cyc.${day}$hh ] ; then
#      touch viirs.$inst.$cyc.${day}$hh
#    fi
  done
done

# special case for 23z
#if [ $cyc == '18' ] ; then
# day=$PDYm1
# hours='23'
# for inst in j01 npp n21
# do
#   for hh in $hours
#   do
#     echo " $USHseaice_analysis/seaice_viirs.sh ${day} ${hh} ${inst} " >> poe.viirs

#      $USHseaice_analysis/composite.py \
#      $DCOMROOT/$day/wgrdbul/IST/JRR-IceConcentration*_${inst}_s${day}${hh}*.nc \
#      > viirs.$inst.$cyc.${day}$hh 
#      # Handle no file case 
#      if [ ! -f viirs.$inst.$cyc.${day}$hh ] ; then
#        touch viirs.$inst.$cyc.${day}$hh
#      fi
#   done
# done
#fi

#From Simon Hsio 8 April 2026
chmod 775 poe.viirs
ntask=`cat poe.viirs |wc -l`;
mpiexec -n $ntask -ppn $ntask --cpu-bind verbose,core cfp ./poe.viirs
export err=$?; err_chk

#mv viirs.*.$cyc.*?? $COMOUT
