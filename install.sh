#!/bin/sh
set -e

INSTALLER_VERSION=2.2.0
RAW_URL="https://raw.githubusercontent.com/Igdddjdvddhy/Igdddjdvddhy-Hub/main"
VERSION_URL="$RAW_URL/VERSION"
INSTALLER_URL="$RAW_URL/install.sh"
HUB_DIR="$HOME/Documents/IgdddjdvddhyHub"
BIN_DIR="$HOME/Documents/bin"

clear 2>/dev/null || true
echo "=========================================="
echo "   ⚡ Igdddjdvddhy Hub - Installer v$INSTALLER_VERSION"
echo "=========================================="
echo ""

echo "[*] Checking for installer updates..."
if command -v curl >/dev/null 2>&1; then
  if LATEST_VERSION=$(curl -fsSL "$VERSION_URL") && [ -n "$LATEST_VERSION" ]; then
    if [ "$LATEST_VERSION" != "$INSTALLER_VERSION" ]; then
      echo "[WARNING] This installer (v$INSTALLER_VERSION) is outdated; v$LATEST_VERSION is available."
      echo "[*] Downloading the latest installer before continuing..."
      TEMP_INSTALLER="${TMPDIR:-/tmp}/igdddjdvddhy-install-$$.sh"
      umask 077
      if curl -fsSL "$INSTALLER_URL" -o "$TEMP_INSTALLER"; then
        DOWNLOADED_VERSION=$(sed -n 's/^INSTALLER_VERSION=//p' "$TEMP_INSTALLER" | head -n 1)
        if [ "$DOWNLOADED_VERSION" = "$LATEST_VERSION" ]; then
          if sh "$TEMP_INSTALLER"; then
            rm -f "$TEMP_INSTALLER"
            exit 0
          else
            INSTALL_STATUS=$?
            rm -f "$TEMP_INSTALLER"
            exit "$INSTALL_STATUS"
          fi
        fi
      fi
      rm -f "$TEMP_INSTALLER"
      echo "[WARNING] Could not download a matching update; continuing with v$INSTALLER_VERSION."
    else
      echo "[OK] Installer v$INSTALLER_VERSION is up to date."
    fi
  else
    echo "[WARNING] Could not check for updates; continuing with v$INSTALLER_VERSION."
  fi
else
  echo "[WARNING] curl is unavailable, so updates cannot be checked."
fi

if [ -f "$HUB_DIR/VERSION" ]; then
  INSTALLED_VERSION=$(cat "$HUB_DIR/VERSION")
  if [ "$INSTALLED_VERSION" != "$INSTALLER_VERSION" ]; then
    echo "[WARNING] Installed files are v$INSTALLED_VERSION, not v$INSTALLER_VERSION; updating them now."
  else
    echo "[OK] Installed files are already v$INSTALLER_VERSION."
  fi
else
  if [ -d "$HUB_DIR" ]; then
    echo "[WARNING] Existing installation has no version metadata; updating it to v$INSTALLER_VERSION."
  else
    echo "[*] No previous installation found; installing v$INSTALLER_VERSION."
  fi
fi
echo "[*] Installing Igdddjdvddhy Hub..."

# 1. System & Tool Checks
echo "[*] Checking environment..."
if command -v python3 >/dev/null 2>&1; then
  echo "  [✓] python3 is ready"
else
  echo "  [!] python3 not found (local server will use fallback)"
fi

if command -v curl >/dev/null 2>&1; then
  echo "  [✓] curl is ready"
else
  echo "  [!] curl not found"
fi

# 2. Create Hub Workspace & Info File
mkdir -p "$HUB_DIR" "$BIN_DIR"
printf '%s\n' "$INSTALLER_VERSION" > "$HUB_DIR/VERSION"

cat << 'EOF' > "$HUB_DIR/igdddjdvddhy_info.txt"
Hub: Igdddjdvddhy Hub
Status: Ready
Command: Igdddjdvddhy (Offline Mode Enabled)
EOF

# 3. Generate the Sideloading HTML Portal
cat << 'EOF' > "$HUB_DIR/sideload.html"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0" />
  <title>Igdddjdvddhy Hub • Sideloading Portal</title>
  <style>
    :root {
      --bg: #07090e;
      --card: rgba(20, 25, 38, 0.78);
      --border: rgba(255, 255, 255, 0.1);
      --accent: #0a84ff;
      --accent-glow: rgba(10, 132, 255, 0.35);
      --green: #30d158;
      --text: #f5f7fa;
      --muted: #8e98a8;
    }
    * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
    body {
      margin: 0;
      padding: 20px 16px 48px;
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", sans-serif;
      background: radial-gradient(circle at 20% 0%, #112244 0%, var(--bg) 55%);
      color: var(--text);
      min-height: 100vh;
    }
    .container { max-width: 460px; margin: 0 auto; }
    .header {
      text-align: center;
      padding: 18px 0 22px;
    }
    .pill {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      background: rgba(48, 209, 88, 0.14);
      border: 1px solid rgba(48, 209, 88, 0.35);
      color: var(--green);
      font-size: 12px;
      font-weight: 700;
      padding: 5px 12px;
      border-radius: 999px;
      margin-bottom: 12px;
    }
    h1 {
      font-size: 26px;
      font-weight: 800;
      margin: 0 0 6px;
      letter-spacing: -0.4px;
    }
    .sub { color: var(--muted); font-size: 14px; margin: 0; }
    .card {
      background: var(--card);
      backdrop-filter: blur(18px);
      -webkit-backdrop-filter: blur(18px);
      border: 1px solid var(--border);
      border-radius: 20px;
      padding: 18px;
      margin-bottom: 14px;
      box-shadow: 0 12px 30px rgba(0, 0, 0, 0.35);
    }
    .card-title {
      font-size: 15px;
      font-weight: 700;
      margin: 0 0 10px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .step {
      display: flex;
      gap: 12px;
      align-items: flex-start;
      padding: 10px 0;
      border-bottom: 1px solid rgba(255,255,255,0.06);
      cursor: pointer;
    }
    .step:last-child { border-bottom: none; padding-bottom: 2px; }
    .check {
      width: 22px;
      height: 22px;
      border-radius: 7px;
      border: 2px solid #3a4458;
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
      margin-top: 1px;
      font-size: 13px;
      transition: 0.2s;
    }
    .step.done .check {
      background: var(--green);
      border-color: var(--green);
      color: #041308;
      font-weight: 900;
    }
    .step.done .step-text { text-decoration: line-through; color: var(--muted); }
    .step-text strong { display: block; font-size: 14px; margin-bottom: 2px; }
    .step-text span { font-size: 12.5px; color: var(--muted); line-height: 1.4; display: block; }
    pre {
      background: #0b0e17;
      border: 1px solid rgba(255,255,255,0.08);
      border-radius: 12px;
      padding: 12px;
      font-size: 12px;
      color: #7dd3fc;
      overflow-x: auto;
      margin: 8px 0 12px;
    }
    .btn {
      width: 100%;
      background: var(--accent);
      color: #fff;
      border: none;
      border-radius: 13px;
      padding: 13px 16px;
      font-size: 14px;
      font-weight: 700;
      cursor: pointer;
      box-shadow: 0 6px 20px var(--accent-glow);
      transition: transform 0.15s;
    }
    .btn:active { transform: scale(0.98); }
    .btn-secondary {
      background: rgba(255,255,255,0.08);
      box-shadow: none;
      margin-top: 8px;
    }
    .cmd-box {
      display: flex;
      justify-content: space-between;
      align-items: center;
      background: #0b0e17;
      border: 1px solid rgba(255,255,255,0.1);
      padding: 12px 14px;
      border-radius: 12px;
      font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
      font-size: 14px;
      color: #38bdf8;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="pill">● OFFLINE PORTAL READY</div>
      <h1>Igdddjdvddhy Hub</h1>
      <p class="sub">On-Device iOS Sideloading &amp; Loopback Control</p>
    </div>

    <div class="card">
      <div class="card-title">
        <span>⚡ Quick Launch Command</span>
        <span style="font-size:12px;color:#8e98a8">No Link Needed</span>
      </div>
      <div class="cmd-box">
        <span>Igdddjdvddhy</span>
        <button onclick="copyText('Igdddjdvddhy', this)" style="background:#0a84ff;color:#fff;border:none;border-radius:8px;padding:6px 10px;font-size:12px;font-weight:700;">Copy</button>
      </div>
      <p style="font-size:12.5px;color:#8e98a8;margin:10px 0 0;">Type <b>Igdddjdvddhy</b> anytime inside <b>a-Shell mini</b> to reopen this sideloading portal offline.</p>
    </div>

    <div class="card">
      <div class="card-title">
        <span>📋 Sideloading Checklist</span>
        <span id="progress" style="font-size:12px;color:#30d158">0 / 4 Done</span>
      </div>
      <div class="step" onclick="toggleStep(this)">
        <div class="check">✓</div>
        <div class="step-text">
          <strong>1. Enable Developer Mode &amp; Wi-Fi</strong>
          <span>Go to Settings → Privacy &amp; Security → Developer Mode and turn it ON.</span>
        </div>
      </div>
      <div class="step" onclick="toggleStep(this)">
        <div class="check">✓</div>
        <div class="step-text">
          <strong>2. Import Loopback.conf into WireGuard</strong>
          <span>Download Loopback.conf below, open WireGuard → + → Create from file or archive, and toggle it ON.</span>
        </div>
      </div>
      <div class="step" onclick="toggleStep(this)">
        <div class="check">✓</div>
        <div class="step-text">
          <strong>3. Pair Device with 6-Digit Code</strong>
          <span>Keep WireGuard Loopback active and keep a-Shell mini open during pairing &amp; signing.</span>
        </div>
      </div>
      <div class="step" onclick="toggleStep(this)">
        <div class="check">✓</div>
        <div class="step-text">
          <strong>4. Sign &amp; Install IPAs</strong>
          <span>Import your IPA into E-Sign, sign with your Apple ID, and tap Install.</span>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="card-title"><span>🛡️ WireGuard Loopback.conf</span></div>
      <pre id="confText">[Interface]
PrivateKey = 6Ld+UPE/nmdZnxfh0c32umYnvLeHEKutlZpdU/RfEE8=
Address = 10.7.0.10/24

[Peer]
PublicKey = hBJQ0yEbvSV3trYCUyBsG4b61JMQfKThJPi2ZD9NmmA=
AllowedIPs = 10.7.0.1/32
Endpoint = 127.0.0.1:51820</pre>
      <button class="btn" onclick="downloadConf()">Download Loopback.conf</button>
      <button class="btn btn-secondary" onclick="copyText(document.getElementById('confText').innerText, this)">Copy Config Text</button>
    </div>
  </div>

  <script>
    function toggleStep(el) {
      el.classList.toggle('done');
      const total = document.querySelectorAll('.step').length;
      const done = document.querySelectorAll('.step.done').length;
      document.getElementById('progress').innerText = done + ' / ' + total + ' Done';
    }
    function copyText(text, btn) {
      navigator.clipboard.writeText(text);
      const old = btn.innerText;
      btn.innerText = 'Copied!';
      setTimeout(() => btn.innerText = old, 1400);
    }
    function downloadConf() {
      const content = document.getElementById('confText').innerText;
      const blob = new Blob([content], { type: 'text/plain' });
      const a = document.createElement('a');
      a.href = URL.createObjectURL(blob);
      a.download = 'Loopback.conf';
      a.click();
    }
  </script>
</body>
</html>
EOF

echo "[*] Sideloading HTML portal generated at $HUB_DIR/sideload.html"

# 4. Create the Offline 'Igdddjdvddhy' Command in ~/Documents/bin
cat << 'EOF' > "$BIN_DIR/Igdddjdvddhy"
#!/bin/sh
HUB_HTML="$HOME/Documents/IgdddjdvddhyHub/sideload.html"

echo "=========================================="
echo "   ⚡ Igdddjdvddhy Hub - Starting..."
echo "=========================================="

if [ ! -f "$HUB_HTML" ]; then
  echo "[!] sideload.html not found. Re-run the installer once."
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  echo "[*] Launching Sideloading Portal on http://127.0.0.1:8080 ..."
  python3 - "$HUB_HTML" << 'PY'
import sys, http.server, socketserver, threading, subprocess, time

html_path = sys.argv[1]
with open(html_path, "rb") as f:
    DATA = f.read()

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(DATA)
    def log_message(self, *args):
        pass

socketserver.TCPServer.allow_reuse_address = True
with socketserver.TCPServer(("127.0.0.1", 8080), Handler) as httpd:
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    try:
        result = subprocess.run(["open", "http://127.0.0.1:8080"], check=False)
        if result.returncode == 0:
            print("[✓] Opened in Safari! Keep a-Shell mini open while using it.")
        else:
            print("[!] Open http://127.0.0.1:8080 in Safari to view the portal.")
    except OSError:
        print("[!] Open http://127.0.0.1:8080 in Safari to view the portal.")
    time.sleep(20)
PY
elif command -v open >/dev/null 2>&1; then
  open "$HUB_HTML"
else
  echo "[!] Portal installed at $HUB_DIR/sideload.html; open that file in Safari to view it."
fi
EOF

chmod +x "$BIN_DIR/Igdddjdvddhy"

cat << 'EOF' > "$BIN_DIR/igdddjdvddhy"
#!/bin/sh
exec "$HOME/Documents/bin/Igdddjdvddhy" "$@"
EOF
chmod +x "$BIN_DIR/igdddjdvddhy"

# 5. Add lowercase alias to ~/.profile
touch "$HOME/.profile"
grep -qxF 'export PATH="$HOME/Documents/bin:$PATH"' "$HOME/.profile" || echo 'export PATH="$HOME/Documents/bin:$PATH"' >> "$HOME/.profile"
grep -qxF 'alias igdddjdvddhy="Igdddjdvddhy"' "$HOME/.profile" || echo 'alias igdddjdvddhy="Igdddjdvddhy"' >> "$HOME/.profile"
PATH="$BIN_DIR:$PATH"
export PATH

echo ""
echo "=========================================="
echo "DONE, say Igdddjdvddhy to run it, without a link!"
echo "=========================================="
echo ""
echo "[DONE] Igdddjdvddhy Hub v$INSTALLER_VERSION installed or updated."

# 6. Auto-launch the Sideloading HTML Portal right away
"$BIN_DIR/Igdddjdvddhy"
echo '[NEXT] In this a-Shell session, run: . "$HOME/.profile"'
echo '[NEXT] Then type: igdddjdvddhy'
