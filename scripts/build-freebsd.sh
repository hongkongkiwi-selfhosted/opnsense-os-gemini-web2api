#!/usr/bin/env sh
# Cross-compile gemini-web2api-go for FreeBSD amd64 (OPNsense).
# Works on any host with Go installed; CI uses the Ubuntu runner + setup-go.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="$REPO_ROOT/dist"
OUT_BIN="$OUT_DIR/gemini-web2api-freebsd-amd64"
SOURCE_REPO="${GEMINI_WEB2API_REPO:-hongkongkiwi-ai-lab/gemini-web2api-go}"
REF="${GEMINI_WEB2API_REF:-4a1c7428d07de38365936be6648365d4ac1a8b57}"

if ! command -v go >/dev/null 2>&1; then
    echo "ERROR: go is required (install Go matching go.mod, or let CI setup-go provide it)." >&2
    exit 1
fi

WORK="$(mktemp -d /tmp/gemini-web2api-build.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT_DIR"

echo "==> Fetching gemini-web2api-go ${REF}..."
if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$WORK/src.tar.gz" "https://github.com/${SOURCE_REPO}/archive/${REF}.tar.gz"
else
    fetch -q -o "$WORK/src.tar.gz" "https://github.com/${SOURCE_REPO}/archive/${REF}.tar.gz"
fi
tar -xzf "$WORK/src.tar.gz" -C "$WORK"
SRC="$WORK/gemini-web2api-go-${REF}"

echo "==> Building FreeBSD amd64 binary..."
(
    cd "$SRC"
    CGO_ENABLED=0 GOOS=freebsd GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o "$OUT_BIN" .
)

echo "==> Built $OUT_BIN"
ls -lh "$OUT_BIN"
