#!/system/bin/sh
# sumu lock v2 (2026-12-17): + skip when call incoming/active
S=$1
E=$2
LOG=/data/local/tmp/sumu_lock.log
PIDF=/data/local/tmp/sumu_lock.pid
if [ -f $PIDF ]; then kill $(cat $PIDF) 2>/dev/null; fi
echo $$ > $PIDF
echo "$(date '+%F %T') armed v2 start=$(date -d @$S '+%F %T') end=$(date -d @$E '+%F %T')" >> $LOG
now=$(date +%s)
if [ $now -lt $S ]; then sleep $((S-now)); fi
echo "$(date '+%F %T') engaged" >> $LOG
while :; do
  now=$(date +%s)
  [ $now -ge $E ] && break
  st=$(dumpsys power | /system/bin/grep -m1 mWakefulness | cut -d= -f2)
  if [ "$st" = "Awake" ]; then
    cs=$(dumpsys telephony.registry | /system/bin/grep -m1 'mCallState=' | tr -dc '0-9')
    if [ -z "$cs" ]; then cs=0; fi
    if [ "$cs" = "0" ]; then
      top=$(dumpsys activity activities 2>/dev/null | /system/bin/grep -m1 mResumedActivity)
      case "$top" in
        *InCall*|*Dialer*|*Dialtacts*) ;;
        *) input keyevent 26 ;;
      esac
    fi
  fi
  sleep 2
done
echo "$(date '+%F %T') done" >> $LOG
