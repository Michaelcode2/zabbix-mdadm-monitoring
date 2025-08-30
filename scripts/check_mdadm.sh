#!/bin/bash

dev="$1"

# Get the full status line for the device
raidline=$(awk -v device="$dev" '$1 == device && $2 == ":" { getline; print; exit }' /proc/mdstat)

# If device not found, return 1 (problem)
[ -z "$raidline" ] && echo 1 && exit 0

# Check if resync or recovery is running
if grep -qE "recovery|resync" /proc/mdstat; then
    echo 2
    exit 0
fi

# Check if all disks are OK (all "U")
if grep -q '\[.*U.*\]' <<< "$raidline"; then
    # Count underscores inside []
    if grep -q '\[_\|\_\]' <<< "$raidline"; then
        echo 1  # degraded (at least one disk missing)
    else
        echo 0  # fully healthy
    fi
else
    echo 1  # degraded (no U found at all)
fi
