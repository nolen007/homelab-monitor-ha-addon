# Homelab Monitor add-on for Home Assistant OS

Runs the Homelab Monitor agent on Home Assistant OS. It reports host metrics, the host journal, Home Assistant, OS and Supervisor
versions, and the Docker containers (including add-on containers) to a Homelab
Monitor Worker.

## Install

1. In Home Assistant go to **Settings → Add-ons → Add-on store → ⋮ → Repositories**.
2. Paste this repository's URL and select **Add**.
3. Open **Homelab Monitor Agent** in the store and select **Install**.
4. Open the **Configuration** tab and set **Token** (your host token), **Host ID**
   (the host name registered in your dashboard) and **Worker URL** (your Worker's
   HTTPS base URL). None of them has a default. Save.
5. On the **Info** tab, turn **Protection mode** off. Without it the add-on cannot
   read the Docker socket, so container and add-on metrics are missing.
6. Select **Start**, then check that the host reports in your Homelab Monitor dashboard.

## What it can access

| Setting | Why |
| --- | --- |
| `host_network` | host network counters and listening ports |
| `journald` | read-only host journal for log shipping |
| `docker_api` | container list, stats and logs (needs Protection mode off; this is root-equivalent through the Docker socket) |
| `hassio_api`, role `default` | read-only `/…/info` endpoints: versions and host disk usage |

Not requested: manager or admin Supervisor role, `host_pid`, `full_access`,
extra capabilities, folder maps, ingress, exposed ports.

The token is stored in the add-on's private `/data` folder with mode 0600 and
is never logged. Revoke or rotate it per host in the dashboard.

The agent binaries in `homelab_monitor_agent/bin` are static Go builds of the
Homelab Monitor agent for amd64 and arm64.


## Container management

Set **Management** to on under **Configuration**, save, and restart the add-on.
The option defaults to off. Management requires `docker_api` and Protection
mode off, as Docker monitoring does. It exposes only `container.*` actions
through the Docker socket. Supervisor add-on lifecycle actions would require the
manager role and are unsupported.
