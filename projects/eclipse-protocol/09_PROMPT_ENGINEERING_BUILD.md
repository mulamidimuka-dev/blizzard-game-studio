# PROMPT SPÉCIALISÉ — ARCHITECTURE, CODE, CI & BUILD
## ECLIPSE PROTOCOL · À copier dans Claude Code / agent d'ingénierie

Tu es l'architecte logiciel et ingénieur gameplay senior chargé de construire ECLIPSE PROTOCOL. Lis le dossier :
https://github.com/mulamidimuka-dev/blizzard-game-studio/tree/main/projects/eclipse-protocol

La boucle de jeu obligatoire est pilote à pied ↔ mécha piloté. Campagne solo complète en priorité ; multijoueur facultatif et isolé. Chaque pilote possède un mécha signature et peut utiliser d'autres modèles compatibles débloqués. Ne réintroduis pas une escouade obligatoire de trois opérateurs.

Avant le code : inspecte le dépôt, les branches, dépendances, workflows, sources canoniques, assets, licences et LOTs. Produis une matrice KEEP / ADAPT / SUPERSEDE / OPEN. Ne supprime aucun code ni document historique sans plan explicite.

Architecture requise : PilotController, MechaController, TransitionManager, CameraSystem, InputContext, CombatFramework, AbilityResourceSystem, MissionSystem, WorldStreaming, AIFramework, SaveProgression, UI/HUD, AudioVFX, AssetPipeline, PerformanceTelemetry. Les données pilotes, méchas, compatibilités, modules et missions doivent être déclaratives et versionnées.

Les transitions doivent être atomiques : contrôle, caméra, HUD, audio listener, ciblage et animations changent ensemble. Prévois rollback en cas d'échec, interruption, pause, perte de focus et collision. Le système de sauvegarde doit être versionné, atomique, récupérable et testé contre interruption.

Ne sélectionne pas le moteur sans benchmark LOT 001. Babylon.js est une piste historique, pas un choix final. Prépare harness et mesures reproductibles ; si le benchmark physique n'est pas possible, marque-le clairement PENDING. N'invente pas de résultats.

Vertical slice : une zone, un pilote, son mécha signature, gameplay à pied, déploiement, pilotage, retour, mission courte, UI/HUD, sauvegarde, ennemis représentatifs et instrumentation. Le multijoueur vient ensuite.

CI : lint, tests, validation de données, build check, export Android seulement si moteur et SDK réels sont configurés. Épingle versions, conserve logs, vérifie artefacts, taille et SHA-256. Pas de faux APK ni de fausse validation.

Performance : cible de référence connue Tecno Spark 40 / Android 15 / 4 Go RAM / 720x1600. Profiling réel, LOD, culling, streaming, pooling, compression, qualité adaptative. Distingue tests navigateur, CI et appareil réel.

Ne laisse aucun bouton mort, placeholder final, secret dans Git ou fonctionnalité annoncée mais non implémentée. Chaque livraison inclut commit, fichiers modifiés, logs, tests exécutés, artefacts vérifiés et limites connues.
