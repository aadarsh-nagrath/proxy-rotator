#!/bin/bash
# Rotate Tor IP by requesting new circuit

set -e

echo "[$(date)] Requesting new Tor circuit..."

# Send NEWNYM signal to Tor control port
echo -e 'AUTHENTICATE ""\r\nSIGNAL NEWNYM\r\nQUIT' | nc localhost 9051

if [ $? -eq 0 ]; then
    echo "[$(date)] New circuit requested successfully"
else
    echo "[$(date)] Failed to request new circuit" >&2
    exit 1
fi

# Wait for circuit to establish
sleep 2

# Verify new IP (optional, for logging)
NEW_IP=$(curl --socks5 localhost:9050 --silent --max-time 30 https://api.ipify.org 2>/dev/null || echo "unknown")
echo "[$(date)] Current exit IP: $NEW_IP"
