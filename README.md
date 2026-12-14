# raid-triage

A read-only shell script that summarises the state of Linux mdadm RAID members (level, state, event counter, last update time, SMART warning counters) so you can decide what to clone first, before any rebuild or forced assemble.

It never writes to a disk and never assembles an array.

```
sudo ./raid-triage.sh /dev/sdb1 /dev/sdc1 /dev/sdd1
```

Requires `mdadm` (and optionally `smartmontools`).

## Why triage first

On a degraded RAID 5 or 6, a forced assemble or a rebuild on a member with pending sectors can overwrite the only good copy of some stripes. The safe order is: compare event counters, check SMART, clone each member with ddrescue, then work on the images.

A longer walkthrough (cloning, parity reconstruction, NAS cases, when to go to a lab): [RAID data recovery guide](https://www.save-my-disk.com/en/blog/raid-data-recovery)

## License

MIT
