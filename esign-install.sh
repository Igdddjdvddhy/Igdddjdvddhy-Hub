#!/bin/sh
set -eu

: "${HOME:?HOME is not set}"

DOCS="$HOME/Documents"
[ -d "$DOCS" ] || DOCS="$HOME"
BIN_DIR="$DOCS/bin"
STATE_DIR="$DOCS/.applejr-esign"
NEW="$STATE_DIR/esign.new.$$"
ESIGN_URL="https://applejr.net/sideload/ashell/esign-49-a17.py"
ESIGN_SHA256="4b034e6e95ab47e98679630d08696ba712408466bc8d435dfd435ed6dde42452"

if ! command -v curl >/dev/null 2>&1; then
  echo "[ERROR] curl is required."
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] python3 is required."
  exit 1
fi

mkdir -p "$BIN_DIR" "$STATE_DIR" || {
  echo "[ERROR] Could not create the E-Sign installation directories."
  exit 1
}

trap 'rm -f "$NEW"' 0
trap 'exit 1' HUP INT TERM

echo ""
echo "  E-Sign installer for a-Shell"
echo "  Downloading E-Sign..."
curl -fsSL --retry 2 --connect-timeout 20 --max-time 120 \
  -o "$NEW" "$ESIGN_URL" || {
  echo "[ERROR] Could not reach applejr.net. Check Wi-Fi and try again."
  exit 1
}

echo "  Verifying the download..."
python3 -c "import hashlib,sys; sys.exit(0 if hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest() == sys.argv[2] else 1)" \
  "$NEW" "$ESIGN_SHA256" || {
  echo "[ERROR] The E-Sign download failed its SHA-256 check."
  exit 1
}

mv -f "$NEW" "$BIN_DIR/esign" || {
  echo "[ERROR] Could not install E-Sign to $BIN_DIR."
  exit 1
}
chmod 755 "$BIN_DIR/esign" 2>/dev/null || {
  echo "[ERROR] Could not make $BIN_DIR/esign executable."
  exit 1
}

echo "  Installed at $BIN_DIR/esign"
echo "  Starting E-Sign..."
python3 "$BIN_DIR/esign"
