FROM ubuntu:22.04

LABEL maintainer="Aadarsh"
LABEL description="Tor proxy with automatic IP rotation"

ENV DEBIAN_FRONTEND=noninteractive

# Install Tor and Privoxy
RUN apt-get update && apt-get install -y \
    tor \
    privoxy \
    curl \
    cron \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Create directories
RUN mkdir -p /var/run/tor /var/lib/tor /var/log/tor /etc/tor
RUN chown -R debian-tor:debian-tor /var/run/tor /var/lib/tor /var/log/tor

# Copy configuration files
COPY torrc /etc/tor/torrc
COPY privoxy.conf /etc/privoxy/config
COPY rotate-ip.sh /usr/local/bin/rotate-ip.sh
COPY entrypoint.sh /entrypoint.sh

# Make scripts executable
RUN chmod +x /usr/local/bin/rotate-ip.sh /entrypoint.sh

# Expose ports
# 8118 - HTTP proxy (Privoxy)
# 9050 - SOCKS5 proxy (Tor)
EXPOSE 8118 9050

# Health check
HEALTHCHECK --interval=60s --timeout=15s --start-period=30s \
    CMD curl --socks5 localhost:9050 --silent https://check.torproject.org/api/ip | grep -q "IsTor.*true" || exit 1

ENTRYPOINT ["/entrypoint.sh"]
