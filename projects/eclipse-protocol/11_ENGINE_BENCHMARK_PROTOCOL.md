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
