#!/bin/bash
# this script is called from loadvars.sh @592

source /home/pi/openwb1-venv/bin/activate

rekwh='^[-+]?[0-9]+\.?[0-9]*$'
stb=$(</var/www/html/openWB/ramdisk/llstandby)
nbl=$(</var/www/html/openWB/ramdisk/lp1enabled)

if (( $nbl == 1 )); then
  python /var/www/html/openWB/runs/leds.py aus3
else
  python /var/www/html/openWB/runs/leds.py an3
fi

if (( $stb >= 4 )); then
  exit 4
fi

output=$(python3 /var/www/html/openWB/modules/wbeclp1/readwbec.py $wbeclp1ip $wbeclp1port $wbeclp1mbid)

if [ -z "${output}" ]; then
  stb=$((stb + 1))
  echo "$stb" > /var/www/html/openWB/ramdisk/llstandby
  python /var/www/html/openWB/runs/leds.py aus
  exit 2
fi
echo 0 > /var/www/html/openWB/ramdisk/llstandby

n=0
while read -r line; do
  if (( $n == 0 )); then
    case "$line" in
      4 | 5)
        echo 1 > /var/www/html/openWB/ramdisk/plugstat
        echo 0 > /var/www/html/openWB/ramdisk/chargestat
        python /var/www/html/openWB/runs/leds.py an1
        python /var/www/html/openWB/runs/leds.py aus2
        ;;
      6)
        echo 1 > /var/www/html/openWB/ramdisk/plugstat
        echo 1 > /var/www/html/openWB/ramdisk/chargestat
        python /var/www/html/openWB/runs/leds.py an1
        python /var/www/html/openWB/runs/leds.py aus2
        ;;
      7)
        echo 1 > /var/www/html/openWB/ramdisk/plugstat
        echo 1 > /var/www/html/openWB/ramdisk/chargestat
        python /var/www/html/openWB/runs/leds.py aus1
        python /var/www/html/openWB/runs/leds.py an2
        ;;
      *)
        echo 0 > /var/www/html/openWB/ramdisk/plugstat
        echo 0 > /var/www/html/openWB/ramdisk/chargestat
        python /var/www/html/openWB/runs/leds.py aus12
        ;;
    esac
  fi
  if (( $n == 1 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/lla1
  fi
  if (( $n == 2 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/lla2
  fi
  if (( $n == 3 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/lla3
  fi
  if (( $n == 4 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/llv1
  fi
  if (( $n == 5 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/llv2
  fi
  if (( $n == 6 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/llv3
  fi
  if (( $n == 7 )); then
    echo "$line" > /var/www/html/openWB/ramdisk/llaktuell
  fi
  if (( $n == 8 )); then
    llkwhs1=$(echo "$line")
    if [[ $llkwhs1 =~ $rekwh ]]; then
      echo $llkwhs1 > /var/www/html/openWB/ramdisk/llkwh
    fi
  fi

  n=$((n + 1))
done <<< "$output"
