#!/bin/sh
set -e

echo "=========================================="
echo "  Igdddjdvddhy Hub - Custom Installer"
echo "=========================================="

if command -v python3 >/dev/null 2>&1; then
  echo "[OK] python3 is available"
else
  echo "[INFO] python3 not found in this shell"
fi

if command -v curl >/dev/null 2>&1; then
  echo "[OK] curl is available"
else
  echo "[INFO] curl not found in this shell"
fi

cat << 'EOF' > igdddjdvddhy_info.txt
Hub: Igdddjdvddhy Hub
Status: Ready
EOF

echo "[DONE] Script finished cleanly."
