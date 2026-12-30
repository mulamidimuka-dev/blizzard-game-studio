# Planetary traversal scale specification

Status: APPROVED REQUIREMENT / NOT IMPLEMENTED
Date: 2026-12-30
Project: ULTRA PLANET EXPLORER

## Locked interpretation

Each of the 50 planets must support at least 100,000,000 km of cumulative traversable journey distance. This is a cumulative route budget across the planet's explorable geography, not a planet diameter, radius, surface area, or claim that a single straight-line route spans that distance.

Minimum project-wide target: 50 x 100,000,000 km = 5,000,000,000 km of cumulative traversable route capacity.

The metric must be measured from generated, navigable route segments, not from fictional lore values or multiplying planet circumference by arbitrary factors.

## Runtime architecture required

1. Planet coordinate system
   - Store planet radius, geodetic latitude/longitude, altitude, biome and region identifiers in double-precision world coordinates.
   - Keep local render coordinates camera-relative / origin-rebased to avoid floating-point jitter.
   - Use deterministic seeded generation so the same planet and region regenerate identically.

2. Procedural geography
   - Generate spherical surface tiles using a cube-sphere or equivalent low-distortion planetary partition.
   - Each tile contains terrain height, biome, water, traversal classification, points of interest and resource distributions.
   - Use a deterministic road/trail/river/cave graph and explicit passability metadata.
   - Distinguish walkable, vehicle-accessible, flight-only, water and blocked segments.

3. Streaming and level of detail
   - Load tiles around the player and unload distant render assets.
   - Use hierarchical LOD, mesh simplification, impostors and pooled vegetation/props.
   - Keep simulation data separate from render meshes.
   - Never load an entire planet's geometry into mobile memory.

4. Persistent world changes
   - Store player-created structures, harvested resource deltas, discovered sites and quest state by planet + region + entity ID.
   - Save deltas, not regenerated base terrain.
   - Add versioned save schema and safe migration.

5. Cumulative traversal accounting
   - Record only distance travelled along validated navigable segments.
   - Use geodesic distance for surface movement and actual path length for caves/vehicles/flight.
   - Deduplicate route segments by stable segment ID so revisiting does not inflate the unique-route metric.
   - Track both unique traversable route capacity and player journey distance; report them separately.
   - Acceptance: generated navigation graph contains at least 100,000,000 km of unique valid traversable edges per planet, with reachability and no impossible discontinuities.

6. Mobile constraints
   - Adaptive render distance, frame budget, texture resolution and entity density.
   - Async generation with cancellation and bounded queues.
   - Hard memory budgets and graceful quality scaling.
   - No requirement to keep all planet simulation or render data resident.

## Validation gates

- Determinism: same seed + generator version yields same region metadata.
- Connectivity: route graph passes reachability / component checks.
- Distance: sum of unique valid edge lengths >= 100,000,000 km for every planet.
- Streaming: tile load/unload and origin rebasing tested during long-distance traversal.
- Persistence: region deltas survive app restart and generator version migration.
- Mobile: profile memory, frame pacing and loading stalls on representative Android hardware.
- Evidence: retain test reports and build artifacts; never mark a gate passed without CI evidence.

## Current implementation status

This file records the locked requirement and implementation design only. The existing project source has not yet been imported into this GitHub branch. The 100,000,000 km-per-planet requirement is NOT implemented or validated. No APK is claimed.
