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
