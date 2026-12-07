# Homelab Monitor Agent

Reports Home Assistant OS host metrics, inventory, and logs to Homelab Monitor.
Use a per-host token for a dashboard host registered with kind `haos`. See the
**Documentation** tab for configuration and permissions.


## Container management

Set **Management** to on under **Configuration**, save, and restart the add-on.
The option defaults to off. Management requires `docker_api` and Protection
mode off, as Docker monitoring does. It exposes only `container.*` actions
through the Docker socket. Supervisor add-on lifecycle actions would require the
manager role and are unsupported.
