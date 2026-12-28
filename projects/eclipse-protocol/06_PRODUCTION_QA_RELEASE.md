# ECLIPSE PROTOCOL — PRODUCTION, QA & RELEASE V2.0

## 1. Gouvernance et statuts
CONCEPT · DOCUMENTED · APPROVED/LOCKED · IMPLEMENTED · BUILD SUCCEEDED · TESTED · VALIDATED · DELIVERED · SUPERSEDED.

Un statut ne s'infère jamais d'un document. Chaque changement de statut cite une preuve, un commit, un artefact ou un rapport.

## 2. Décisions confirmées
- expérience HYBRID : campagne solo complète + multijoueur facultatif ;
- attribution des méchas HYBRID : signature par pilote + autres modèles déblocables ;
- boucle centrale pilote + mécha.
Ces décisions sont les instructions de révision. Le présent dossier complet reste en attente d'approbation formelle.

## 3. Historique et compatibilité
Phase 04 : LOT 002 architecture historiquement approuvée ; LOTs 003–015 spécifications approuvées ; LOT 001 protocole benchmark approuvé, benchmark physique en attente, moteur non sélectionné. La direction nouvelle impacte LOTs 002, 005–009, 011–015 et nécessite une revue des dépendances des LOTs 001–004. Ne pas prétendre que les anciennes versions ont été automatiquement réapprouvées.

## 4. Workstreams
A. Canon/source reconciliation.  
B. Pilot and mecha design.  
C. Combat and AI.  
D. Campaign, missions and narrative.  
E. Hangar, garage and progression.  
F. UX/UI, HUD and accessibility.  
G. Character/mecha/environment art.  
H. Animation, VFX and audio.  
I. Engine benchmark and technical foundation.  
J. Save, performance and QA.  
K. Optional multiplayer.

## 5. Milestones
### G0 — Source reconciliation
Récupérer les sources canoniques et LOTs. Produire une matrice KEEP / ADAPT / SUPERSEDE / OPEN. Aucun lore ou détail personnage inventé.

### G1 — Benchmark
Exécuter LOT 001 sur appareils réels et comparer candidats avec workload équivalent. Moteur sélectionné uniquement après rapport approuvé.

### G2 — Foundation
Dépôt, structure, dépendances, CI, input abstraction, save schema, asset pipeline, profiling et scènes de test.

### G3 — Pilot-Mecha Vertical Slice
Un pilote canonique, son mécha signature, déplacement à pied, combat représentatif, déploiement, pilotage, retour, une mission et une zone, HUDs, audio/VFX de base, sauvegarde et rapport de performance.

### G4 — Campaign Expansion
Hub, régions, missions, ennemis, boss, personnages, méchas, progression et contenu narratif.

### G5 — Optional Multiplayer Prototype
Seulement après stabilité du cœur solo. Démontrer une boucle réseau testable, serveur, matchmaking, synchronisation et coûts.

### G6 — Optimization and Release
QA, compatibilité, sauvegarde/migration, accessibilité, packaging, artefact, version, logs, SHA-256 et notes de version.

## 6. Asset workflow
Canon check → brief → concept/silhouette → turnaround → model → retopology/UV → PBR → rig → animation → LOD/collision → import → lighting review → profiling → provenance/licence → approval.

## 7. QA
### Gameplay
Pilote, mécha, transition dans les deux sens, caméra, contrôles, capacités, ressources, mission, objectifs, boss, résultats.

### UX
Tous boutons, navigation, focus, touch, safe areas, états loading/error/locked, HUDs, accessibilité.

### Art/animation
Rig, clipping, foot planting, articulation, cockpit scale, sockets, LOD, matériaux, import et animation events.

### Technique
Save/load, interruption, memory leak, scene unload, input focus, streaming, performance et thermal.

### Réseau
Connexion, latence, déconnexion, reconnexion, autorité serveur, validation récompenses et tests de charge, uniquement si mode réseau implémenté.

## 8. GitHub Actions
Workflows distincts : validation docs/données, lint/tests, build de prototype, export plateforme. Le workflow doit échouer proprement en cas de moteur/SDK absent. Pas de faux APK, artefact factice ou build déclaré réussi sur la seule base d'un commit.

## 9. Definition of Done
Fonctionnalité conforme au scope approuvé, intégrée, testée, erreurs gérées, accessibilité vérifiée, performance mesurée, assets licenciés, sauvegarde correcte et preuve conservée. Release candidate : build réel, logs, artefact vérifié, version, taille, SHA-256, limitations et statut de validation appareil.
