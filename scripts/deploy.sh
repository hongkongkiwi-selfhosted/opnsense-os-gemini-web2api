#!/usr/bin/env sh
# Deploy os-gemini-web2api plugin files to an OPNsense host over SSH.
# Usage: ./scripts/deploy.sh [root@192.168.30.1]
set -eu

HOST="${1:-root@192.168.30.1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN="${BIN:-$REPO_ROOT/dist/gemini-web2api-freebsd-amd64}"

CTL_DIR="$(mktemp -d /tmp/gemini-web2api-deploy.XXXXXX)"
CTL_SOCK="$CTL_DIR/ssh.sock"
SSH_OPTS="-o ControlMaster=auto -o ControlPath=$CTL_SOCK -o ControlPersist=60"
trap 'ssh -o ControlPath="$CTL_SOCK" -O exit "$HOST" >/dev/null 2>&1 || true; rm -rf "$CTL_DIR"' EXIT

echo "==> Syncing OPNsense plugin files to $HOST:/usr/local/ ..."
COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata --uid 0 --gid 0 --uname root --gname wheel -C "$REPO_ROOT/src" -cf - etc opnsense | \
    ssh $SSH_OPTS "$HOST" "tar --no-same-owner --no-same-permissions -C /usr/local -xf -"

if [ -f "$BIN" ]; then
    echo "==> Installing executable scripts & gemini-web2api binary..."
    scp -o ControlPath="$CTL_SOCK" "$BIN" "$HOST:/usr/local/bin/gemini-web2api.new"
else
    echo "==> WARN: $BIN not found; keeping existing /usr/local/bin/gemini-web2api on $HOST (build it with scripts/build-freebsd.sh or install the release .pkg)."
fi

ssh $SSH_OPTS "$HOST" /bin/sh <<'EOF'
chmod 0755 \
    /usr/local/etc/rc.d/os-gemini-web2api \
    /usr/local/etc/rc.syshook.d/start/92-gemini-web2api \
    /usr/local/opnsense/scripts/OPNsense/GeminiWeb2Api/*
mkdir -p /usr/local/etc/gemini-web2api
if [ -f /usr/local/bin/gemini-web2api.new ]; then
    chmod 0755 /usr/local/bin/gemini-web2api.new
    mv -f /usr/local/bin/gemini-web2api.new /usr/local/bin/gemini-web2api
fi
if ! id -u _gemini >/dev/null 2>&1; then
    pw groupadd _gemini >/dev/null 2>&1 || true
    pw useradd _gemini -g _gemini -d /var/db/gemini-web2api -s /usr/sbin/nologin >/dev/null 2>&1 || true
fi
mkdir -p /var/db/gemini-web2api
chown -R _gemini:_gemini /var/db/gemini-web2api /usr/local/etc/gemini-web2api
chmod 750 /var/db/gemini-web2api /usr/local/etc/gemini-web2api
if [ -f /usr/local/etc/rc.d/configd ]; then
    /usr/local/etc/rc.d/configd restart
fi
if [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then
    /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/GeminiWeb2Api
fi
if [ -x /usr/local/sbin/configctl ]; then
    /usr/local/sbin/configctl template reload OPNsense/GeminiWeb2Api >/dev/null 2>&1 || true
fi
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins POST_INSTALL
fi
/usr/local/etc/rc.syshook.d/start/92-gemini-web2api >/dev/null 2>&1 || true
EOF

echo "==> Done! Open OPNsense GUI -> Services -> Gemini Web2API"
