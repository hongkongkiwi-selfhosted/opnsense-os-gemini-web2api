#!/bin/sh
set -u

RC="/etc/rc.conf.d/geminiweb2api"
. /etc/rc.conf.d/geminiweb2api 2>/dev/null || true
state="/var/db/gemini-web2api"
if [ -n "${geminiweb2api_db:-}" ]; then state="$(dirname "${geminiweb2api_db}")"; fi

state_dir="/var/db/gemini-web2api"
if [ -n "${state:-}" ]; then state_dir="$state"; fi
user="_gemini"
group="_gemini"
logfile="/var/log/gemini-web2api.log"

if ! pw groupshow "$group" >/dev/null 2>&1; then
    pw groupadd "$group" >/dev/null
fi

if ! id -u "$user" >/dev/null 2>&1; then
    pw useradd "$user" -g "$group" -d "$state_dir" -s /usr/sbin/nologin -c "Gemini Web2API" >/dev/null
fi

mkdir -p "$state_dir" /usr/local/etc/gemini-web2api
chown -R "$user:$group" "$state_dir" /usr/local/etc/gemini-web2api
chmod 750 "$state_dir" /usr/local/etc/gemini-web2api

if [ -f /usr/local/etc/gemini-web2api/env ]; then
    chown "$user:$group" /usr/local/etc/gemini-web2api/env
    chmod 600 /usr/local/etc/gemini-web2api/env
fi

if [ ! -f "$logfile" ]; then
    touch "$logfile"
    chown "$user:$group" "$logfile"
    chmod 640 "$logfile"
fi
