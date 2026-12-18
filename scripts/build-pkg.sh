#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-gemini-web2api-<version>.pkg).
# Run scripts/build-freebsd.sh first (dist/gemini-web2api-freebsd-amd64),
# or run this on FreeBSD where the binary can be built in place.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${GEMINIWEB2API_ABI:-${DEFAULT_ABI}}"
DEFAULT_VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 0.1.0)"
VERSION="${GEMINIWEB2API_VERSION:-${DEFAULT_VERSION:-0.1.0}}"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"
BIN_SRC="$REPO_ROOT/dist/gemini-web2api-freebsd-amd64"

if [ ! -f "$BIN_SRC" ]; then
    echo "ERROR: $BIN_SRC not found. Run scripts/build-freebsd.sh first." >&2
    exit 1
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local/bin" "$STAGE/usr/local/etc/gemini-web2api" "$OUT_DIR"

cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"
install -m 0755 "$BIN_SRC" "$STAGE/usr/local/bin/gemini-web2api"

chmod 0755 "$STAGE/usr/local/etc/rc.d/os-gemini-web2api" \
           "$STAGE/usr/local/etc/rc.syshook.d/start/92-gemini-web2api" \
           "$STAGE/usr/local/opnsense/scripts/OPNsense/GeminiWeb2Api/"* 2>/dev/null || true

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat >"$STAGE/+MANIFEST" <<EOF
name: "os-gemini-web2api"
version: "${VERSION}"
origin: "sysutils/os-gemini-web2api"
categories: ["sysutils"]
licenses: ["BSD2CLAUSE"]
comment: "Gemini web to OpenAI-compatible and native Gemini API server"
www: "https://github.com/hongkongkiwi-selfhosted/opnsense-os-gemini-web2api"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin for running gemini-web2api-go on the firewall: self-hosted proxy turning the Gemini web app into OpenAI-compatible, native Gemini and MCP endpoints, with configd service control, config.xml settings, syslog and a bundled FreeBSD binary."
scripts: {
  post-install: "if ! id -u _gemini >/dev/null 2>&1; then pw groupadd _gemini >/dev/null 2>&1 || true; pw useradd _gemini -g _gemini -d /var/db/gemini-web2api -s /usr/sbin/nologin >/dev/null 2>&1 || true; fi\nmkdir -p /var/db/gemini-web2api /usr/local/etc/gemini-web2api\nchown -R _gemini:_gemini /var/db/gemini-web2api /usr/local/etc/gemini-web2api\nchmod 750 /var/db/gemini-web2api /usr/local/etc/gemini-web2api\nif [ -f /usr/local/etc/rc.d/configd ]; then /usr/local/etc/rc.d/configd restart; fi\nif [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/GeminiWeb2Api; fi\nif [ -x /usr/local/sbin/configctl ]; then /usr/local/sbin/configctl template reload OPNsense/GeminiWeb2Api >/dev/null 2>&1 || true; fi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_INSTALL; fi\n/usr/local/etc/rc.syshook.d/start/92-gemini-web2api >/dev/null 2>&1 || true"
  pre-deinstall: "[ -x /usr/local/etc/rc.d/os-gemini-web2api ] && /usr/local/etc/rc.d/os-gemini-web2api stop >/dev/null 2>&1 || true"
  post-deinstall: "rm -f /etc/rc.conf.d/geminiweb2api\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_DEINSTALL; fi"
}
EOF

if command -v pkg >/dev/null 2>&1 && [ "$(uname -s)" = "FreeBSD" ]; then
    pkg create -M "$STAGE/+MANIFEST" -r "$STAGE" -p "$STAGE/plist" -o "$OUT_DIR"
    ls -lh "$OUT_DIR/os-gemini-web2api-${VERSION}.pkg"
else
    echo "==> Staged FreeBSD package manifest & plist in $STAGE (run on FreeBSD with 'pkg create' to emit .pkg)"
fi
