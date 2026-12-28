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
