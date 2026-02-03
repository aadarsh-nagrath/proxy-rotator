# 🧅 Proxy Rotator

A Docker container that provides HTTP and SOCKS5 proxies through the Tor network with automatic IP rotation.

## Features

- **HTTP Proxy** on port `8118` (via Privoxy)
- **SOCKS5 Proxy** on port `9050` (direct Tor)
- **Automatic IP rotation** at configurable intervals
- **Manual IP rotation** via control script
- **Health checks** to verify Tor connectivity
- Ubuntu 22.04 based

## Quick Start

```bash
# Build and run
docker-compose up -d

# Check logs
docker-compose logs -f

# Test the proxy
curl --proxy http://localhost:8118 https://api.ipify.org
curl --socks5 localhost:9050 https://api.ipify.org
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ROTATION_INTERVAL` | `300` | Seconds between IP rotations |
| `MAX_CIRCUIT_DIRTINESS` | `600` | Max age of a circuit in seconds |
| `NEW_CIRCUIT_PERIOD` | `30` | Min seconds between new circuits |

### Examples

**Rotate every 1 minute:**
```bash
docker run -d -p 8118:8118 -p 9050:9050 -e ROTATION_INTERVAL=60 proxy-rotator
```

**Rotate every 10 minutes:**
```bash
docker run -d -p 8118:8118 -p 9050:9050 -e ROTATION_INTERVAL=600 proxy-rotator
```

## Manual IP Rotation

```bash
# Trigger immediate rotation
docker exec proxy-rotator /usr/local/bin/rotate-ip.sh
```

## Usage Examples

### curl
```bash
# HTTP proxy
curl --proxy http://localhost:8118 https://httpbin.org/ip

# SOCKS5 proxy
curl --socks5 localhost:9050 https://httpbin.org/ip
```

### Python (requests)
```python
import requests

proxies = {
    'http': 'http://localhost:8118',
    'https': 'http://localhost:8118',
}

response = requests.get('https://httpbin.org/ip', proxies=proxies)
print(response.json())
```

### Python (SOCKS5)
```python
import requests

proxies = {
    'http': 'socks5://localhost:9050',
    'https': 'socks5://localhost:9050',
}

response = requests.get('https://httpbin.org/ip', proxies=proxies)
print(response.json())
```

### Node.js
```javascript
const axios = require('axios');
const { SocksProxyAgent } = require('socks-proxy-agent');

const agent = new SocksProxyAgent('socks5://localhost:9050');

axios.get('https://httpbin.org/ip', { httpsAgent: agent })
  .then(res => console.log(res.data));
```

## Verify Tor Connection

```bash
# Check if traffic is going through Tor
curl --proxy http://localhost:8118 https://check.torproject.org/api/ip

# Should return: {"IsTor":true, "IP":"..."}
```

## Ports

| Port | Protocol | Description |
|------|----------|-------------|
| 8118 | HTTP | Privoxy HTTP proxy → Tor |
| 9050 | SOCKS5 | Direct Tor SOCKS proxy |

## Notes

- First startup takes ~30 seconds for Tor to establish circuits
- IP rotation may take a few seconds to complete
- Some websites block Tor exit nodes
- For better anonymity, don't mix Tor and non-Tor traffic

## License

MIT
