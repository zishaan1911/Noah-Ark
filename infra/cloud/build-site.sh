#!/bin/sh
# Builds the web frontends (landing at /, Ark Command at /command/, Ark SOS web at /sos/) into infra/cloud/site for Caddy to serve.
# Run from the repo root on the host: sh infra/cloud/build-site.sh <domain>
set -eu
DOMAIN="${1:?usage: build-site.sh <domain>}"

docker run --rm -v "$PWD":/repo -w /repo/apps/operator-dashboard -e VITE_MQTT_URL="wss://$DOMAIN/mqtt" \
  node:22-slim sh -c 'npm ci && npm run build -- --base ./'

rm -rf infra/cloud/site
mkdir -p infra/cloud/site
cp -r apps/landing/index.html apps/landing/assets infra/cloud/site/
cp -r apps/operator-dashboard/dist infra/cloud/site/command
mkdir -p infra/cloud/site/sos && cp apps/sos-web/index.html infra/cloud/site/sos/
