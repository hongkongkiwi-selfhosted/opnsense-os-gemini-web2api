#!/bin/sh
# 1-line installer for os-gemini-web2api on OPNsense (run as root).
set -eu

REPO_URL="${GEMINIWEB2API_PLUGIN_REPO_URL:-https://github.com/hongkongkiwi-selfhosted/opnsense-os-gemini-web2api}"
TMPDIR="$(mktemp -d /tmp/gemini-web2api-plugin-install.XXXXXX)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Downloading opnsense-os-gemini-web2api..."
fetch -o "$TMPDIR/src.tar.gz" "${REPO_URL}/archive/refs/heads/main.tar.gz"
tar -xzf "$TMPDIR/src.tar.gz" -C "$TMPDIR"
SRC_DIR="$(find "$TMPDIR" -maxdepth 1 -type d -name 'opnsense-os-gemini-web2api-*' | head -n 1)"
if [ -z "$SRC_DIR" ]; then
    echo "ERROR: failed to extract source archive" >&2
    exit 1
fi

echo "==> Copying plugin files to /usr/local/..."
cp -R "$SRC_DIR/src/etc" "$SRC_DIR/src/opnsense" /usr/local/
mkdir -p /usr/local/etc/gemini-web2api
chmod 0755 /usr/local/etc/rc.d/os-gemini-web2api \
           /usr/local/etc/rc.syshook.d/start/92-gemini-web2api \
           /usr/local/opnsense/scripts/OPNsense/GeminiWeb2Api/*

if [ ! -x /usr/local/bin/gemini-web2api ]; then
    if [ -f "$SRC_DIR/dist/gemini-web2api-freebsd-amd64" ]; then
        echo "==> Installing bundled FreeBSD binary..."
        install -m 0755 "$SRC_DIR/dist/gemini-web2api-freebsd-amd64" /usr/local/bin/gemini-web2api
    else
        echo "==> Fetching latest release binary..."
        fetch -o "$TMPDIR/gemini-web2api.new" "${REPO_URL}/releases/latest/download/gemini-web2api-freebsd-amd64" || {
            echo "ERROR: no gemini-web2api binary installed. Use a release .pkg or run scripts/build-freebsd.sh." >&2
            exit 1
        }
        install -m 0755 "$TMPDIR/gemini-web2api.new" /usr/local/bin/gemini-web2api
    fi
fi

if ! id -u _gemini >/dev/null 2>&1; then
    pw groupadd _gemini >/dev/null 2>&1 || true
    pw useradd _gemini -g _gemini -d /var/db/gemini-web2api -s /usr/sbin/nologin >/dev/null 2>&1 || true
fi
mkdir -p /var/db/gemini-web2api /usr/local/etc/gemini-web2api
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

echo "==> os-gemini-web2api installed! Open OPNsense GUI -> Services -> Gemini Web2API"
