# Demo host config

Docker Compose overrides and Caddy config for the demo host. [`../aws/`](../aws/README.md) provisions the EC2 instance
and applies these on first boot; you rarely run them by hand.

| File | Purpose |
|---|---|
| `compose.yaml` | override for the root `compose.yaml`: adds Caddy, hides the broker and SOS API behind it |
| `Caddyfile` | HTTPS for `ARK_DOMAIN`: `/mqtt` → broker, `/v1` → SOS API, everything else → the static site |
| `build-site.sh` | builds the landing page, Ark Command and Ark SOS web into `site/` (git-ignored) with `wss://<domain>/mqtt` baked in |
| `mosquitto.conf`, `acl` | broker: anonymous watch-only, `operator` may command |
| `passwd` | created on the host from `operator_password`; git-ignored, never commit it |

Run by hand from the repo root (needs `ARK_DOMAIN` in `.env` and `infra/cloud/passwd`):
```bash
sh infra/cloud/build-site.sh <domain>
docker compose -f compose.yaml -f infra/cloud/compose.yaml up -d --build
```

Anyone with the link can **watch** (`https://<domain>/command/#/fleet`). Only a browser opened once with
`?key=<operator_password>` can **command** drones; the key is saved in that browser and removed from the address bar.

## Limits
- One shared operator password, no per-user accounts. Replace it with AWS IoT Core + Cognito once `infra/` CDK is built.
- A watch-only browser that presses a command button gets no error: the broker drops the message silently.
