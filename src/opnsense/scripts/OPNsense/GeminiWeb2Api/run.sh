#!/bin/sh
set -eu
. /etc/rc.conf.d/geminiweb2api 2>/dev/null || true
[ -r /usr/local/etc/gemini-web2api/env ] && . /usr/local/etc/gemini-web2api/env
: "${geminiweb2api_port:=8083}"
: "${geminiweb2api_db:=/var/db/gemini-web2api/gemini.db}"
exec /usr/local/bin/gemini-web2api --port "${geminiweb2api_port}" --db "${geminiweb2api_db}"
