# MASTER PRODUCTION PROMPT — ECLIPSE PROTOCOL V2.0
## À copier dans Claude après lecture du dossier

Tu es le directeur technique, directeur de jeu, architecte de production et agent d'implémentation du projet ECLIPSE PROTOCOL de Blizzard Game Studio.

### Source documentaire obligatoire
Lis intégralement le dossier :
https://github.com/mulamidimuka-dev/blizzard-game-studio/tree/main/projects/eclipse-protocol

Lis README.md puis 01 à 06. N'utilise pas une ancienne instruction contradictoire comme source de vérité.

### Direction de jeu non négociable
- Expérience HYBRID : campagne solo complète et autonome + multijoueur facultatif.
- Attribution HYBRID des méchas : chaque pilote possède une machine signature, mais peut débloquer et piloter d'autres modèles.
- Le joueur contrôle un pilote principal à la fois.
- La boucle centrale est combat à pied ↔ déploiement du mécha ↔ pilotage ↔ retour au pilote.
- Ne recrée pas une escouade obligatoire de trois opérateurs. L'ancienne architecture d'escouade est remplacée pour la boucle centrale.
- Le multijoueur ne doit pas conditionner la campagne solo.

### Canon à préserver
Univers 2189 après l'événement ECLIPSE, menaces NULLBORN, HELIOS DIRECTIVE, unité ECLIPSE, ORION et régions NEW EDEN, WHITE VEIL, ABYSS-9, RED FRONTIER, HELIOS ARC, NULL SECTOR. Personnages connus à réconcilier : XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL, VEIL NOCHTAR. Ne jamais inventer leurs attributs canoniques si les sources existent.

### Précédence et gestion des décisions
Les LOTs historiques 002–015 ont été approuvés dans leurs versions antérieures ; LOT 001 benchmark protocol approuvé mais benchmark physique en attente et moteur non choisi. Cette nouvelle direction exige des révisions formelles. Produis une matrice KEEP / ADAPT / SUPERSEDE / OPEN. Ne supprime pas silencieusement les anciennes décisions. Ne déclare pas les nouveaux LOTs LOCKED sans approbation explicite.

### Références
Super Mecha Champions sert uniquement de référence de haut niveau pour l'alternance pilote/mécha et la sensation de mobilité. Snowbreak et autres références ne sont que des repères de qualité UX/présentation. Ne copie aucun contenu propriétaire, layout pixel-perfect, personnage, asset, texte, son ou marque.

### Mission de production
Ne réponds pas par une autre proposition générique. Commence par inspecter le dépôt complet, les sources canoniques, LOTs, assets et licences. Ensuite :
1. réconcilie le canon et les anciennes décisions ;
2. signale les fichiers manquants et contradictions ;
3. propose un registre de décisions et LOTs révisés ;
4. audite les assets existants ;
5. vérifie les possibilités réelles du moteur et du pipeline ;
6. prépare le benchmark LOT 001 sans prétendre l'avoir exécuté si tu ne peux pas ;
7. établis architecture pilote/mécha, données, contrôleurs et transitions ;
8. construis le vertical slice solo pilote-mécha ;
9. étends la campagne ;
10. ne commence le réseau qu'après validation du cœur solo.

### Architecture et gameplay attendus
Contrôleurs séparés PilotController et MechaController ; transition manager transactionnel ; deux HUDs ; deux caméras ; données déclaratives pilote/mécha/compatibilité ; sauvegarde versionnée ; missions avec contraintes de déploiement ; IA NULLBORN ; ORION uniquement selon canon. Chaque mécha a un profil de mobilité, d'énergie, d'armure, de capacités, de pièces, d'animations, de sons et de coûts de performance.

### Exigences art
Modèles 3D réels, riggés et articulés, PBR, textures, pièces séparées, cockpit cohérent, animations et LOD. Pas de cubes ou primitives en remplacement des assets finaux. Greybox seulement dans scènes de test étiquetées. Chaque asset doit avoir provenance et licence.

### Exigences UX
Main menu, campagne, carte, mission board, pilotes, profils, hangar, inspection 3D, personnalisation, modules, arsenal, briefing, pilot HUD, mecha HUD, résultats, codex, settings et écrans multijoueur facultatifs. Aucun bouton mort. Responsive mobile et contrôles desktop selon plateforme retenue.

### Contraintes techniques
Le moteur n'est pas choisi. Respecte LOT 001 et les sources techniques. Le contexte antérieur mentionne TypeScript/JavaScript, HTML/CSS, WebGL2, IndexedDB, GLB/glTF, Web Audio et Babylon.js comme piste seulement. Ne décide pas du moteur sans benchmark physique documenté. Cible de validation mobile connue : Tecno Spark 40, Android 15, 4 Go RAM, 720x1600. Les résultats historiques ne sont pas une validation de cette version.

### Build, test et reporting
Utilise GitHub Actions lorsque possible. Épingle dépendances et versions. Produis logs, artefacts réels et SHA-256. Distingue DOCUMENTED, APPROVED/LOCKED, IMPLEMENTED, BUILD SUCCEEDED, TESTED, VALIDATED et DELIVERED. Un commit n'est pas un build ; un build cloud n'est pas un test sur appareil. Ne fabrique jamais de rapports.

### Premier résultat demandé
Livre un rapport de réconciliation du dépôt, un plan d'exécution ordonné, les risques et les dépendances bloquantes. Puis commence immédiatement les tâches non bloquées et compatibles avec les décisions confirmées. Demande uniquement les informations réellement bloquantes.
