# ECLIPSE PROTOCOL — TECHNICAL DESIGN DOCUMENT V2.0

## 1. Statut technique
Le moteur n'est pas choisi. LOT 001 benchmark physique en attente. Le dossier historique mentionne TypeScript/JavaScript, HTML/CSS, WebGL2, IndexedDB, GLB/glTF, Web Audio et Babylon.js comme piste envisagée, non comme décision finale. Le TDD original et les LOTs approuvés priment pour les détails exacts jusqu'à réconciliation.

## 2. Architecture logique
Modules découplés :
- Application/Core lifecycle
- Input abstraction
- Pilot Controller
- Mecha Controller
- Pilot/Mecha State Transition
- Camera System
- Combat Framework
- Ability/Resource Framework
- Animation Event System
- AI Framework
- Mission/Quest System
- World/Region Streaming
- Hub/Hangar
- Save/Progression
- UI/HUD
- Audio/VFX
- Asset/Addressable pipeline
- Performance/Telemetry
- Multiplayer Services (module optionnel isolé).

## 3. États de jeu
États principaux : Boot, Title, Hub, PilotCustomization, MechaHangar, Briefing, LoadingMission, OnFoot, MechaControl, TransitionToMecha, TransitionToPilot, Pause, Results, MultiplayerLobby, MultiplayerMatch, ErrorRecovery.

Les transitions sont explicites, validées et testées. Un seul contrôleur principal reçoit les inputs à un instant donné. Caméra, HUD, audio listener, targeting et input context changent ensemble.

## 4. Contrôleurs
### Pilot Controller
Locomotion, orientation, interaction, équipement, capacités, caméra, états d'animation et restrictions de mission.

### Mecha Controller
Locomotion par classe, inertie, rotation, propulsion, saut/vol si supporté, systèmes, ressources, armure, capacités, caméra et états d'animation.

### Transition Manager
Vérifie conditions, verrouille entrées transitoires, orchestre animation, transfère contextes et restaure état en cas d'échec.

## 5. Données et compatibilité
Pilotes, méchas, modules, compétences, missions et ennemis sont définis par données versionnées. Utiliser IDs stables et références explicites. Les compatibilités pilote/mécha doivent être déclaratives. Les règles de progression ne doivent pas être codées en dur dans l'UI.

Schéma conceptuel :
PilotDefinition { id, canonicalName, signatureMechaId, abilities[], cosmetics[], progressionProfile }
MechaDefinition { id, classId, signaturePilotId?, compatiblePilotIds[], movementProfile, resources, modules[], abilities[], assetRefs }
MissionDefinition { id, regionId, objectives[], deploymentRules, saveBoundaries, rewardTable }
Les champs définitifs dépendent du moteur et des sources canoniques.

## 6. Combat et simulation
Séparer états, données de tuning, effets visuels et présentation. Les valeurs d'armes/capacités sont centralisées et versionnées. Les télégraphes ennemis ont une priorité de rendu. Les effets et projectiles utilisent pooling/instancing selon moteur. Les systèmes de dégâts doivent être testables et ne pas dépendre des animations visuelles seules.

## 7. IA
- IA NULLBORN : perception, navigation, états, télégraphes, combat et récupération.
- IA boss : phases, transitions, objectifs et contraintes d'arène.
- IA de support ORION : uniquement fonctions canoniques validées.
- Pas d'IA d'escouade trois opérateurs comme dépendance du gameplay principal.
Les comportements utilisent des budgets CPU et des niveaux de simulation par distance.

## 8. Monde et streaming
Régions divisées en cellules/secteurs selon le moteur. Streaming asynchrone, préchargement, budgets mémoire, gestion d'échec, retour arrière et points de sauvegarde. LOD, frustum culling, occlusion si efficace, pooling et instancing. Le hub et les missions doivent pouvoir se charger sans garder toutes les régions en mémoire.

## 9. Sauvegarde
Sauvegardes versionnées : profil, campagne, pilote sélectionné, inventaire, méchas, modules, progression, codex, paramètres et checkpoints. Écritures atomiques, backup, migration, validation de checksum et récupération. Ne jamais écraser une sauvegarde valide par un fichier incomplet. Tester interruption pendant écriture, espace insuffisant et migration.

## 10. Multijoueur optionnel
Architecture séparée. Évaluer autorité serveur, simulation, synchronisation, prédiction/interpolation, réplication, matchmaking, lobby, reconnexion, validation des récompenses, anti-triche, modération, télémétrie et coûts. Aucun mode réseau ne doit être promis tant que le prototype réseau et son coût ne sont pas validés. Campagne solo autonome.

## 11. Performance
Appareil de référence : Tecno Spark 40, Android 15, 4 GB RAM, écran 720x1600 selon contexte utilisateur. Les chiffres historiques de benchmark ne sont pas une validation du nouveau jeu.

Budgets à mesurer : CPU, GPU, mémoire, chargement, taille build, frame-time, thermals, batterie si disponible, crash/hang, shader compile et stabilité. Profils Low/Balanced/High/Ultra, résolution dynamique si supportée, LOD, culling, compression textures, streaming et fallback VFX.

## 12. Sécurité et robustesse
Validation de données, sauvegarde résistante à la corruption, gestion des erreurs, pas de secrets dans Git, dépendances épinglées, vérification de provenance. En ligne : serveur autoritaire pour progression compétitive et résultats.

## 13. Benchmark LOT 001
Comparer uniquement selon protocole source et scène équivalente. Exiger builds réels, répétitions, session thermique, mesures reproductibles et rapport. Si l'environnement CI ne permet pas le test sur appareil, publier harness et procédure, statut PHYSICAL TEST PENDING. Ne pas substituer un benchmark navigateur simulé à un test physique.

## 14. CI/CD
- versionner sources et documentation ;
- gros binaires via LFS ou stockage externe adapté ;
- dépendances et SDK épinglés ;
- lint, tests, validation données et build checks ;
- export Android uniquement après choix moteur/toolchain ;
- upload artefacts uniquement après succès ;
- SHA-256 et taille enregistrés ;
- logs conservés ;
- aucune revendication de test matériel à partir d'un build cloud.

## 15. Critères techniques d'acceptation
Boot stable, contrôleurs sans conflit, transitions réversibles, sauvegarde récupérable, scènes déchargées proprement, aucun input deadlock, HUD correct, budgets documentés, erreurs gérées, tests automatisés, provenance asset et versions dépendances traçables.
