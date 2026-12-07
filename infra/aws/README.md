# AWS demo host (Terraform / OpenTofu)

One EC2 instance runs the whole demo on AWS: the backend stack from the root `compose.yaml` plus the web frontends
(landing page at `/`, Ark Command at `/command/`), all behind one Caddy HTTPS endpoint.
Bedrock is called with the instance role, so no AWS keys are written to `.env`.

```
Browser ───https://<domain>/  (landing, /command/)  + wss://<domain>/mqtt──┐
Ark SOS (Android) ─────────────────────────────────https://<domain>/v1────┤
                                                                           v
EC2: Caddy (HTTPS) -> static site, Mosquitto, sos-api, sim, fleet, health, gateway
        └── IAM instance role -> Bedrock (triage, kit, rationale)
```

## What it creates

| Resource | Purpose |
|---|---|
| VPC, public subnet, IGW, route table | isolated network, no default-VPC dependency |
| Security group | 22 from your CIDR, 80 and 443 from anywhere |
| EC2 `t3.medium`, Ubuntu 24.04, 30 GB gp3 | runs the compose stack |
| Elastic IP | stable address for DNS and the HTTPS certificate |
| IAM role + instance profile | `bedrock:InvokeModel`, `bedrock:Converse`, streaming variants |
| Key pair | SSH from your public key |

No S3 or CloudFront: Caddy serves the built frontends from the same host, so the dashboard and broker share one
origin and certificate.

## Apply

```bash
cd infra/aws
cp terraform.tfvars.example terraform.tfvars   # fill in operator password and your SSH CIDR
tofu init
eval "$(aws configure export-credentials --format env)"   # after `aws login`: the provider can't read its session
tofu apply
```

First boot installs Docker, clones the repo (`repo_branch`, default `main`: push your changes there first), creates the
broker password, trains the health model, builds the frontends (`infra/cloud/build-site.sh`), builds the SITL image
and starts the stack. Follow it with `tofu output setup_log` and wait for `NOAH ARK READY` (10–20 minutes; the
SITL image downloads on x86, the model training is the rest).

Then open `tofu output -raw site_url` and build the phone app against the API:

```bash
cd apps/sos-mobile
./gradlew assembleDebug -PapiUrl="$(cd ../../infra/aws && tofu output -raw api_url)"
```

Open Ark Command once with the operator key:

```
https://<domain>/command/?key=<operator_password>#/fleet
```

## Domain

- Default: `<elastic-ip>.nip.io`, HTTPS via Let's Encrypt, no domain needed.
- DuckDNS: set `domain = "<sub>.duckdns.org"` plus `duckdns_subdomain` and `duckdns_token`; the VM updates the
  record on boot.
- Own domain: set `domain` and point an A record at `tofu output public_ip`.

## Update / destroy

```bash
# new code on main
ssh ubuntu@<ip> 'cd Noah-Ark && sudo git pull && sudo sh infra/cloud/build-site.sh <domain> \
  && sudo docker compose -f compose.yaml -f infra/cloud/compose.yaml up -d --build'

# tear everything down (the Elastic IP and instance are released)
tofu destroy
```

`user_data_replace_on_change = true`: changing the setup script or operator password replaces the instance.

## Cost

EC2 `t3.medium` 24/7 is about $30/month plus ~$2.40 for 30 GB gp3; stop the instance when not demoing. Bedrock is
covered by your credits. The Always Free tier does not cover a 24/7 `t3.medium`.

## Native target (later)

This module is the lift-and-shift step. When the serverless stack is built, the mapping is:

| Today on the host | Native AWS | Code work |
|---|---|---|
| Mosquitto | IoT Core | Browser auth: SigV4 via Cognito, or API Gateway WebSocket |
| `local-api` | API Gateway + Step Functions | DynamoDB store, `sos-flow` state machine |
| `sos-triage`, `mission-planner`, `dispatch-agent` | Lambda | already Python handlers; package and deploy |
| `telemetry-ingest`, `maintenance-assistant`, `report-writer` | Lambda + Bedrock KB | not implemented yet |
| SITL, gateway, fleet, health | ECS Fargate | already containerised; VPC task networking |
| Health model | Lambda container (or SageMaker) | package `model.joblib` |
| Caddy static site | S3 + CloudFront (or Amplify Hosting) | `build-site.sh` output, synced to a bucket |

## Limits

- One shared operator password; no per-user accounts. Replace with IoT Core + Cognito when the native stack exists.
- User-data contains the operator password and optional DuckDNS token, so both are visible to root on the host.
  Use SSM Parameter Store if that matters.
- The serverless target (API Gateway, Step Functions, IoT Core, Timestream, SageMaker) is not built; this module is
  the lift-and-shift step that runs the code that already exists.
