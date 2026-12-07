# Pitch

## Problem

In Sabah and Sarawak the last 20 km is often a river, a logging track or a flooded village. Parcels stall, and in a
flood the people who need medicine most are the hardest to reach. Helicopters are scarce and expensive; road
delivery stops at the water.

## Solution

An amphibious, all-weather delivery drone with an AI brain on AWS.

- **Ark-1** takes off from a hub, cruises at 17 m/s, and lands on ground or water. CO₂ pontoons inflate before a
  water touchdown; a failed tube aborts to a safe hold.
- **Ark SOS** is one hold-to-send button with location, four languages, and live ETA and kit.
- **Ark Command** plans, dispatches and flies the fleet, with GDEX, relief and defence pages. **Ark Care** (planned)
  scores drone health and grounds faulty units.
- **Ark Brain** uses Bedrock to triage multilingual SOS messages, plan a kit under the 2 kg cap, and explain each
  dispatch choice, with keyword and template fallbacks when Bedrock is unavailable.

## Why it wins (Best Logistics AI Solution)

1. **Real logistics, not a slide.** The demo flies ArduCopter SITL on the Ark-1 airframe with real terrain, wind,
   battery sag and the pontoon script. Water landing, one-tube failure, water take-off and ditching are recorded runs.
2. **AI at the right layer.** Bedrock handles language, triage and planning; flight safety stays onboard. Every AI
   output that drives a mission is schema-checked.
3. **Three customers, one fleet.** GDEX parcels (`gdex`), flood relief (`relief`) and frontline resupply (`military`)
   share the same airframe, contracts and dispatch optimiser.
4. **One-command deploy.** `tofu apply` brings up the whole demo on one AWS EC2 host behind HTTPS: web pages, broker,
   simulated fleet and SOS API, with Bedrock through the instance role.

## Business model

- GDEX: per-parcel last-mile fee on routes roads cannot serve, plus a hub subscription.
- Government and NADMA: relief contracts priced per mission, with the same fleet.
- Defence: Ark-1M resupply variant, sold as a design and integration package.

## Demo proof points

- Malay flood SOS → urgency 5 → 2 kg kit → dispatch → drone assigned with ETA.
- GDEX delivery planned and flown in Map, Chase and Onboard views.
- Defence resupply around threat zones with a two-person launch.
- Fleet of 24 drones with weather holds and predictive-maintenance grounding.
