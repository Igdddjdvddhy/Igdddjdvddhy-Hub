#!/bin/sh
set -eu

: "${HOME:?HOME is not set}"

DOCS="$HOME/Documents"
[ -d "$DOCS" ] || DOCS="$HOME"
BIN_DIR="$DOCS/bin"
APP="$BIN_DIR/applejr"
ESIGN_INSTALLER_URL="https://raw.githubusercontent.com/Igdddjdvddhy/Igdddjdvddhy-Hub/main/esign-install.sh"
APPLEJR_URL="https://applejr.net"
KSIGN_GUIDE_URL="https://github.com/AppleJrNet/AppleJr/blob/main/docs/install-ksign-ios.md"

mkdir -p "$BIN_DIR" || {
  echo "[ERROR] Could not create $BIN_DIR."
  exit 1
}

cat > "$APP" <<'APPLEJR_APP'
#!/bin/sh
set -eu

DOCS="$HOME/Documents"
[ -d "$DOCS" ] || DOCS="$HOME"
ESIGN_INSTALLER_URL="https://raw.githubusercontent.com/Igdddjdvddhy/Igdddjdvddhy-Hub/main/esign-install.sh"
APPLEJR_URL="https://applejr.net"
KSIGN_GUIDE_URL="https://github.com/AppleJrNet/AppleJr/blob/main/docs/install-ksign-ios.md"

pause() {
  printf '\nPress Return to go back...'
  IFS= read -r reply || return 0
}

show_page() {
  clear 2>/dev/null || true
  printf '%s\n' "$1"
  pause
}

open_url() {
  url=$1
  if command -v open >/dev/null 2>&1; then
    open "$url" || printf 'Open this URL in Safari: %s\n' "$url"
  else
    printf 'Open this URL in Safari: %s\n' "$url"
  fi
  pause
}

install_esign() {
  printf '\nThis downloads the E-Sign installer and verifies its SHA-256 before launch.\n'
  printf 'Run it now? [y/N] '
  IFS= read -r answer || return 0
  case "$answer" in
    y|Y)
      if ! command -v curl >/dev/null 2>&1; then
        echo "[ERROR] curl is required to install E-Sign."
        pause
        return 0
      fi
      installer="$DOCS/.applejr-guide/esign-install.sh"
      mkdir -p "$DOCS/.applejr-guide"
      if curl -fsSL --connect-timeout 20 --max-time 60 -o "$installer" "$ESIGN_INSTALLER_URL"; then
        sh "$installer"
      else
        echo "[ERROR] Could not download the E-Sign installer."
      fi
      pause
      ;;
    *)
      echo "Cancelled; no installer was downloaded."
      pause
      ;;
  esac
}

while :
do
  clear 2>/dev/null || true
  cat <<'MENU'
============================================
  Igdddjdvddhy Sideloading Guide for a-Shell
============================================
Independent guide for app installation and troubleshooting.
Only install apps and profiles from sources you trust.

  1) IPA installation overview
  2) Install E-Sign
  3) Scarlet and KSign guidance
  4) DNS profiles and developer trust
  5) Troubleshoot install and verification errors
  6) Open the AppleJr reference site
  q) Quit
MENU
  printf '\nChoose an option: '
  IFS= read -r choice || exit 0

  case "$choice" in
    1)
      show_page 'IPA INSTALLATION OVERVIEW

1. Get an IPA only from a source you trust and are allowed to use.
2. Import it into a signing app that supports your device and iOS version.
3. Sign it using a valid certificate or account and follow the app instructions.
4. Install only after reviewing the requested permissions and developer identity.

This guide does not provide IPA files or bypass Apple signing requirements.'
      ;;
    2)
      install_esign
      ;;
    3)
      clear 2>/dev/null || true
      cat <<'GUIDE'
SCARLET AND KSIGN

Use the developers' official distribution sources and verify that the app
supports your iOS version. Do not install repackaged apps or certificates from
unknown file-sharing links.

For the KSign guide, choose to open its AppleJr reference page in Safari.
GUIDE
      printf '\nOpen the KSign guide in Safari? [y/N] '
      IFS= read -r answer || answer=
      case "$answer" in
        y|Y) open_url "$KSIGN_GUIDE_URL" ;;
      esac
      [ "$answer" = y ] || [ "$answer" = Y ] || pause
      ;;
    4)
      show_page 'DNS PROFILES AND DEVELOPER TRUST

Only install a DNS or configuration profile when you understand who provided it
and what settings it changes. Review profiles in Settings > General > VPN &
Device Management; remove profiles you no longer trust or need.

For an app that iOS will not verify, check the signing certificate and the
developer identity through Apple settings. A profile cannot make an expired or
revoked certificate trustworthy.'
      ;;
    5)
      show_page 'TROUBLESHOOTING

Unable to Install App:
- Check available storage, device/iOS compatibility, and the IPA source.
- Confirm the app was signed correctly; try a trusted official source.

Unable to Verify App / App Integrity:
- Check the network connection and developer identity in Settings.
- The certificate may be expired or revoked. Do not install random profiles
  claiming to bypass verification.

Developer Mode:
- On supported iOS versions, review Settings > Privacy & Security > Developer
  Mode and follow Apple guidance for your device.'
      ;;
    6)
      open_url "$APPLEJR_URL"
      ;;
    q|Q)
      exit 0
      ;;
    *)
      echo "Choose 1-6 or q."
      pause
      ;;
  esac
done
APPLEJR_APP

chmod 755 "$APP" || {
  echo "[ERROR] Could not make $APP executable."
  exit 1
}

echo "[DONE] Installed the a-Shell guide at $APP"
echo "Type applejr in a-Shell to open it."
echo "If the command is not found, run: sh \"$APP\""
