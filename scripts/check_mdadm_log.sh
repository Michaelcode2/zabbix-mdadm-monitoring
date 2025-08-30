#!/bin/bash

dev="$1"
logfile="/var/log/mdadm_status.log"

# Get the full status line for the device
raidline=$(awk -v device="$dev" '$1 == device && $2 == ":" { getline; print; exit }' /proc/mdstat)

# If device not found, return 1 (problem)
if [ -z "$raidline" ]; then
    echo 1
    {
        echo "===== $(date '+%F %T') Device: $dev - NOT FOUND ====="
        cat /proc/mdstat
        echo "----------------------------------------"
    } >> "$logfile"
    exit 0
fi

# Check if resync or recovery is running
if grep -qE "recovery|resync" /proc/mdstat; then
    echo 2
    {
        echo "===== $(date '+%F %T') Device: $dev - RESYNC/RECOVERY ====="
        cat /proc/mdstat
        echo "----------------------------------------"
    } >> "$logfile"
    exit 0
fi

# Check if all disks are OK (all "U")
if grep -q '\[.*U.*\]' <<< "$raidline"; then
    # If there are underscores in the status, array is degraded
    if grep -q '[_]' <<< "$raidline"; then
        echo 1
        {
            echo "===== $(date '+%F %T') Device: $dev - DEGRADED ====="
            cat /proc/mdstat
            echo "----------------------------------------"
        } >> "$logfile"
    else
        echo 0
    fi
else
    echo 1
    {
        echo "===== $(date '+%F %T') Device: $dev - BAD STATE (no U found) ====="
        cat /proc/mdstat
        echo "----------------------------------------"
    } >> "$logfile"
fi