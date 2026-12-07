#!/usr/bin/env bash
set -euo pipefail
umask 077

options=/data/options.json
if ! token=$(jq -er '.token | strings | select(test("[^[:space:]]"))' "$options" 2>/dev/null); then
    echo "Set the Homelab Monitor host token in the add-on Configuration before starting." >&2
    exit 1
fi
if ! host_id=$(jq -er '.host_id | strings | select(test("\\A[a-z0-9][a-z0-9_-]{0,62}\\z"))' "$options" 2>/dev/null); then
    echo "Invalid host_id in the add-on Configuration." >&2
    exit 1
fi
if ! worker_url=$(jq -er '.worker_url | strings | select(startswith("https://"))' "$options" 2>/dev/null); then
    echo "Set worker_url to an HTTPS URL in the add-on Configuration." >&2
    exit 1
fi

management=$(jq -c '.management == true' "$options")
allow_privileged=$(jq -c '.allow_privileged == true' "$options")
protected_containers=$(jq -c '.protected_containers // []' "$options")

shopt -s nullglob
journal_dir=/run/log/journal
for journal in /var/log/journal/*/*.journal; do
    if [[ -f "$journal" ]]; then
        journal_dir=/var/log/journal
        break
    fi
done

case "$(uname -m)" in
    x86_64) agent=/usr/local/bin/homelab-agent-amd64 ;;
    aarch64) agent=/usr/local/bin/homelab-agent-arm64 ;;
    *) echo "Unsupported architecture for Homelab Monitor Agent." >&2; exit 1 ;;
esac

token_tmp=$(mktemp /data/.token.XXXXXX)
config_tmp=
trap 'rm -f -- "$token_tmp" "${config_tmp:-}"' EXIT
config_tmp=$(mktemp /data/.config.XXXXXX)
printf '%s\n' "$token" > "$token_tmp"
unset token
jq -n --argjson management "$management" --argjson allow_privileged "$allow_privileged" \
    --argjson protected_containers "$protected_containers" --arg host_id "$host_id" \
    --arg worker_url "$worker_url" --arg journal_dir "$journal_dir" '{
    mode: "haos", worker_url: $worker_url, host_id: $host_id,
    token_file: "/data/token", management: $management, container_logs: true,
    allow_privileged: $allow_privileged, protected_containers: $protected_containers,
    docker_socket: "/run/docker.sock", journal_dir: $journal_dir
}' > "$config_tmp"
mv -fT -- "$token_tmp" /data/token
mv -fT -- "$config_tmp" /data/config.json
trap - EXIT
exec "$agent" -config /data/config.json
