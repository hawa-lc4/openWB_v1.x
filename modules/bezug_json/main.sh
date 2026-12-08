#!/bin/bash
OPENWBBASEDIR=$(cd "$(dirname "$0")/../../" && pwd)
RAMDISKDIR="${OPENWBBASEDIR}/ramdisk"
# DMOD="EVU"  # requieres changes in helperFunctions.sh to work properly
DMOD="MAIN"

if [ ${DMOD} == "MAIN" ]; then
	MYLOGFILE="${RAMDISKDIR}/openWB.log"
else
	MYLOGFILE="${RAMDISKDIR}/evu.log"
fi

openwbDebugLog ${DMOD} 2 "EVU URL: ${bezugjsonurl}"
openwbDebugLog ${DMOD} 2 "Filter Watt : ${bezugjsonwatt}"
openwbDebugLog ${DMOD} 2 "Filter Bezug: ${bezugjsonkwh}"
openwbDebugLog ${DMOD} 2 "Filter Einsp: ${einspeisungjsonkwh}"
openwbDebugLog ${DMOD} 2 "Filter L1 Watt: ${bezugjsonl1watt}"
openwbDebugLog ${DMOD} 2 "Filter L2 Watt: ${bezugjsonl2watt}"
openwbDebugLog ${DMOD} 2 "Filter L3 Watt: ${bezugjsonl3watt}"
openwbDebugLog ${DMOD} 2 "Filter L1 Volt: ${bezugjsonl1voltage}"
openwbDebugLog ${DMOD} 2 "Filter L2 Volt: ${bezugjsonl2voltage}"
openwbDebugLog ${DMOD} 2 "Filter L3 Volt: ${bezugjsonl3voltage}"

bash "$OPENWBBASEDIR/packages/legacy_run.sh" "modules.devices.json.device" "counter" "${bezugjsonurl}" "${bezugjsonwatt}" "${bezugjsonkwh}" "${einspeisungjsonkwh}" "${bezugjsonl1watt}" "${bezugjsonl2watt}" "${bezugjsonl3watt}" "${bezugjsonl1voltage}" "${bezugjsonl2voltage}" "${bezugjsonl3voltage}" >>"$MYLOGFILE" 2>&1
ret=$?

openwbDebugLog ${DMOD} 2 "RET: ${ret}"

cat "${RAMDISKDIR}/wattbezug"
