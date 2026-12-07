# Ark SOS web

The Ark SOS phone app ([`../sos-mobile`](../sos-mobile/README.md)) as one web page, so judges and visitors can send an
SOS from any browser and watch it land on Ark Command. Same API (`shared/api/openapi.yaml`), same report rules as
`SosViewModel.kt`, same strings (copied from the Android `res/values*/strings.xml`), same four tabs: SOS, People, Needs,
Supplies. Plain HTML + JS, no build.

On the AWS host it is served at `https://<domain>/sos/` (`infra/cloud/build-site.sh` copies it) and calls `../v1`.

## Run locally
```bash
docker compose up broker sos-api            # the API on :8080
python3 -m http.server 8099 -d apps/sos-web  # http://localhost:8099/
```
On `localhost` it calls `http://localhost:8080/v1`; any other API: `?api=https://<domain>/v1`.

## Differences from the Android app
- Location: a demo spot near Beaufort, Sabah by default (inside the drone hubs' range); "My real location" uses the
  browser's GPS.
- No background location updates while help is on the way, and no notification.

## Test
Open it, hold the button, check the SOS appears on Ark Command (`#/fleet`) and the status steps advance.

shortcut: the strings are a copy of the Android ones; re-copy them when those change.
