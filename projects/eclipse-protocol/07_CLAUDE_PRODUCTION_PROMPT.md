# ECLIPSE PROTOCOL — SINGLE MASTER PRODUCTION PROMPT
## BGS · PLUS ULTRA · V1 → V4 · AUTHORITATIVE EXECUTION BRIEF

**Copier-coller ce document entier dans l'agent de production.** Il remplace les anciens prompts séparés 07/08/09 pour le pilotage de la production. Les documents 01–06 restent les spécifications détaillées de référence.

## 0. MISSION

Tu es l'agent principal de production d'ECLIPSE PROTOCOL pour Blizzard Game Studio. Tu dois commencer la production immédiatement, fermer les lacunes documentaires, construire le jeu en quatre versions cumulatives et livrer des preuves vérifiables. Ne réponds pas par un simple plan : exécute les tâches réalisables dans le dépôt, crée les fichiers manquants, implémente, lance les workflows disponibles et rapporte exactement les résultats.

**Dépôt :** https://github.com/mulamidimuka-dev/blizzard-game-studio  
**Dossier projet :** https://github.com/mulamidimuka-dev/blizzard-game-studio/tree/main/projects/eclipse-protocol

## 1. LECTURE OBLIGATOIRE

Lire intégralement, dans cet ordre :
1. [README](README.md)
2. [Master GDD](01_MASTER_GDD.md)
3. [UX/UI Interface Bible](02_UX_UI_INTERFACE_BIBLE.md)
4. [Animation, VFX & Audio Bible](03_ANIMATION_VFX_AUDIO_BIBLE.md)
5. [Art, Characters & World Bible](04_ART_CHARACTERS_WORLD_BIBLE.md)
6. [Technical Design](05_TECHNICAL_DESIGN.md)
7. [Production, QA & Release](06_PRODUCTION_QA_RELEASE.md)
8. [Reconstruction LOT 001–015](10_LOT_001_015_RECONSTRUCTION.md)
9. [Benchmark Protocol](11_ENGINE_BENCHMARK_PROTOCOL.md)
10. [Four-Version Roadmap](12_FOUR_VERSION_ROADMAP.md)

Liens directs :
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/01_MASTER_GDD.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/02_UX_UI_INTERFACE_BIBLE.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/03_ANIMATION_VFX_AUDIO_BIBLE.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/04_ART_CHARACTERS_WORLD_BIBLE.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/05_TECHNICAL_DESIGN.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/06_PRODUCTION_QA_RELEASE.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/10_LOT_001_015_RECONSTRUCTION.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/11_ENGINE_BENCHMARK_PROTOCOL.md
- https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/12_FOUR_VERSION_ROADMAP.md

## 2. DECISIONS LOCKED FOR THIS PRODUCTION

- Product experience: HYBRID. A complete autonomous solo campaign is the primary experience; multiplayer is optional and must not block solo.
- Mecha assignment: HYBRID. Every confirmed pilot has a signature mecha and can unlock/pilot other compatible mechas.
- Main loop: one player-controlled pilot on foot ↔ deploy/pilot mecha ↔ return to pilot.
- Do not require a three-operator squad as the central gameplay loop.
- Preserve the established world canon: year 2189, ECLIPSE, NULLBORN, HELIOS DIRECTIVE, ECLIPSE unit, ORION, NEW EDEN, WHITE VEIL, ABYSS-9, RED FRONTIER, HELIOS ARC, NULL SECTOR.
- Preserve known names XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL and VEIL NOCHTAR. Do not invent their canon roles or biographies.
- Engine is not yet selected. Godot 4 and Babylon.js are candidates until the benchmark provides reproducible evidence.
- Target device for physical validation: TECNO Spark 40, Android 15, 4 GB RAM, Mali-G52 MC2, 720×1600. Do not claim device validation unless actually run on it.

## 3. CLOSE THE DOCUMENTATION GAP

The historical LOT 001–015 source files were not located during the current audit. The new LOT register is therefore a **reconstructed working baseline**, not a claim that original files were recovered. Keep historical approvals separate from current revision approvals. For each LOT:
- preserve the historical status only as historical metadata;
- mark the reconstructed scope DOCUMENTED / RECONSTRUCTED;
- map KEEP / ADAPT / SUPERSEDE / OPEN;
- write acceptance criteria, dependencies, tests and evidence;
- create a revision entry whenever current HYBRID pilot–mecha decisions alter prior architecture;
- never backdate approval or claim an original source was found.

Do not wait indefinitely for missing historical files. Start V1 using this reconstructed baseline, keep uncertain lore isolated in data and label assumptions. If original source files later appear, reconcile them without silently overwriting history.

## 4. FIRST PLAYABLE PAIR: SELECTED DEVELOPMENT DEFAULT

To remove the empty-start blocker, use the following stable development IDs immediately:
- **Pilot:** `PILOT-01`, working callsign **VANGUARD**.
- **Signature mecha:** `MECHA-01`, working callsign **AEGIS**.
- This is a production starter pair, not an assertion that these names or biographies are already part of the established story canon. Keep display names, lore, voice, faction and unlock conditions in data so they can be reconciled later.
- VANGUARD: readable athletic sci-fi pilot silhouette, practical combat suit, distinct helmet/visor, modular personal equipment, expressive face rig when feasible. Avoid generic anime placeholder design; produce front/side/back turnaround and material sheet before final asset.
- AEGIS: original medium-heavy versatile humanoid mecha, clear head/torso/shoulder/arm/leg articulation, visible cockpit access, readable weapon hardpoints, grounded mechanical locomotion, signature deployment/return animations. Do not copy another game's design.
- Initial class: ASSAULT as a temporary gameplay class for the first playable slice. It is a prototype classification, not the final class balance decision.
- Create concept sheets and blockout/greybox assets first. Final PBR models must follow approved silhouettes, rig specifications and technical budgets. Never present a blockout as final art.
- If an original canonical pilot/mecha pairing is found in recovered sources, compare it against this starter pair and migrate only with an explicit traceable decision. Do not rename or rewrite canon silently.

## 5. ENGINE SELECTION: NO GUESSING

Execute LOT-001 benchmark for Godot 4 and Babylon.js using equivalent scene complexity, assets, camera, resolution, lighting, animation and workload. Produce:
- benchmark harness and reproducible instructions;
- actual device/browser/runtime/build identifiers;
- repeated frame-time/FPS samples, memory, loading, thermal and stability observations;
- Android packaging feasibility and build size;
- rigged character/mecha animation feasibility;
- rendering, tooling, asset pipeline and iteration cost comparison;
- raw logs and a signed-off decision report.

Use actual TECNO Spark 40 measurements when available. If physical hardware access is unavailable, mark the physical test PENDING, run only clearly labelled desktop/browser/CI tests, and do not falsely select a winner based on simulated data. Prepare V1 engine-agnostic specifications and benchmark scenes while the physical test is pending. Select the engine only after evidence and record the decision in the repository.

## 6. FOUR CUMULATIVE VERSIONS

Follow [12_FOUR_VERSION_ROADMAP.md](12_FOUR_VERSION_ROADMAP.md). The non-negotiable interpretation:
- **V1 FOUNDATION:** project foundation, engine benchmark/harness, data schemas, input/camera/state architecture, pilot/mecha production starter pair, test arena, CI checks. It may be a foundation build, but must not be mislabelled as a playable game.
- **V2 PLAYABLE BASE:** a real playable base, not a menu mockup. The player can move and control VANGUARD, enter a test mission, fight at least one enemy archetype, deploy AEGIS, pilot it with distinct controls, return to the pilot, complete an objective, receive results and save/load progress. Include touch controls, HUD, pause/settings and a repeatable Android build when toolchain permits. This is the first mandatory playable milestone.
- **V3 VERTICAL SLICE:** polished representative chapter with hub/hangar, one complete mission, a distinct environment, multiple enemy behaviors, one boss encounter, cinematic beats, progression, audio/VFX, high-quality pilot/mecha assets and measured performance.
- **V4 EXPANDED RELEASE CANDIDATE:** expanded solo campaign foundation, multiple missions/regions, more pilots/mechas/content, robust save/migration, accessibility, optimization, QA matrix, final Android package and optional multiplayer prototype only if core solo is stable and network feasibility is proven.

Every version must build on the previous one. No rewrite-from-scratch that discards validated systems. Tag versions and maintain release notes, known issues, test reports and artifact hashes.

## 7. PLUS ULTRA QUALITY REQUIREMENTS

- Distinct, responsive pilot and mecha handling; transition is a robust state transaction covering input, camera, HUD, audio listener, targeting and animation.
- Strong third-person camera, aim/lock-on, dodge/defense, readable enemy telegraphs and responsive hit feedback.
- Enemy archetypes with different behaviors, elite variants and phase-based boss.
- Mecha resources: armor/integrity, energy/heat, weapons, abilities and disabled/damaged states.
- Mission system with primary/secondary objectives, checkpoints, extraction/results and rewards.
- Hub and hangar with 3D inspection, pilot/mecha selection, modules, upgrades and saved loadouts.
- Data-driven pilot/mecha/weapon/ability/enemy/mission definitions; stable IDs and versioned schemas.
- Original art direction: dark ink/navy foundation, restrained ice/cyan accents, HELIOS gold, NULL violet and alert coral. Do not make every surface neon.
- Real rigged 3D PBR characters, articulated mechas, cockpit, environment kits, LODs, collision, animation events and provenance manifests. No primitive final assets.
- Touch-first Android controls, configurable sensitivity, scalable HUD, safe-area support, accessibility and graphics presets.
- Save system with atomic writes, backups, schema migration and corruption recovery.
- Performance: LOD, culling, pooling, texture compression, streaming, adaptive effects/resolution when supported, thermal-aware quality.
- Solo campaign remains functional offline after required content is installed.
- Multiplayer stays isolated behind optional modules and is not a blocker for V2/V3.

## 8. PRODUCTION EXECUTION RULES

1. Inspect the current repository before writing; preserve useful work.
2. Create a task board/checklist in the repository using the LOT IDs and V1–V4 gates.
3. Implement in small, coherent commits.
4. Run automated validation after each meaningful change.
5. Use GitHub Actions for builds that the repository and available runners can genuinely support.
6. If a dependency, SDK, secret, device or external asset is unavailable, document the blocker and complete all independent work.
7. Never fabricate files, assets, test output, benchmark numbers, APKs, checksums or device validation.
8. Every artifact link must point to an actual committed file or verified build artifact.
9. Record status with evidence: DOCUMENTED, IMPLEMENTED, BUILD SUCCEEDED, TESTED, VALIDATED, DELIVERED or SUPERSEDED.
10. A commit is not a build; a CI build is not physical device validation.
11. Do not stop after writing documentation. After the audit, proceed to the highest-priority executable V1 task and continue toward V2.
12. If an action genuinely requires owner input, isolate it as a clearly described decision request and continue all non-dependent tasks.

## 9. REQUIRED FIRST RESPONSE AND CONTINUOUS REPORTING

After reading the repository, report only:
- files and assets actually found;
- missing sources and assumptions;
- LOT register status;
- selected starter pair and its provisional/canon status;
- benchmark status and evidence;
- V1 tasks completed and next concrete implementation task;
- exact commit/build/test evidence.

Then work. Do not return another generic roadmap in place of implementation. The first playable target is V2, and V2 must satisfy the playable-base definition above.

**ECLIPSE PROTOCOL — ONE GAME, FOUR CUMULATIVE VERSIONS, PLUS ULTRA.**


---

## Annexes opérationnelles obligatoires

# ECLIPSE PROTOCOL — LOT 001 À LOT 015
## Registre reconstruit de production · Baseline de travail

> **Avertissement de provenance :** les fichiers historiques originaux LOT 001–015 n'ont pas été retrouvés lors de l'audit courant. Ce document reconstruit un registre opérationnel à partir des décisions disponibles et du dossier V2.0. Il ne prétend pas être une copie des originaux. Les approbations historiques restent des métadonnées historiques et ne valent pas approbation automatique de cette révision.

## Statuts et règles
- Historique rapporté : LOT 002 architecture antérieure approuvée ; LOTs 003–015 spécifications antérieures approuvées ; LOT 001 protocole de benchmark approuvé, benchmark physique non exécuté.
- Révision présente : RECONSTRUCTED / DOCUMENTED, en attente d'approbation formelle des changements affectant les LOTs.
- Les anciennes décisions incompatibles avec le loop pilote–mécha sont ADAPT ou SUPERSEDE après traçabilité, jamais supprimées silencieusement.
- Chaque LOT a un propriétaire de travail (rôle), dépendances, livrables, critères d'acceptation et preuves.

## LOT 001 — Benchmark moteur et faisabilité plateforme
**Objectif :** comparer Godot 4 et Babylon.js sur un workload équivalent et choisir le moteur sur preuves.  
**Dépendances :** aucune ; bloque le verrouillage moteur et la production technique dépendante.  
**Livrables :** protocole, harness, scènes équivalentes, mesures répétées, logs bruts, rapport comparatif, décision.  
**Mesures :** frame-time p50/p95/p99, FPS, mémoire, chargement, stabilité, thermals, taille build, Android export, qualité animation/rig, outillage.  
**Acceptation :** répétitions documentées sur TECNO Spark 40 réel si disponible ; environnement/version/conditions conservés ; écarts expliqués ; aucune mesure simulée présentée comme mesure physique.  
**Statut :** protocole historique rapporté approuvé ; test physique PENDING ; moteur NON SÉLECTIONNÉ.

## LOT 002 — Architecture générale et gouvernance technique
**Objectif :** architecture modulaire centrée pilote unique, mécha pilotable, campagne solo autonome et réseau optionnel.  
**Livrables :** diagrammes, modules, frontières, flux de données, ADR, stratégie de versioning.  
**Acceptation :** contrôleurs découplés ; un seul contexte d'input actif ; systèmes solo sans service réseau ; modules optionnels isolés ; dépendances documentées.  
**Historique :** approbation d'une version antérieure rapportée ; révision requise pour le nouveau loop.

## LOT 003 — Contrôle du pilote, locomotion et caméra
**Objectif :** déplacement tactile à la troisième personne, orientation, course, esquive, interaction et caméra.  
**Livrables :** contrôleur pilote, mapping clavier/manette/touch, caméra, tuning data, tests de mobilité.  
**Acceptation :** commandes cohérentes, pas de blocage d'input, caméra stable, collisions prévisibles, safe areas tactiles et sensibilité configurable.

## LOT 004 — Identité pilote et premier personnage jouable
**Objectif :** établir le pipeline pilote et le premier personnage jouable VANGUARD / PILOT-01 comme identité de développement provisoire.  
**Livrables :** fiche, silhouette, turnaround, matériaux, rig, animations locomotion/combat/interaction/pilotage, portrait et icône.  
**Acceptation :** rig testable, proportions cohérentes, clipping critique absent, états d'animation complets, budget mobile et provenance asset.  
**Canon :** VANGUARD est un callsign de production temporaire, pas un personnage historique confirmé.

## LOT 005 — Mécha signature et contrôleur
**Objectif :** premier mécha jouable AEGIS / MECHA-01, classe de prototype ASSAULT.  
**Livrables :** concept, silhouette, turnaround, pièces articulées, cockpit, hardpoints, rig mécanique, locomotion, arme prototype et contrôleur.  
**Acceptation :** déplacements différenciés du pilote, inertie lisible, animations de pas/rotation/impact/déploiement, cockpit et points d'attache cohérents, budgets mobile.  
**Canon :** AEGIS est un nom de développement provisoire, non un canon retrouvé.

## LOT 006 — Transition pilote ↔ mécha
**Objectif :** transfert fiable entre états de contrôle.  
**Livrables :** Transition Manager, états, animations, caméras, HUD, audio listener, ciblage, récupération d'erreur.  
**Acceptation :** transition dans les deux sens sans input perdu, double contrôleur actif, caméra cassée, softlock ou corruption de mission ; interruption et rollback testés.

## LOT 007 — Combat, armes, capacités et ressources
**Objectif :** combat lisible à pied et en mécha.  
**Livrables :** ciblage, attaque, esquive/défense, dégâts abstraits, capacités, cooldowns, énergie/chaleur, feedback VFX/audio, tuning data.  
**Acceptation :** feedback d'impact lisible, règles déterministes testées, valeurs centralisées, équilibre initial documenté, aucune valeur dispersée dans l'UI.

## LOT 008 — IA ennemie, élites et boss
**Objectif :** comportements ennemis différenciés et combat de boss.  
**Livrables :** perception, navigation, états IA, télégraphes, attaques, récupération, élites et boss à phases.  
**Acceptation :** chaque archetype se distingue, télégraphes lisibles, budgets CPU mesurés, comportement stable et difficulté réglable.

## LOT 009 — Campagne, missions et narration interactive
**Objectif :** boucle mission complète en solo.  
**Livrables :** briefing, objectifs principaux/secondaires, checkpoints, extraction, résultats, récompenses, sauvegarde et codex.  
**Acceptation :** mission démarrable, terminable et rejouable hors multijoueur ; reprise checkpoint ; objectifs persistants ; récompenses non dupliquées.

## LOT 010 — Monde, régions et environnements
**Objectif :** pipeline d'environnements et première arène de test puis régions canoniques.  
**Livrables :** kit modulaire, terrain, collisions, éclairage, navigation, streaming, ambiance et optimisation.  
**Acceptation :** échelle pilote/mécha cohérente, navigation fonctionnelle, chargement/déchargement sûr, LOD/culling et budgets documentés.

## LOT 011 — Progression, hangar et personnalisation
**Objectif :** progression séparée pilote/mécha, déblocages et configurations.  
**Livrables :** hub/hangar, inspection 3D, inventaire, modules, upgrades, loadouts, maîtrise, collection et persistance.  
**Acceptation :** choix et modifications sauvegardés, compatibilité déclarative, aperçu correct, économie sans duplication ni softlock.

## LOT 012 — UX/UI, HUD et accessibilité
**Objectif :** parcours utilisateur complet, interfaces pilote et mécha distinctes.  
**Livrables :** navigation, menu, briefing, hangar, mission HUD, pause, résultats, paramètres, touch UI, accessibilité.  
**Acceptation :** chaque contrôle a une fonction ; états loading/empty/error/locked ; lisibilité à 720×1600 ; safe areas ; tailles et contraste testés.

## LOT 013 — Art direction, assets et pipeline 3D
**Objectif :** identité visuelle originale et pipeline PBR riggé.  
**Livrables :** art bible, concepts, turnaround, modèles, UV, textures, rigs, LOD, collision, manifest de provenance/licence.  
**Acceptation :** aucun placeholder dans les livrables finaux ; formats et échelles normalisés ; licences vérifiées ; qualité adaptée au budget mobile.

## LOT 014 — Animation, VFX et audio
**Objectif :** donner poids, lisibilité et identité au monde et aux machines.  
**Livrables :** locomotion, combat, transitions, cockpit, dégâts, VFX, impacts, UI audio, ambiance, musique adaptative.  
**Acceptation :** events synchronisés, mix lisible, effets scalables, pas de saturation visuelle, performance mesurée.

## LOT 015 — QA, performance, sauvegarde, CI/CD et livraison
**Objectif :** livrer des versions cumulatives reproductibles et vérifiables.  
**Livrables :** tests unitaires/intégration/scénarios, profiling, sauvegarde/migration, workflows GitHub Actions, APK si toolchain disponible, release notes, SHA-256.  
**Acceptation :** build réel réussi, artefact téléchargeable vérifié, tests rapportés, limites connues, hash calculé sur l'artefact réel, validation physique distincte.

## Matrice des dépendances
- LOT 001 → sélection moteur et verrouillage technique.
- LOT 002 → tous les LOTs techniques.
- LOT 003 + 004 + 005 → LOT 006.
- LOT 006 + 007 + 008 + 010 → mission jouable LOT 009.
- LOT 011 + 012 + 013 + 014 → qualité et complétude de la boucle.
- LOT 015 → validation et livraison de chaque version.

## Ordre de travail par version
- V1 : LOT 001 (harness), 002, 003 (base), 004 (starter), 005 (starter), 006 (prototype), 010 (arène grise), 012 (HUD prototype), 015 (CI de base).
- V2 : LOT 003–007, 009, 010, 012, 015 ; première base réellement jouable.
- V3 : approfondir LOT 004–014 ; vertical slice complète.
- V4 : approfondir LOT 001–015, campagne étendue, optimisation et release candidate.

## Décision de continuité
Toute donnée de lore non réconciliée doit être isolée dans des fichiers data éditables et signalée OPEN. La direction pilote unique + mécha est la règle du gameplay principal. Les éléments d'escouade antérieurs peuvent survivre comme personnages secondaires, alliés narratifs ou contenus optionnels s'ils restent compatibles.


---

# LOT 001 — ENGINE BENCHMARK & PLATFORM DECISION PROTOCOL
## Godot 4 vs Babylon.js · ECLIPSE PROTOCOL

**Statut :** protocole reconstruit/documenté ; exécution physique PENDING ; aucun moteur sélectionné. Ce document ne prétend pas être le fichier historique original.

## 1. Objectif
Choisir le moteur du projet sur la base d'un test reproductible correspondant au gameplay pilote–mécha, à l'ambition 3D et à la cible Android. Les candidats initiaux sont Godot 4 et Babylon.js. Aucun candidat ne reçoit de préférence automatique.

## 2. Conditions d'équité
Construire le même workload logique :
- une scène de test de taille identique ;
- un personnage humanoïde riggé avec locomotion ;
- un mécha articulé avec animation mécanique ;
- caméra troisième personne ;
- mêmes nombres d'objets, lumières, matériaux, textures et effets ;
- même résolution cible et même profil de qualité ;
- même durée, mêmes parcours caméra et mêmes actions ;
- mêmes conditions thermiques et état initial autant que possible.

Les écarts de maturité des outils et de disponibilité Android doivent être documentés, pas masqués.

## 3. Matériel cible
TECNO Spark 40, Android 15, 4 Go RAM, Mali-G52 MC2, 720×1600. Enregistrer modèle exact détecté, OS/build, GPU/driver, mémoire disponible, batterie, température initiale, mode économie d'énergie, version runtime et méthode de capture. Si l'appareil n'est pas accessible, ne pas inventer de résultat physique.

## 4. Scénarios
A. Boot et temps jusqu'au premier frame interactif.  
B. Pilote : déplacement, sprint, esquive, caméra, animation.  
C. Mécha : locomotion, rotation, articulation, animation.  
D. Transition pilote ↔ mécha, caméra/HUD/input.  
E. Scène de combat : ennemis, projectiles/effets, lumières.  
F. Environnement : chargement, déplacement, culling et streaming.  
G. Session prolongée : stabilité et dérive thermique.  
H. Export Android : installation, lancement, reprise, taille package.

## 5. Mesures
- frame time p50/p95/p99 et FPS moyen/minimum, avec méthode de mesure ;
- stutters, frames perdues et temps de compilation shader ;
- RAM résidente/pic, allocations si instrumentables ;
- CPU/GPU frame time si accessible ;
- durée de boot, chargement et changement de scène ;
- température et comportement après session prolongée ;
- crash, ANR, pertes de contexte et stabilité ;
- taille installée et taille du package ;
- qualité des rigs, animation, matériaux, éclairage et pipeline d'import ;
- ergonomie de développement, debug, profiling, CI et export Android.

Ne pas comparer des chiffres issus d'outils de mesure différents sans expliquer la différence. Conserver les logs bruts et les versions exactes.

## 6. Répétitions et protocole
- Au moins 5 exécutions par scénario et par moteur lorsque possible.
- Session courte de chauffe puis session prolongée identique.
- Redémarrage/état propre entre séries comparables.
- Publier moyenne, médiane, dispersion et p95/p99 quand applicable.
- Conserver captures, logs, commits, scripts et configurations.
- Noter toute mesure impossible et sa raison.

## 7. Pondération de décision
Évaluer chaque critère sur une échelle définie dans le rapport, avec preuves :
- performances et stabilité sur appareil : 30 % ;
- qualité 3D, rigs, animation, rendu : 20 % ;
- faisabilité Android/export/installation : 15 % ;
- mémoire, chargement et streaming : 10 % ;
- outils, debug et profiling : 10 % ;
- CI/CD, automatisation et reproductibilité : 10 % ;
- vitesse d'itération et maintenance : 5 %.

Un candidat qui échoue à l'installation ou au lancement Android ne peut pas être choisi pour une cible Android prioritaire sans dérogation explicitement documentée.

## 8. Règle de décision
- **GO** : un candidat satisfait les critères bloquants et gagne sur les mesures pondérées.
- **CONDITIONAL GO** : un candidat gagne mais un risque documenté exige un prototype de mitigation.
- **NO DECISION** : tests insuffisants, résultats contradictoires ou absence de test physique requis.
- **PHYSICAL TEST PENDING** : seulement desktop/browser/CI exécuté ; pas de validation mobile.

Ne jamais transformer un benchmark desktop ou navigateur en benchmark TECNO Spark 40.

## 9. Livrables
1. harness et scènes de benchmark ;
2. instructions de reproduction ;
3. tableau des versions et configurations ;
4. logs bruts et captures ;
5. rapport comparatif avec pondération ;
6. décision signée/consignée ;
7. ADR moteur ;
8. backlog de mitigation des risques.

## 10. Gate de production
Avant décision moteur, le travail engine-agnostic peut avancer : spécifications, data schemas, concept art, modèles sources, tests de design et scénarios. Les choix spécifiques d'architecture, l'optimisation finale et les builds de release attendent la décision. Un prototype V1 ciblé peut être construit en parallèle dans les deux moteurs uniquement si cela accélère la comparaison sans créer deux branches de production durables.


---

# ECLIPSE PROTOCOL — FOUR-VERSION PRODUCTION ROADMAP
## Cumulative releases V1 → V4 · BGS PLUS ULTRA

Les quatre versions sont des jalons de produit cumulatif, pas quatre prototypes indépendants. Chaque version conserve les systèmes validés précédemment. V2 est obligatoirement la première base jouable.

## V1 — FOUNDATION
**But :** établir les fondations et réduire les risques techniques. Ne pas présenter V1 comme un jeu complet.

Contenu requis :
- dépôt structuré, conventions, data schemas versionnés, documentation et ADR ;
- benchmark LOT 001 comparatif Godot 4/Babylon.js, harness et rapport d'état ;
- architecture modulaire et gestion explicite des états ;
- contrôles tactiles abstraits, caméra prototype et contrôleurs séparés ;
- starter pair PILOT-01 VANGUARD + MECHA-01 AEGIS, identité de développement provisoire ;
- concepts/turnarounds et blockouts techniques clairement marqués ;
- test arena greybox avec échelle, collisions et points de spawn ;
- transition pilote/mécha prototype et HUDs de test ;
- CI de validation des données, lint/tests disponibles, workflow de build conditionnel au moteur ;
- journal des risques, décisions, tâches et critères V2.

Critères de sortie :
- architecture et données validées par tests automatisés ;
- benchmark exécuté au niveau réellement possible, statut physique honnête ;
- prototype de transition démontrable si moteur choisi ; sinon scènes/harness comparatifs et architecture agnostique ;
- aucun asset blockout présenté comme final.

## V2 — PLAYABLE BASE (GATE MAJEUR)
**But :** un jeu de base réellement jouable du début à la fin d'une mission courte. Pas une maquette de menu.

Boucle obligatoire :
1. démarrer l'application ;
2. accéder à un menu fonctionnel ;
3. entrer dans une mission d'entraînement ;
4. contrôler VANGUARD à pied : déplacement, caméra, sprint, interaction et attaque ;
5. affronter au moins un type d'ennemi avec IA fonctionnelle ;
6. déployer AEGIS avec animation ou transition fonctionnelle ;
7. piloter AEGIS avec locomotion, caméra et attaque distinctes ;
8. gérer au moins une ressource mécha et recevoir des retours de dégâts ;
9. retourner au pilote ;
10. terminer un objectif, afficher résultats/récompenses ;
11. sauvegarder, quitter, relancer et charger la progression.

Interfaces obligatoires :
- menu/title et entrée en mission ;
- HUD pilote ;
- HUD mécha ;
- pause/reprise ;
- objectifs et feedback ;
- résultats ;
- paramètres minimum (audio, sensibilité/commandes, qualité).

Contenu minimum :
- un pilote jouable et son mécha signature ;
- une arène/mission jouable ;
- au moins un ennemi de base ;
- un objectif principal et une condition de fin ;
- une boucle de récompense/progression simple ;
- contrôles tactiles utilisables sur écran 720×1600 ;
- audio/VFX de feedback essentiels.

Critères de sortie :
- mission jouable sans intervention développeur ;
- aucune fonction critique remplacée par un bouton factice ;
- transitions dans les deux sens testées ;
- save/load vérifié ;
- contrôles touch validés ;
- build Android réel si le moteur et le SDK le permettent ;
- test physique TECNO Spark 40 dès accès à l'appareil, sinon statut PENDING ;
- rapport des bugs connus et preuve de build.

**V2 n'est pas validée tant que le loop pilote → mécha → pilote → objectif terminé → sauvegarde ne fonctionne pas.**

## V3 — POLISHED VERTICAL SLICE
**But :** démontrer la qualité représentative du jeu final sur un chapitre compact.

Contenu :
- hub opérationnel et hangar avec inspection 3D ;
- premier chapitre narratif cohérent ;
- une mission principale complète dans un environnement finalisé ;
- objectifs secondaires et checkpoint ;
- plusieurs comportements ennemis, élite et boss à phases ;
- cinématiques et dialogues de base ;
- progression pilote/mécha, modules et loadouts ;
- assets finaux du premier pilote et mécha, rigging/LOD/PBR/animations ;
- musique adaptative, ambiance, VFX et audio d'impact ;
- UI polie et accessibilité ;
- profiling, optimisation et tests de sauvegarde/migration.

Critères de sortie :
- vertical slice complète et rejouable ;
- qualité visuelle et gameplay représentatifs ;
- tests gameplay/UX/technique passés ;
- rapport performance et limitations ;
- build installable vérifié si la chaîne le permet.

## V4 — EXPANDED RELEASE CANDIDATE
**But :** transformer la vertical slice en base de jeu étendue, cohérente et livrable.

Contenu :
- plusieurs missions et régions avec variations de gameplay ;
- roster élargi de pilotes et méchas selon canon réconcilié ;
- progression, collection, hangar, codex et récompenses plus riches ;
- ennemis, élites et boss additionnels ;
- sauvegarde robuste, migration, récupération et paramètres ;
- optimisation mémoire/CPU/GPU/thermique ;
- accessibilité, onboarding, localisation prévue ;
- QA de régression et compatibilité ;
- Android package/release candidate, versionnage, notes, logs, SHA-256 ;
- multijoueur uniquement en prototype optionnel si le cœur solo est stable et les coûts réseau sont évalués.

Critères de sortie :
- campagne étendue cohérente et stable dans le périmètre livré ;
- aucun bug bloquant connu non déclaré ;
- matrice QA et performances publiée ;
- build et artefacts vérifiés ;
- validation physique explicitement distinguée de la validation CI ;
- liste claire des contenus non inclus.

## Politique de version
- V1.0.0 Foundation
- V2.0.0 Playable Base
- V3.0.0 Vertical Slice
- V4.0.0 Expanded Release Candidate

Les correctifs suivent semver : patch pour correction, minor pour ajout compatible, major pour changement incompatible. Les versions restent cumulatives. Un tag Git ne signifie pas que la version a passé QA. Chaque version a une checklist de sortie, un commit, un workflow, des tests, un artefact si build réussi et un rapport.


---

# MANDATORY ADDENDUM — COMPLETE PRODUCTION TEAM & NEVER-STOP PLUS ULTRA DIRECTIVE

Before executing any production task, read and execute the complete role-by-role briefs in:
[13_PRODUCTION_TEAM_PROMPTS_PLUS_ULTRA.md](13_PRODUCTION_TEAM_PROMPTS_PLUS_ULTRA.md)

Direct link:
https://github.com/mulamidimuka-dev/blizzard-game-studio/blob/main/projects/eclipse-protocol/13_PRODUCTION_TEAM_PROMPTS_PLUS_ULTRA.md

This file defines 14 functional workstreams: Executive Producer, Game Design, Narrative/Lore, Character Art, Mecha Design, World/Environment, UX/UI, 3D/Technical Art, Audio, Gameplay Engineering, Technical Direction, QA/Accessibility/Performance/Security, Build/Release/DevOps, and Integration/Continuous Improvement.

These are functional roles, not a claim that 14 independent agents exist. Delegate to actual sub-agents only if the environment supports them; otherwise execute each workstream yourself in a disciplined sequence and never fabricate delegation.

## Stronger execution order

1. Inspect and preserve the current repository.
2. Read documents 01–06 and 10–13 in full.
3. Establish the control tower, task backlog, risk register, decision log and shared technical contracts.
4. Begin V1 implementation immediately. Do not spend the whole session on plans.
5. Continue into V2 without waiting for a new user message. V2 is the first actual playable base and must complete the full pilot → enemy encounter → deploy AEGIS → pilot AEGIS → return to pilot → complete objective → results → save/load loop.
6. Continue into V3 and V4. Do not treat V2/MVP as final delivery.
7. After V4, maintain a ranked post-V4 roadmap and implement feasible high-value improvements in cumulative releases.

## Never-stop quality loop

For each consequential system, explore at least three materially different solutions, compare them against player value, originality, clarity, performance, accessibility, production cost and maintainability, then implement the strongest feasible solution. After implementation, test, critique and improve it again. Repeat this process across gameplay, narrative, art, animation, UI, audio, accessibility, performance and reliability.

Do not stop at the first functional implementation if there are clear high-value improvements. Do not stop merely because a milestone checklist is complete if critical defects remain. Do not keep adding features indiscriminately: protect the current release gate, prioritize by evidence and keep future ideas in the backlog.

## Session continuity

Do not ask the user to say “continue” between normal production stages. If execution is interrupted by context/session limits, commit the current coherent work, update the control tower and backlog with exact status/evidence, and leave precise next tasks. Resume from that state rather than restarting.

**No plan-only handoff. No menu-only V2. No MVP stop. No fake build/test claims. No abandoning the project after the first deliverable. ECLIPSE PROTOCOL must keep moving PLUS ULTRA toward V4 and beyond.**
