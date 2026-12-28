# ECLIPSE PROTOCOL — MASTER GDD V2.0
## BGS · PLUS ULTRA+ · Révision de direction pilote–mécha

**Statut :** DOCUMENTED — révision proposée, en attente d'approbation formelle du dossier complet.  
**Décisions utilisateur confirmées :** expérience HYBRID (campagne solo complète + multijoueur facultatif) ; attribution des méchas HYBRID (mécha signature par pilote + accès déblocable à d'autres modèles).  
**Plateformes cibles :** Android prioritaire pour validation ; PC/desktop à étudier comme cible ; architecture multiplateforme à confirmer après benchmark.  
**Moteur :** NON SÉLECTIONNÉ. LOT 001 et benchmark physique restent le verrou de décision.

---

## 1. Définition du produit

ECLIPSE PROTOCOL est un jeu d'action science-fiction à la troisième personne, orienté pilote–mécha. Le joueur incarne un pilote jouable, explore le monde, combat à pied, déploie et pilote un mécha, puis développe les deux sur la durée. Une campagne narrative solo complète constitue l'expérience principale. Des modes multijoueurs facultatifs prolongent le jeu sans conditionner l'accès à la campagne.

Le projet s'inspire à haut niveau de la sensation de mobilité, de l'alternance pilote/mécha et de l'énergie des arènes de jeux de méchas, notamment Super Mecha Champions. Cette référence ne constitue jamais une autorisation de copier ses personnages, cartes, interface, assets, animations, sons, textes ou éléments de marque. ECLIPSE PROTOCOL doit avoir sa propre fiction, sa propre grammaire visuelle et ses mécaniques originales.

### Fantaisie centrale
Être un pilote lié à une machine singulière, capable d'affronter les menaces de l'ECLIPSE à hauteur humaine puis à l'échelle colossale d'un mécha, tout en découvrant progressivement la vérité sur l'événement de 2189.

### Piliers
1. **Pilot Identity** — personnages mémorables, silhouettes et personnalités propres.
2. **Signature Mecha** — chaque pilote possède une machine signature reconnaissable.
3. **Open Mecha Choice** — les autres machines peuvent être obtenues et pilotées.
4. **Dual Combat** — combat à pied et combat mécha sont deux systèmes complets et complémentaires.
5. **Solo First, Multiplayer Optional** — campagne solo autonome ; multijoueur additionnel.
6. **Anomaly World** — régions, menaces et récits environnementaux distincts.
7. **Cinematic Readability** — spectacle contrôlé, lisibilité des menaces et accessibilité.
8. **Mobile-Aware Quality** — budgets de performance réalistes et profils graphiques.

## 2. Canon, univers et règles de continuité

- Année : **2189**.
- Événement fondateur : **ECLIPSE**, phénomène mondial à l'origine d'anomalies.
- Menace identifiée : **NULLBORN**.
- Réponse humaine : **HELIOS DIRECTIVE** et l'unité **ECLIPSE**.
- **ORION** : système déjà établi ; rôle narratif, voix, permissions et fonctions exactes doivent suivre les LOTs approuvés.
- Le mystère de l'origine de l'ECLIPSE et des NULLBORN doit être révélé progressivement, selon la structure narrative source.

### Régions conservées
- **NEW EDEN** : établissement humain majeur et hub opérationnel potentiel.
- **WHITE VEIL** : région froide/anormale, visibilité et navigation spécifiques.
- **ABYSS-9** : zone profonde, souterraine ou confinée selon le canon source.
- **RED FRONTIER** : territoire exposé, hostile, industriel ou désertique selon le canon source.
- **HELIOS ARC** : installations de haute sécurité associées à HELIOS.
- **NULL SECTOR** : région à forte instabilité anormale.

Ces descriptions sont des directions de production. Géographie, chronologie, factions, noms et faits narratifs définitifs doivent être réconciliés avec les sources canoniques avant verrouillage.

### Noms de personnages connus à préserver et réconcilier
XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL et VEIL NOCHTAR. La liste ne prouve pas que chacun est un pilote jouable. Ne pas inventer leurs biographies, âges, genres, rôles, factions, apparences ou conditions de déblocage lorsqu'une source approuvée existe.

## 3. Changement majeur de direction et précédence

La structure précédemment documentée autour d'une escouade active obligatoire de trois opérateurs, de swaps d'opérateurs et d'une IA d'escouade en formation est **remplacée pour la boucle centrale** par une architecture centrée sur un pilote joueur et son mécha.

Cela ne supprime pas automatiquement les anciens personnages, capacités, armes, couches de puissance ou éléments narratifs. Ils doivent être reclassés :
- éléments compatibles : conserver ;
- éléments réutilisables après adaptation : soumettre à révision ;
- éléments incompatibles avec le solo pilote–mécha : marquer SUPERSEDED ;
- éléments canoniques inconnus : ne pas inventer.

Les approbations historiques des LOTs 002–015 restent des approbations de leurs versions antérieures. Les LOTs impactés doivent recevoir une révision numérotée et une nouvelle approbation avant de devenir LOCKED. LOT 001 reste un protocole approuvé avec benchmark physique en attente. Ne pas déclarer le moteur choisi.

## 4. Modes de jeu

### 4.1 Campagne solo — mode principal
- Campagne narrative complète et jouable sans matchmaking.
- Missions principales, secondaires et activités d'exploration.
- Hub central, briefing, déploiement, mission, débriefing.
- Progression persistante du pilote, des méchas, des archives et de la collection.
- Sauvegarde locale robuste ; dépendances en ligne à minimiser.
- Difficulté et aides réglables.
- Aucun verrou de progression narrative imposant le multijoueur.

### 4.2 Multijoueur facultatif
Modes envisagés, sous réserve de faisabilité, budget et décision ultérieure :
- arènes PvP avec pilotes et méchas ;
- bataille royale à pilotes individuels et méchas déployables ;
- coopération PvE et boss ;
- duels mécha ;
- événements et classements saisonniers.
Les règles de matchmaking, tailles de parties, netcode, serveurs, anti-triche et modèle de service ne sont pas encore verrouillés. Le multijoueur ne doit pas retarder la validation du cœur solo.

### 4.3 Règles de séparation
- Le joueur peut terminer la campagne sans jouer en ligne.
- Les récompenses compétitives ne doivent pas donner d'avantage injuste en campagne ou PvP.
- Les états de sauvegarde, inventaires et progression réseau doivent être conçus contre duplication et corruption.
- Si un mode nécessite des serveurs, son indisponibilité ne doit pas casser le mode solo.

## 5. Boucle de jeu fondamentale

1. Le joueur arrive au hub ou reprend sa progression.
2. Il choisit un pilote, une configuration et un mécha disponible.
3. Il consulte le briefing, les objectifs, l'environnement et les menaces.
4. Il se déploie dans une région.
5. Il explore et combat à pied.
6. Il appelle/déploie son mécha lorsque les règles de mission le permettent.
7. Il pilote la machine, gère mobilité, énergie et capacités.
8. Il alterne les deux états selon le contexte et les objectifs.
9. Il termine l'opération, reçoit récompenses et éléments narratifs.
10. Il améliore pilote, mécha, modules et collection.

Chaque étape possède un état UI, une sauvegarde lorsque nécessaire, un retour arrière, un état d'erreur et des critères QA.

## 6. Pilotes

### 6.1 Rôle
Le joueur contrôle directement un seul pilote à la fois. Le pilote est un personnage complet, pas une unité d'escouade interchangeable.

### 6.2 Fiche de définition obligatoire
Pour chaque pilote confirmé :
- identifiant stable et nom canonique ;
- rôle narratif ;
- silhouette et proportions validées ;
- visage, cheveux, expressions et tenues ;
- personnalité, voix et relations ;
- style de déplacement ;
- équipements et capacités à pied ;
- mécha signature ;
- synergies pilote/mécha ;
- progression, maîtrise et cosmétiques ;
- animations et effets dédiés ;
- contraintes d'accessibilité et de performance.

### 6.3 Combat à pied
- locomotion directionnelle, marche, course et sprint ;
- visée, attaques et gestion d'équipement selon les mécaniques canoniques ;
- esquive et déplacements contextuels ;
- capacités individuelles ;
- interactions environnementales ;
- exploration, infiltration ou investigation si prévues par la mission ;
- appel du mécha selon zones, cooldowns et règles d'équilibrage.

Ne pas inventer de valeurs de dégâts, cadence, portée, temps de recharge ou formules. Les valeurs doivent venir du design combat et du tuning documentés.

## 7. Système hybride d'attribution des méchas

Chaque pilote confirmé possède un **mécha signature**. Les joueurs peuvent aussi débloquer et utiliser d'autres méchas compatibles.

### 7.1 Mécha signature
- association narrative et visuelle claire ;
- silhouette, cockpit, animations et effets identifiables ;
- capacités ou synergies propres si approuvées ;
- progression de maîtrise ;
- dialogues/réactions spécifiques si prévus ;
- valeur affective et de collection sans rendre les autres choix inutiles.

### 7.2 Méchas interchangeables
- acquisition via campagne, défis ou autres systèmes approuvés ;
- compatibilité pilote/machine définie par données, pas par conditions dispersées dans le code ;
- équipements et configurations sauvegardables ;
- limites d'équilibrage documentées ;
- aperçu 3D, inspection, comparaison et essai en zone d'entraînement.

### 7.3 Familles de conception proposées
Les six familles ci-dessous sont une taxonomie de travail, non un canon déjà verrouillé :
- **ASSAULT** : polyvalence.
- **TITAN** : défense et présence lourde.
- **AERIAL** : mobilité verticale et déplacement aérien.
- **PHANTOM** : mobilité tactique et repositionnement.
- **SIEGE** : puissance lourde et contrôle de zone.
- **SUPPORT** : assistance, protection et utilité.

Les classes doivent se différencier par la sensation de contrôle, pas uniquement par les statistiques.

### 7.4 Fiche technique de chaque mécha
ID, nom, classe, dimensions, masse fictionnelle, silhouette, matériaux, cockpit, pilote signature, compatibilités, locomotion, vitesse relative, accélération, inertie, saut/propulsion, arsenal fictif, capacités, énergie, surchauffe, armure, points d'impact, animations, audio, VFX, modules, LOD, budget mémoire, coût CPU/GPU, progression, provenance des assets et tests.

## 8. Combat mécha et états mécaniques

Le mécha doit donner une sensation de masse, d'inertie et de puissance, tout en restant contrôlable. Les différences de classe doivent se lire dans les animations, le son, les déplacements, la caméra et l'interface.

Systèmes :
- déplacement mécanique et rotation ;
- saut, propulsion ou vol seulement si le modèle le permet ;
- attaques à distance et rapprochées selon l'arsenal fictionnel ;
- compétences et systèmes spéciaux ;
- énergie et surchauffe ;
- blindage/intégrité ;
- état de pièces et détérioration visuelle ;
- animations d'impact et de récupération ;
- destruction/désactivation scénarisée ou gameplay selon règles ;
- retour au pilote lorsque permis.

Les dégâts localisés sont d'abord une représentation de gameplay fictive et visuelle. Toute simulation doit rester abstraite, lisible et adaptée à l'équilibrage.

## 9. Déploiement et retour au pilote

### Déploiement
1. Vérifier la zone et les restrictions de mission.
2. Afficher une indication de déploiement claire.
3. Jouer l'arrivée ou l'activation propre au mécha.
4. Animer l'ouverture du cockpit et l'installation du pilote.
5. transférer contrôle, caméra, audio et HUD de façon atomique.
6. Confirmer le nouvel état sans perdre les entrées.

### Retour
- vérifier la sécurité et l'autorisation de sortie ;
- immobiliser la machine ;
- ouvrir cockpit et jouer l'animation ;
- transférer caméra, input, audio et HUD ;
- restaurer le contrôle du pilote.

Les transitions peuvent être cinématiques en contexte narratif et raccourcies en combat. Prévoir une interruption contrôlée, une récupération d'erreur et des tests de perte de focus.

## 10. Missions et campagne

Chaque mission contient :
- ID, chapitre, titre, région et durée cible ;
- synopsis sans spoiler et briefing complet ;
- objectifs principaux/secondaires ;
- restrictions de déploiement mécha ;
- séquences à pied et mécha ;
- graphe de navigation et points de contrôle ;
- rencontres et menaces ;
- événements environnementaux ;
- conditions de réussite/échec ;
- sauvegardes et reprise ;
- récompenses et déblocages ;
- dialogues, cinématiques et audio ;
- critères d'accessibilité ;
- critères QA.

Archétypes possibles : exploration, enquête, défense, extraction, sauvetage, escorte, infiltration, containment, affrontement de boss. Ils ne sont validés que s'ils respectent le canon et les LOTs sources.

## 11. Ennemis et boss

Les NULLBORN et autres menaces doivent avoir des silhouettes, comportements, états, sons, télégraphes et fonctions écologiques distincts. Un ennemi n'est pas une simple recoloration.

Chaque fiche décrit : identité, lore, échelle, locomotion, perception, états IA, signaux de danger, fenêtres de vulnérabilité, réactions, placement, VFX, audio, animation, budget et cas de test.

Les boss ont plusieurs phases si le récit le justifie, des signaux lisibles, des changements d'arène et des transitions clairement communiquées. Les combats alternent intelligemment contraintes à pied et mécha.

## 12. Hub, hangar et garage

Le hub NEW EDEN (si confirmé par le canon) est un espace fonctionnel. Les zones proposées :
- centre de commandement ;
- salle de briefing ;
- hangar principal ;
- atelier et maintenance ;
- garage de configuration ;
- centre de recherche ;
- zone d'entraînement ;
- archives/codex ;
- espaces narratifs.

Le hangar doit présenter des méchas à échelle cohérente, plateformes, bras de maintenance, techniciens, éclairage, écrans, animations et audio d'ambiance. Les interactions 3D ne remplacent pas des fonctions de menu indispensables : fournir une navigation accessible et rapide.

## 13. Progression

Quatre pistes distinctes :
1. **Pilote** : niveau, maîtrise, capacités, équipement et cosmétiques.
2. **Mécha** : maîtrise, modules, configurations et améliorations.
3. **Compte/collection** : archives, succès, découvertes et éléments cosmétiques.
4. **Multijoueur** : classement et récompenses propres aux modes en ligne.

Chaque ressource doit avoir source, dépense, plafond, persistance, équilibrage et méthode de récupération. Pas de pay-to-win ni de monétisation prédatrice sans approbation explicite.

## 14. Couches de puissance et ORION

Les couches CORE, RUNE, RESONANCE et ECLIPSE sont référencées dans les documents historiques. Leurs règles exactes doivent être importées des LOTs approuvés, puis reclassées pour pilote/mécha. Pour chaque couche : conditions d'activation, ressource, coût, récupération, durée, cooldown, interactions, HUD, VFX, audio, accessibilité, équilibrage et tests.

ORION reste un système du projet. Ne pas lui attribuer une personnalité, une voix, un contrôle autonome de mécha ou des fonctions nouvelles sans source approuvée. Son rôle peut être adapté à l'assistance solo et au renseignement.

## 15. Multijoueur

Le multijoueur est optionnel et conçu comme une couche séparée :
- profils de mode et règles ;
- matchmaking et lobby ;
- autorité serveur pour résultats et progression compétitive ;
- synchronisation réseau des pilotes, méchas, animations et effets ;
- gestion de latence et interpolation ;
- reconnexion et abandon ;
- anti-triche côté serveur ;
- modération et sécurité sociale ;
- télémétrie et coûts d'exploitation ;
- tests de charge et dégradation contrôlée.

Ne pas implémenter de PvP en réseau réel avant la validation du vertical slice solo et du modèle technique. Les tailles d'équipes et formats de match restent OPEN DECISION.

## 16. UX, accessibilité et confort

Le jeu doit prendre en charge les commandes tactiles Android et prévoir les entrées PC/manette selon les plateformes retenues. Options : sensibilité caméra, inversion axes, remappage si possible, taille/position/opacité HUD, main gauche, sous-titres, taille du texte, réduction des flashes, shake, motion blur et VFX, contraste, indicateurs non basés uniquement sur la couleur, hold/toggle et pause claire.

## 17. Audio, animation et VFX

Chaque pilote et mécha possède une identité audio et animée. Les états, événements et transitions doivent être documentés, synchronisés et testables. Les télégraphes de danger ne doivent jamais être masqués par les effets. Les profils faibles doivent conserver les informations gameplay tout en réduisant les effets coûteux.

## 18. Exigences de qualité

- Aucun bouton mort.
- Aucun faux écran fonctionnel.
- Aucun asset placeholder présenté comme final.
- Pas de géométrie primitive en remplacement des modèles finaux.
- Greybox uniquement dans scènes internes explicitement identifiées.
- Pas de contenu propriétaire copié.
- Aucun test/build/asset revendiqué sans preuve.
- Toutes les fonctionnalités doivent avoir états vides, chargement, succès, erreur et indisponibilité.
- Sauvegarde et reprise testées.
- Mesures réelles séparées des estimations.

## 19. Vertical slice prioritaire

Une zone représentative, un pilote canonique, son mécha signature, un mécha additionnel de test si assets disponibles, un ennemi à pied, une menace mécha ou boss, une mission courte, hub/hangar minimal, UI pilote et mécha, déploiement/retour, progression/sauvegarde et mesures de performance.

Le slice doit prouver la boucle pilote → mécha → pilote, pas produire tout le contenu du jeu.

## 20. Décisions encore ouvertes

Moteur ; résultats benchmark ; roster final ; méchas signatures exacts ; nombre final de machines ; capacités et valeurs ; formats/tailles multijoueur ; serveurs et coûts ; portée du monde ouvert ; périmètre de lancement ; modèle de mise à jour ; politique de contenu hors ligne. Ne pas combler ces inconnues par invention : tenir un registre de décisions.

## 21. Statuts de production
CONCEPT · DOCUMENTED · APPROVED / LOCKED · IMPLEMENTED · BUILD SUCCEEDED · TESTED · VALIDATED · DELIVERED · SUPERSEDED. Chaque statut exige une preuve adaptée. Un commit n'est pas un build ; un build cloud n'est pas un test sur appareil.
