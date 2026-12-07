FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates iproute2 jq systemd \
    && rm -rf /var/lib/apt/lists/*

COPY bin/homelab-agent-amd64 bin/homelab-agent-arm64 /usr/local/bin/
COPY --chmod=0755 run.sh /usr/local/bin/homelab-monitor-run
ENTRYPOINT ["/usr/local/bin/homelab-monitor-run"]
