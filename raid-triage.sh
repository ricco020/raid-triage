#!/usr/bin/env bash
# raid-triage.sh: READ-ONLY triage of Linux mdadm RAID members before any recovery attempt.
# It never writes to a disk, never assembles, never runs --force. Run as root.
# Usage: sudo ./raid-triage.sh /dev/sdb1 /dev/sdc1 /dev/sdd1
set -u
[ $# -ge 1 ] || { echo "usage: $0 <member> [member...]"; exit 1; }
command -v mdadm >/dev/null || { echo "mdadm not found"; exit 1; }
printf "%-12s %-8s %-10s %-22s %-14s %s\n" MEMBER LEVEL STATE EVENTS UPDATE_TIME ARRAY_UUID
for d in "$@"; do
  out=$(mdadm --examine "$d" 2>&1) || { printf "%-12s no md superblock\n" "$d"; continue; }
  lvl=$(awk -F': ' '/Raid Level/{print $2}' <<<"$out")
  st=$(awk -F': ' '/^ *State/{print $2; exit}' <<<"$out")
  ev=$(awk -F': ' '/Events/{print $2}' <<<"$out")
  ut=$(awk -F': ' '/Update Time/{print $2}' <<<"$out" | awk '{print $2,$3,$4}')
  uu=$(awk -F': ' '/Array UUID/{print $2}' <<<"$out")
  printf "%-12s %-8s %-10s %-22s %-14s %s\n" "$d" "${lvl:-?}" "${st:-?}" "${ev:-?}" "${ut:-?}" "${uu:-?}"
  smartctl -H -A "$d" 2>/dev/null | awk '/Reallocated_Sector|Current_Pending|Offline_Uncorrectable|overall-health/{print "   smart: "$0}'
done
echo
echo "Reading the table:"
echo " - Members whose Events counters differ by a few units are usually safe to assemble read-only."
echo " - A member with a much lower Events value or an old Update Time dropped out first: it holds stale data."
echo " - Any Current_Pending or Offline_Uncorrectable above 0: image that disk with ddrescue BEFORE touching the array."
echo "Next step: clone every member (ddrescue), work only on the images."
echo "Full procedure: https://www.save-my-disk.com/en/blog/raid-data-recovery"
