**Status:** DOCUMENTED / PROPOSED BASELINE. Detailed balance and launch content remain open.

## 1. Content taxonomy

All content receives a stable ID, category, civilization, rarity/tier where applicable, unlock source, prerequisites, reward table, localization keys, asset references, audio references, license/provenance and availability window.

## 2. Hero specification template

Identity/origin; combat role; difficulty; silhouette; weapon; base attack; passive; 2–3 active skills; ultimate; movement/traversal; cooldown/cost/range; counterplay; team synergies; mastery track; story chapter; voice and animation list; cosmetics; VFX/SFX hooks; accessibility/readability notes. Every hero must have a distinct gameplay function, not merely different statistics.

## 3. Enemy and boss template

Faction; behavior archetype; threat role; attack telegraphs; defensive windows; movement; arena interactions; resistances; status effects; phase transitions; failure recovery; co-op scaling; reward pool; lore; audio signature. Boss phases must be learnable and fair, not damage sponges.

## 4. Mission template

Briefing; location; recommended power band; party size; objective sequence; optional objectives; enemy composition; checkpoints; fail conditions; revive rules; boss/elite; extraction/finish; reward table; story outcome; replay modifiers; estimated duration. Avoid difficulty spikes and ensure rewards match effort.

## 5. Racing content template

Vehicle class; handling profile; acceleration/top speed/grip/boost; steering model; track length and width; corner types; elevation; hazards; checkpoints; shortcut policy; reset zones; AI difficulty; lap count; assist rules; scoring; penalties; reward; accessibility. Race tracks must be readable on small screens.

## 6. Economy principles

Separate gameplay power from cosmetic collection. No paid competitive stat advantage. No randomized paid loot or gambling-like reward mechanics. Clearly disclose price, contents and eligibility. Reward cadence and currencies remain unbalanced until playtest data exists. Avoid FOMO pressure; event rewards should have transparent availability and return policy.

## 7. Progression model

Hero Resonance: hero-specific mastery and skill unlocks.
Quantum Relics: build customization with readable trade-offs.
Groove Matrix: horizontal specialization, not mandatory grind.
Star Evolution: long-term milestones.
Idol Bond / Personal Legend: story and relationship progression.
Garage Dynasty: vehicle mastery and tuning.
Mecha Workshop: frame/module progression.
Dynasty Rank: account-wide milestones.
Progression must be earnable through multiple activity types and not require excessive repetition.

## 8. Difficulty and balance

Difficulty bands: onboarding, standard, advanced, expert. Communicate enemy threat and objective changes. Boss difficulty scales by mechanics and pacing, not only inflated health. Provide practice, readable telegraphs, accessibility assists and post-failure guidance. Competitive modes normalize gear/stat effects.

## 9. Content localization

Initial source language proposed: French and English-ready architecture. Final shipped languages, voice-over and text scope require approval. Use localization keys, pluralization, variable-safe strings, font fallback and UI expansion testing. Do not bake text into textures except approved diegetic art.

## 10. Data validation

Automated checks must catch duplicate IDs, missing references, invalid unlock dependencies, empty localization keys, missing assets/audio, invalid reward ranges and broken progression graphs.