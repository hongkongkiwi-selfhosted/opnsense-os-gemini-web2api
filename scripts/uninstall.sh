#!/bin/sh
# Cleanly uninstall os-gemini-web2api from OPNsense.
# Usage: sh scripts/uninstall.sh [--purge]
set -eu

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

echo "==> Stopping Gemini Web2API..."
[ -x /usr/local/etc/rc.d/os-gemini-web2api ] && /usr/local/etc/rc.d/os-gemini-web2api stop </dev/null >/dev/null 2>&1 || true

echo "==> Removing plugin files..."
rm -f /usr/local/bin/gemini-web2api
rm -f /usr/local/etc/rc.d/os-gemini-web2api
rm -f /etc/rc.conf.d/geminiweb2api
rm -f /usr/local/etc/rc.syshook.d/start/92-gemini-web2api
rm -f /usr/local/etc/inc/plugins.inc.d/geminiweb2api.inc
rm -f /usr/local/opnsense/version/gemini-web2api
rm -f /usr/local/opnsense/service/conf/actions.d/actions_geminiweb2api.conf
rm -rf /usr/local/opnsense/service/templates/OPNsense/GeminiWeb2Api
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/GeminiWeb2Api
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/GeminiWeb2Api
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/GeminiWeb2Api
rm -rf /usr/local/opnsense/scripts/OPNsense/GeminiWeb2Api
rm -rf /usr/local/etc/gemini-web2api

if [ "$PURGE" -eq 1 ]; then
    echo "==> Purging state and logs (/var/db/gemini-web2api, /var/log/gemini-web2api.log)..."
    rm -rf /var/db/gemini-web2api /var/log/gemini-web2api.log /var/run/gemini-web2api.pid
fi

echo "==> Flushing OPNsense plugin & menu caches..."
[ -f /usr/local/etc/rc.d/configd ] && /usr/local/etc/rc.d/configd restart >/dev/null 2>&1 || true
[ -f /usr/local/etc/rc.configure_plugins ] && /usr/local/etc/rc.configure_plugins POST_DEINSTALL >/dev/null 2>&1 || true
echo "==> os-gemini-web2api uninstalled."
