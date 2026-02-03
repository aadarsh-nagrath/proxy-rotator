#!/bin/bash
set -e

# Default rotation interval (seconds)
ROTATION_INTERVAL=${ROTATION_INTERVAL:-300}

echo "=========================================="
echo "  Tor Proxy Rotator"
echo "=========================================="
echo "  HTTP Proxy:   0.0.0.0:8118"
echo "  SOCKS5 Proxy: 0.0.0.0:9050"
echo "  Rotation:     Every ${ROTATION_INTERVAL}s"
echo "=========================================="

# Update torrc with custom settings if provided
if [ -n "$MAX_CIRCUIT_DIRTINESS" ]; then
    sed -i "s/MaxCircuitDirtiness.*/MaxCircuitDirtiness $MAX_CIRCUIT_DIRTINESS/" /etc/tor/torrc
fi

if [ -n "$NEW_CIRCUIT_PERIOD" ]; then
    sed -i "s/NewCircuitPeriod.*/NewCircuitPeriod $NEW_CIRCUIT_PERIOD/" /etc/tor/torrc
fi

# Fix permissions for Tor data directories
chown -R debian-tor:debian-tor /var/lib/tor /var/log/tor /var/run/tor
chmod 700 /var/lib/tor

# Start Tor as debian-tor user
echo "[*] Starting Tor..."
su -s /bin/bash debian-tor -c "tor -f /etc/tor/torrc" &
TOR_PID=$!

# Wait for Tor to establish circuits
echo "[*] Waiting for Tor to connect..."
sleep 10

# Verify Tor is working
for i in {1..30}; do
    if curl --socks5 localhost:9050 --silent --max-time 10 https://check.torproject.org/api/ip | grep -q "IsTor.*true"; then
        echo "[*] Tor connected successfully!"
        CURRENT_IP=$(curl --socks5 localhost:9050 --silent https://api.ipify.org)
        echo "[*] Current exit IP: $CURRENT_IP"
        break
    fi
    echo "[*] Waiting for Tor... ($i/30)"
    sleep 2
done

# Start Privoxy
echo "[*] Starting Privoxy..."
privoxy --no-daemon /etc/privoxy/config &
PRIVOXY_PID=$!

sleep 2
echo "[*] HTTP proxy ready on port 8118"

# Start IP rotation loop
echo "[*] Starting IP rotation (every ${ROTATION_INTERVAL}s)..."
(
    while true; do
        sleep $ROTATION_INTERVAL
        /usr/local/bin/rotate-ip.sh
    done
) &
ROTATE_PID=$!

# Handle shutdown
cleanup() {
    echo "[*] Shutting down..."
    kill $ROTATE_PID 2>/dev/null || true
    kill $PRIVOXY_PID 2>/dev/null || true
    kill $TOR_PID 2>/dev/null || true
    exit 0
}

trap cleanup SIGTERM SIGINT

# Keep container running
wait $TOR_PID
