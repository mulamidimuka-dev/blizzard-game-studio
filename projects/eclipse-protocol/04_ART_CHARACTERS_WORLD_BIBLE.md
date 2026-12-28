# ECLIPSE PROTOCOL — ART, CHARACTERS & WORLD BIBLE V2.0

## 1. Direction artistique
Science-fiction cinématique, lisibilité tactique et matérialité crédible. Les personnages doivent avoir des silhouettes distinctes et des détails de fabrication cohérents. Les méchas doivent être conçus comme des machines articulées, pas des assemblages de primitives. Éviter le néon omniprésent.

## 2. Personnages pilotes
Les noms déjà présents dans les sources sont à préserver : XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL et VEIL NOCHTAR. Le roster jouable définitif et les détails individuels restent soumis à réconciliation des sources.

Chaque personnage requiert :
- character identity sheet ;
- face, expressions et proportions ;
- turnaround front/side/back ;
- silhouette en lecture à distance ;
- palette et matériaux ;
- tenue principale et pièces séparées ;
- accessoires et équipements ;
- cheveux et groom ;
- rig facial/corps ;
- poses et animations ;
- textures PBR ;
- LODs et budgets ;
- variantes cosmétiques approuvées ;
- provenance des références.

Ne pas inventer les données identitaires canoniques absentes. Toute proposition doit être étiquetée PROPOSED et soumise à validation.

## 3. Méchas
Chaque modèle doit avoir une silhouette immédiatement reconnaissable et une logique mécanique cohérente. Anatomie visuelle à concevoir selon la classe :
- tête/capteurs ;
- torse et châssis ;
- épaules et articulations ;
- bras et mains/outils ;
- jambes, pieds et locomotion ;
- cockpit et accès pilote ;
- réacteurs/propulseurs selon modèle ;
- modules, ports et points d'attache ;
- panneaux d'armure et surfaces de maintenance ;
- matériaux, usure et états visuels.

Le modèle final doit être riggé, articulé et animé. Les pièces personnalisables doivent être réellement séparées et compatibles avec le système d'assemblage.

## 4. Familles visuelles proposées
ASSAULT : proportions équilibrées, lecture polyvalente.  
TITAN : masse visuelle, blindage et stabilité.  
AERIAL : silhouette légère, systèmes de propulsion et contrôle vertical.  
PHANTOM : lignes compactes, mobilité et signature visuelle discrète.  
SIEGE : structure lourde et modules de soutien à distance.  
SUPPORT : modules utilitaires, capteurs et dispositifs d'assistance.  
Ces familles restent des propositions à confirmer avec le design et le canon.

## 5. Matériaux et PBR
Définir métal peint, métal brut, alliages, céramique, composites, verre, textile, caoutchouc, surfaces lumineuses et matières anormales. Chaque matériau doit spécifier albedo/base color, roughness, metallic, normal, AO et emissive si pertinent. Les surfaces lumineuses servent l'information, pas la décoration permanente.

## 6. Tenues et personnalisation
Les tenues pilotes sont construites en pièces cohérentes : combinaison, veste, protections, gants, bottes, harnais, accessoires. Les variantes doivent conserver l'identité du personnage et respecter le canon. Les skins mécha doivent modifier le rendu sans masquer la silhouette ni les signaux gameplay.

## 7. Régions
### NEW EDEN
Hub humain et infrastructure urbaine potentielle. Contraste entre zones habitées, commandement, maintenance et traces de l'événement.

### WHITE VEIL
Froid, visibilité particulière, surfaces gelées et installations isolées. Ne pas rendre tout blanc : maintenir contrastes et repères.

### ABYSS-9
Profondeur, espaces confinés/industriels, verticalité et ambiance audio contrôlée.

### RED FRONTIER
Territoire ouvert, exposition environnementale, infrastructures et abris tactiques.

### HELIOS ARC
Géométrie maîtrisée, sécurité, technologie institutionnelle et couches d'accès.

### NULL SECTOR
Instabilité visuelle et spatiale contrôlée, points d'ancrage de navigation et identité anormale forte.

Le lore exact et les relations géographiques doivent provenir des sources canoniques. Les descriptions ci-dessus sont des briefs artistiques de travail.

## 8. Environnements et microdétails
Chaque zone comprend architecture primaire, modules secondaires, props interactifs, signalétique, débris, végétation/faune si canon, éclairage, météo, effets, audio et points d'intérêt. Les détails doivent renforcer le récit et l'échelle. Microfaune et insectes cybernétiques sont ambiants, instanciés, non bloquants et cullés à distance, sauf mission les transformant explicitement en menace.

## 9. Hangar et installations
Hangar principal à échelle crédible : plateformes, passerelles, ascenseurs, bras de maintenance, consoles, techniciens, zones d'inspection, éclairage d'atelier et audio mécanique. Prévoir navigation 3D et alternative UI directe.

## 10. Pipeline de production d'assets
1. vérification canon ;
2. brief et références autorisées ;
3. concept et silhouette ;
4. turnaround ;
5. matériaux/couleurs ;
6. modélisation ;
7. retopologie/UV ;
8. textures PBR ;
9. rig/skin ;
10. animation ;
11. collision/LOD ;
12. import moteur ;
13. lighting review ;
14. profiling ;
15. licence/provenance ;
16. validation.

## 11. Standards
- échelle cohérente entre pilote, cockpit et mécha ;
- pivots et sockets documentés ;
- nomenclature stable ;
- unités et axes documentés ;
- textures compressées selon cible ;
- LOD testés ;
- collisions séparées du mesh visuel ;
- matériaux optimisés ;
- source editable conservée ;
- aucune image de concept présentée comme modèle 3D intégré ;
- aucune licence supposée.

## 12. Asset manifest
Chaque asset : asset_id, nom, catégorie, version, source, auteur, licence, fichier source, format, taille, dimensions, textures, rig, animations, LOD, dépendances, statut, validation et emplacement. Aucun asset marqué IMPLEMENTED/FINAL sans preuve de présence et test d'import.
