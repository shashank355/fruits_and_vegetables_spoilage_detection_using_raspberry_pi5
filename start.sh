#!/usr/bin/env bash
# ==============================================================================
# FreshScan AI 2.0 — One-Click Launcher for Raspberry Pi 5
# ==============================================================================

PROJECT_DIR="/home/shashank/Documents/raspberry-pi-fruit-vegetable-spoilage-detection-rpi5"
cd "$PROJECT_DIR"

echo "🍓 ============================================================"
echo "   FreshScan AI 2.0: Starting System on Raspberry Pi 5..."
echo "============================================================"

# Ensure Mosquitto MQTT is running
if ! systemctl is-active --quiet mosquitto.service 2>/dev/null; then
  echo "📡 Starting Mosquitto MQTT broker..."
  sudo systemctl start mosquitto.service 2>/dev/null || true
fi

# Ensure freshscan systemd service is active
if systemctl is-active --quiet freshscan.service; then
  echo "✓ FreshScan background service is active."
else
  echo "🚀 Starting FreshScan system service..."
  sudo systemctl start freshscan.service
fi

# Wait for the dashboard to become responsive
echo "⏳ Connecting to FreshScan Web Dashboard..."
SERVER_READY=0
for i in {1..15}; do
  if curl -s http://localhost:8000/api/system/status >/dev/null 2>&1; then
    SERVER_READY=1
    break
  fi
  sleep 1
done

URL="http://localhost:8000"

if [ $SERVER_READY -eq 1 ]; then
  echo "✓ FreshScan AI is live at $URL"
else
  echo "⚠️ Notice: Server is still initializing. Opening browser..."
fi

# Set display fallback for Wayland / X11 if launched from desktop entry
if [ -z "$WAYLAND_DISPLAY" ] && [ -z "$DISPLAY" ]; then
  export WAYLAND_DISPLAY="wayland-0"
  export DISPLAY=":0"
fi

# Send desktop notification
if command -v notify-send >/dev/null 2>&1; then
  notify-send -i camera-photo "FreshScan AI 2.0" "Starting FreshScan AI & opening dashboard..." 2>/dev/null || true
fi

# Open in browser
echo "🌐 Opening FreshScan AI Dashboard in your browser..."
if command -v chromium-browser >/dev/null 2>&1; then
  nohup chromium-browser "$URL" >/dev/null 2>&1 &
elif command -v xdg-open >/dev/null 2>&1; then
  nohup xdg-open "$URL" >/dev/null 2>&1 &
fi

IP=$(hostname -I 2>/dev/null | awk '{print $1}')
echo ""
echo "============================================================"
echo "🎉 FreshScan AI 2.0 is RUNNING!"
echo "   • Local URL  : http://localhost:8000"
if [ -n "$IP" ]; then
  echo "   • Network URL: http://$IP:8000"
fi
echo "   • Telegram   : @fresh_scan_bot"
echo "   • Live Logs  : journalctl -u freshscan -f"
echo "============================================================"
echo ""
echo "Press any key to close this terminal (FreshScan will keep running in background)..."
read -n 1 -s -r -p "" 2>/dev/null || true

