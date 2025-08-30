#!/bin/bash
echo -n '{"data":['
first=true
for md in $(cat /proc/mdstat | grep ^md | awk '{print $1}'); do
    if [ "$first" = true ]; then
        first=false
    else
        echo -n ","
    fi
    echo -n "{\"{#MDNAME}\":\"$md\"}"
done
echo "]}"