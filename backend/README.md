# Ark Brain: Backend (AWS Lambda + Bedrock)

| Function | Purpose | Key services | Status |
|---|---|---|---|
| `sos-triage` | Parse multilingual SOS text into a structured request + urgency | Bedrock, rules fallback | implemented |
| `mission-planner` | Turn an SOS into a 2 kg supply kit | Bedrock + knapsack | implemented |
| `dispatch-agent` | Choose drone, hub, route; weather & no-fly aware | Bedrock rationale, optimiser | implemented |
| `health-monitor` | Score a finished flight and ground or watch the drone | scikit-learn model | implemented |
| `telemetry-ingest` | Ingest drone telemetry from IoT Core into Timestream | IoT Core, Timestream | planned |
| `maintenance-assistant` | RAG over manuals and repair logs | Bedrock Knowledge Bases | planned |
| `report-writer` | Mission summaries, NADMA sitreps, GDEX & military reports | Bedrock | planned |

`local-api/` is the offline stand-in for API Gateway + Step Functions: it validates the report, calls `sos-triage`,
stores the SOS and publishes it on MQTT. `knowledge-base/` is where the RAG source docs will go.

The demo deploy path is the local stack or the one free VM in `../infra/cloud/`; the AWS CDK is not built yet.
