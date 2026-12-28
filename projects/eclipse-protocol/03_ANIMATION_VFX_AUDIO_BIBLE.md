# ECLIPSE PROTOCOL — ANIMATION, VFX & AUDIO BIBLE V2.0
## Identité cinématique du pilote et de son mécha

## 1. Principes
L'animation, les effets et le son sont des systèmes gameplay, pas une couche décorative. Chaque état doit être lisible, synchronisé et scalable. Les signaux de danger et les informations de combat ont priorité sur le spectacle. Les animations doivent avoir des transitions, interruptions et fallbacks.

## 2. Animation des pilotes
Catalogue minimal :
- idle variations, breathing, gaze, posture shifts ;
- walk, jog, sprint, stop, turn, start/stop transitions ;
- jump/land si prévu ;
- aim, fire, reload, equipment swap selon arsenal ;
- dodge/evade ;
- ability start/loop/end ;
- hit reaction, stagger, recovery ;
- interact, terminal, door, pickup ;
- cockpit approach, entry, seat, exit ;
- cinematic gestures et expressions faciales.

Pour chaque clip : ID, durée, rig, root-motion policy, blend-in/out, interruption priority, event markers, sockets, LOD, mobile fallback, source asset et statut d'approbation.

## 3. Animation des méchas
Catalogue :
- idle mechanical loop ;
- startup / shutdown ;
- walk cycle par masse/classe ;
- run/heavy movement si autorisé ;
- acceleration, deceleration, pivot, turn-in-place ;
- jump, takeoff, hover, boost, landing selon le modèle ;
- arme/outil deploy and retract ;
- attack wind-up, action, recovery ;
- ability activation/loop/end ;
- impact reactions par zones ;
- damaged locomotion ;
- cockpit open/close et pilot entry/exit ;
- disable/destruction states selon mission.

Les méchas doivent avoir une masse perceptible : anticipation, transfert de poids, compression des articulations, inertie et contact au sol. Les classes ne partagent pas une animation générique recolorée.

## 4. Système de transition
Le passage pilote↔mécha est une transaction d'état :
1. vérifier conditions de mission et zone ;
2. verrouiller brièvement les entrées incompatibles ;
3. lancer animation/événement de déploiement ;
4. transférer caméra, contrôleur, HUD, audio listener et ciblage ;
5. confirmer l'état final ;
6. en cas d'échec, restaurer l'état précédent sans softlock.

Prévoir versions cinématiques, rapides et interrompues. Tests de spam input, perte de focus, collision, pause et chargement.

## 5. VFX
Familles :
- anomaly residue et distorsion ;
- cockpit/servo activation ;
- thruster exhaust ;
- landing dust et debris ;
- weapon muzzle/projectile/impact fictifs ;
- shield/energy response ;
- ability cast ;
- overdrive ;
- damage sparks, smoke et surface changes ;
- boss telegraphs ;
- environment particles ;
- UI confirmation, warning et critical state.

Règles :
- pooling et budgets par classe ;
- LOD et distance culling ;
- éviter l'écran saturé ;
- préserver les télégraphes ;
- reduced-effects mode ;
- pas de flash agressif obligatoire ;
- séparer effets purement cosmétiques et signaux gameplay.

## 6. Audio
### Pilotes
Pas, textile, équipements, voix, respirations et interactions selon contexte.

### Méchas
Servos, actuateurs, articulations, masse, propulsion, cockpit, armement fictionnel, énergie, refroidissement et dégâts. Chaque classe doit avoir une signature sonore distincte.

### Monde
Ambiances régionales, vent, météo, installations, anomalies, créatures et réverbération spatiale.

### UI
Navigation, sélection, confirmation, alerte, erreur, progression et transitions. Pas de sons répétitifs agressifs.

### Musique
Thèmes de campagne, exploration régionale, combat à pied, combat mécha, boss et transitions. Adaptive music par événements avec mixage qui préserve dialogues et télégraphes audio.

## 7. Synchronisation
Les animations utilisent des event markers pour sons, VFX, hitboxes fictives, caméra et changements d'état. Les événements critiques doivent être déterministes autant que possible. Les effets réseau doivent tolérer latence et perte de paquets sans désynchroniser les états de jeu.

## 8. Caméra
- caméra pilote troisième personne ;
- caméra mécha avec recul et échelle adaptés ;
- paramètres de sensibilité, inversion et shake ;
- collision camera et obstruction recovery ;
- transitions pilot/mecha sans saut de position ;
- boss framing qui ne cache pas télégraphes ;
- option réduction du mouvement.

## 9. Budget et QA
Pour chaque animation/VFX/audio : coût CPU/GPU/mémoire, nombre d'instances, distance d'activation, LOD, pooling, mix priority, fallback mobile et test associé. Vérifier foot planting, glissement, clips, socket alignment, timing audio, VFX cleanup, interruptions, transitions et lisibilité à faible qualité.

Aucun asset n'est FINAL sans source, provenance/licence, aperçu, import test et approbation.
