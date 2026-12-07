# Configuration

Token, Host ID, and Worker URL are required. Paste the per-host token
into **Token**. **Host ID** must match the host registration in Homelab
Monitor. **Worker URL** is the base HTTPS URL of your Homelab Monitor Worker.

Disable **Protection mode** on the **Info** tab to collect Docker inventory,
metrics, and logs. Docker socket access is root-equivalent. With Protection
mode enabled, host metrics, the host journal, and Supervisor info are still
collected when available.

The host journal is read from a read-only mount. Inventory includes Home
Assistant Core, OS, and Supervisor versions. Add-on names are shown as slugs
derived from the Docker container names. Add-on display names and update
availability require Supervisor access beyond the default role.


## Container management

Set **Management** to on under **Configuration**, save, and restart the add-on.
The option defaults to off. Management requires `docker_api` and Protection
mode off, as Docker monitoring does. It exposes only `container.*` actions
through the Docker socket. Supervisor add-on lifecycle actions would require the
manager role and are unsupported.
