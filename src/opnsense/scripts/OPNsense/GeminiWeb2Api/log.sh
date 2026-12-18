#!/bin/sh
logfile="/var/log/gemini-web2api.log"

if [ -r "$logfile" ]; then
    tail -n 200 "$logfile"
else
    echo "Log file not found: $logfile"
fi
