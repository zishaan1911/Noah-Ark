# AI integration

Every AI call is optional for safety and for the offline demo: if Bedrock or AWS is unavailable, a deterministic
fallback runs.

| Where | Model / service | Code | Fallback |
|---|---|---|---|
| SOS triage | Bedrock Converse, `prompts/triage.v1.md` | `backend/functions/sos-triage/` | `rules.py` keyword triage (English + Malay) |
| Relief kit | Bedrock Converse, `prompts/kit.v1.md`, then a knapsack under 2 kg | `backend/functions/mission-planner/` | a standard kit with a warning |
| Dispatch reason | Bedrock Converse, `prompts/dispatch-rationale.v1.md` | `backend/functions/dispatch-agent/bedrock.py` | the optimiser's template rationale |
| Drone health | scikit-learn fault classifier, remaining-life regressor, anomaly detector | `ml/predictive-maintenance/`, `backend/functions/health-monitor/` | no verdict unless the models load |

## How it is wired

- `sos-triage` validates the Bedrock reply against `$defs/triage` before it is stored; an off-schema reply is
  treated as a failure and the rules run.
- `mission-planner` packs the model's candidate items in plain Python. The model weighs and ranks; it never does the
  arithmetic, so a kit cannot exceed the cap. The local dashboard repeats the same rules in
  `apps/operator-dashboard/src/lib/kit.ts` so the demo works without AWS.
- `health-monitor` scores each finished flight from streamed fields only and publishes a `watch` or `ground` verdict.
  The fleet sim then skips a grounded drone.
- The dashboard validates every telemetry, event, command and mission against the shared schemas with ajv before it
  is used.

## Configuration

Set `BEDROCK_MODEL_ID` and `AWS_REGION` (and AWS credentials) to enable Bedrock. The root `.env` is passed to
`sos-api` by `compose.yaml`; the Lambdas read the same variables in AWS. Without them the demo uses the fallbacks.

## Planned, not built

- `maintenance-assistant` RAG over manuals and repair logs (Knowledge Base is empty).
- `report-writer` mission summaries and NADMA sitreps.
- Water-landing classifier, rain-robust sensor fusion and flood-demand forecast (`ml/` placeholders).
- Onboard perception and the offload manager (`edge/` placeholders). Flight safety already runs onboard; these add
  perception and the onboard/cloud split.

## Guardrail

AI never commands the flight controller directly. It proposes a triage, a kit, a rationale or a verdict; the
operator or the deterministic planner turns that into a schema-valid mission, and the autopilot stays the authority
on flight.
