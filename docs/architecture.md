# Architecture

Noah's Ark is an amphibious delivery drone with a cloud AI brain. Flight safety stays on the drone; the cloud
plans, dispatches, scores and reports.

## Topology

```
Ark SOS (Android) ─┐
SMS / WhatsApp ────┼─> API Gateway (local: backend/local-api) ─> Lambdas ─> DynamoDB / Timestream / S3
                   │        │                                        │
                   │        │                                        ├─ Bedrock (triage, kit, rationale, RAG)
                   │        └─ MQTT / WebSocket ─> Ark Command, Ark Care
Ark drone (SITL) <─┴─ IoT Core (local: Mosquitto) <─> edge/flight-bridge ─> ArduPilot
```

- **Ark SOS** posts a report with a location. `sos-triage` (Bedrock, keyword fallback) returns urgency, needs,
  people at risk and a water-landing flag.
- **Ark Command** shows the call on the Fleet page. Dispatching publishes a `mission#/$defs/request` on
  `fleet/orders`; the fleet sim picks a drone and flies it. The GDEX and Defence pages build a mission for ARK-006
  and send it through the flight bridge.
- **The drone** is the authority on flight. Every command is a request; the drone acks it and may refuse it. Manual
  control is a 10 Hz stick stream, not a command.
- **Ark Care** (planned) reads health verdicts and maintenance records. The predictive-maintenance model is already
  scoring flights through `health-monitor`.

## Topics and contracts

`shared/schemas/*.schema.json` is the source of truth for every message. `shared/api/channels.md` lists the MQTT
topics and `shared/api/openapi.yaml` the REST API. Generated TypeScript, Python and Kotlin types are never edited by
hand.

## Deployment shapes

| Shape | What runs | Where |
|---|---|---|
| Local demo | `compose.yaml` + Vite dev server | one laptop |
| AWS demo | the same stack on one EC2 host; web pages on GitHub Pages | `infra/aws/` |
| Oracle demo | the same stack on one free VM; web pages on GitHub Pages | `infra/cloud/` |
| AWS native target (planned) | API Gateway, Step Functions, Lambdas, IoT Core, Bedrock, data stores | `infra/` CDK, not built yet |

The local stack keeps the same topics and payloads as the AWS target. Services stand in for managed ones: Mosquitto
for IoT Core, `local-api` for API Gateway + Step Functions, `health-monitor` for a SageMaker endpoint.

## Safety boundaries

- The autopilot and the pontoon Lua script run unchanged in SITL. Water landing, abort and ditching are flown and
  checked in `simulation/results/`.
- AI output that drives a mission is validated against the JSON schemas before use.
- If Bedrock, weather or a link is unavailable, the demo degrades to keyword triage, template rationale, calm air
  and a safe hold rather than failing.
