# Use cases

Each mission carries a `mode`: `gdex | relief | military`. The same drone and flight stack serve all three.

## 1. GDEX jungle last-mile (`gdex`)

Parcels to longhouses and interior villages where the last 20 km is too slow by road. The operator picks a start
and destination in Ark Command, plans a terrain-following route, and sends it to ARK-006. The drone flies in rain and
lands on ground or water. The fleet view runs 24 drones across six Sabah hubs with the dispatch optimiser's reason
for each pick.

Demo: GDEX page → Plan → Review → Send → watch Map, Chase and Onboard.

## 2. Disaster relief (`relief`)

A flood SOS arrives from Ark SOS with location, people, needs and medicines. Triage sets urgency and a water
landing when the landing spot is flooded. The dispatcher gets a 2 kg kit (water, ORS, baby formula, insulin, blankets)
and the sender gets an ETA and a reply in their language.

Demo: `curl` or the Android app sends the Malay flood SOS; it appears on the Fleet page; Dispatch to fleet.

## 3. Defence logistics (`military`)

Frontline resupply with threat zones. The terminal plans a bent route around the no-fly zones, checks payload,
range, weather, link and a second operator, then launches and flies home. It is unclassified exercise data for the
demo; the airframe is the same Ark-1 (Ark-1M is the 4 kg variant design in `hardware/ark-1m/`).

Demo: Defence page → select REQ-0412 → Plan route → second-operator box → Authorise launch.

## Common constraints

- Payload cap is 2 kg on the demo airframe; the mission planner refuses over-cap kits.
- The drone must finish or abort safely with no link. Manual control, hold, RTL and land are operator commands, not
  autonomy overrides.
- Hardware is designed and simulated only; there is no physical build.
