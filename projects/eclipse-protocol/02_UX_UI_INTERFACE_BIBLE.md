# ECLIPSE PROTOCOL — UX/UI & INTERFACE BIBLE V2.0
## Architecture pilote / mécha · Solo-first · Multijoueur facultatif

## 1. Identité visuelle

Créer une interface originale, premium, tactique et lisible. Les références de jeux servent uniquement à étudier la qualité de hiérarchie, la fluidité et la clarté. Aucun écran, icône, typographie, logo, composition ou asset d'un autre jeu ne doit être reproduit.

### Tokens chromatiques de travail
- EP-INK-950 #070B12 — fond profond.
- EP-INK-900 #0C1420 — fond secondaire.
- EP-SURFACE-800 #172332 — panneaux.
- EP-SURFACE-700 #223244 — panneaux élevés.
- EP-ICE-500 #72D9E8 — information active.
- EP-ICE-200 #C9F5FA — texte/accents lumineux.
- EP-HELIOS-500 #E7B65A — autorité HELIOS, usage modéré.
- EP-NULL-500 #A68BFF — anomalies et signaux NULL.
- EP-ALERT-500 #FF654F — danger critique.
- EP-STABLE-500 #7DD6B0 — confirmation.
- EP-TEXT-100 #EDF5F8 ; EP-TEXT-300 #A9BBC6 ; EP-DISABLED #63717C.

Ne pas transformer tout l'écran en néon. Les couleurs ont une fonction sémantique et doivent être accompagnées d'icônes, motifs ou libellés. Contraste à vérifier sur écran mobile.

## 2. Règles de mise en page
- Grille d'espacement 8 points.
- Marges de sécurité mobiles et zones système.
- Cibles tactiles principales d'au moins 48 dp lorsque possible.
- Typographie lisible, hiérarchie claire, chiffres alignés.
- Une action principale dominante par écran.
- Les informations critiques ne reposent jamais sur la couleur seule.
- Texte sur fond animé uniquement avec voile de contraste.
- Sur écran étroit, empiler les panneaux plutôt que réduire excessivement la police.
- Prévoir navigation clavier/manette pour la cible desktop.

## 3. Architecture de navigation

### Navigation principale
1. CONTINUE / campagne.
2. CAMPAIGN / carte et missions.
3. PILOTS / roster et profils.
4. HANGAR / méchas et garage.
5. ARMORY / équipements.
6. INTEL / codex et archives.
7. MULTIPLAYER / modes en ligne facultatifs.
8. SETTINGS / graphismes, commandes, audio et accessibilité.

Le multijoueur ne doit pas être le bouton principal par défaut au détriment de la campagne.

## 4. Inventaire des écrans obligatoires

### Démarrage
- Splash Studio/Game.
- Chargement réel par étapes, sans fausse progression.
- Continue / New Campaign / Settings / Credits.
- Sélection de sauvegarde et récupération en cas de données corrompues.
- Mode hors ligne et état réseau visibles si pertinents.

### Campagne
- Hub/Command Center.
- World Map.
- Mission Board.
- Mission Detail.
- Briefing.
- Préparation et déploiement.
- Pause.
- Résultats/Debrief.
- Journal de campagne et progression.

### Pilotes
- Pilot Roster.
- Pilot Profile.
- Viewer 3D plein corps, rotation/zoom/reset.
- Compétences et maîtrise.
- Tenues/cosmétiques.
- Historique narratif et voix uniquement après interaction utilisateur.

### Hangar / méchas
- Hangar Overview.
- Mecha Roster.
- Mecha Signature Profile.
- Mecha Inspection 3D.
- Mecha Comparison.
- Mecha Customization.
- Parts / Modules.
- Weapons / Loadout.
- Upgrade / Mastery.
- Deployment Preview.
- Training Simulator.
- Maintenance / état mécanique.

### Combat
- Pilot HUD.
- Mecha HUD.
- Boss HUD.
- Interaction prompts.
- Map/radar si approuvés.
- Pause et accessibilité en mission.

### Multijoueur facultatif
- Mode Select.
- Lobby.
- Party/Invite.
- Matchmaking.
- Ready Check.
- Match HUD.
- Results/Leaderboard.
- Reconnect/Disconnect.
Tous les écrans réseau doivent gérer attente, erreur, abandon, serveur indisponible et reconnexion.

### Systèmes
- Codex.
- Collection.
- Achievements.
- Settings.
- Controls.
- Accessibility.
- Audio.
- Credits.
- Save/Data management.

## 5. Main Menu
- Arrière-plan 3D cinématique ou rendu statique de secours.
- Logo ECLIPSE PROTOCOL et identité BGS.
- Bouton CONTINUE clairement dominant si sauvegarde existante.
- CAMPAIGN / NEW OPERATION.
- HANGAR.
- MULTIPLAYER (visiblement facultatif).
- CODEX et SETTINGS.
- Version du jeu et état réseau.
- Aucun bouton décoratif sans action réelle.

## 6. Pilot Selection / Profile
- Grille de portraits et silhouettes validées.
- Nom, statut de disponibilité, niveau et mécha signature.
- Filtres uniquement sur attributs réellement implémentés.
- Profil détaillé, viewer 3D, animations d'idle.
- Résumé narratif non spoiler, compétences, équipement et progression.
- Afficher clairement ce qui est verrouillé et la méthode d'obtention.
- Ne jamais inventer les données de personnages absentes du canon.

## 7. Hangar et Mecha Garage
- Présentation 3D à échelle cohérente.
- Sol/plateforme, éclairage d'inspection et caméra orbitale.
- Rotation, zoom, reset et vues front/side/back si modèle le permet.
- Fiche technique : classe, pilote signature, compatibilité, maîtrise, modules et état.
- Séparer SIGNATURE MECHA et OTHER UNLOCKED MECHA.
- Montrer les compatibilités et restrictions avant sélection.
- Les pièces changées doivent modifier le modèle visuellement.
- Comparaison avant/après avec valeurs réelles.
- Confirmation avant remplacement ou opération irréversible.
- États : locked, available, selected, incompatible, damaged, loading, error.

## 8. Pilot HUD
- Haut gauche : identité, santé et état pilote.
- Haut centre : objectif/phase/compte à rebours seulement si utile.
- Haut droite : carte ou renseignement approuvé.
- Bas gauche : stick de déplacement tactile.
- Bas centre : équipement et informations d'action.
- Bas droite : capacités, esquive et interactions.
- Bouton de déploiement mécha visible lorsque permis.
- Centre : réticule, ciblage et télégraphes.
- HUD personnalisable : échelle, opacité, position et main gauche.

## 9. Mecha HUD
- Haut gauche : intégrité/armure.
- Haut centre : objectif.
- Haut droite : radar et menace si approuvés.
- Bas gauche : déplacement.
- Bas centre : énergie, propulsion et surchauffe.
- Bas droite : capacités et systèmes.
- Centre : ciblage, verrouillage et indicateurs.
- État de pièces seulement si lisible et utile.
- Différencier nettement ce HUD de celui du pilote, sans changer de langage graphique.

## 10. Multijoueur
- Le statut du réseau doit être explicite.
- Indiquer mode, région/serveur, latence si mesurée, état de matchmaking.
- Confirmation avant quitter une partie.
- Reconnexion avec délai et résultat transparents.
- Aucun résultat compétitif validé uniquement par le client.
- Les récompenses et règles doivent être consultables avant le match.

## 11. Composants et états
Chaque bouton, panneau, carte, champ, onglet et élément interactif doit spécifier : default, focus, hover desktop, pressed, selected, disabled, loading, success, warning, error, locked/unavailable. Focus clavier visible. Retour tactile/sonore non intrusif. Aucun composant ne doit être seulement décoratif.

## 12. Motion design
- Micro-interactions : 100–160 ms.
- Boutons : 80–160 ms.
- Panneaux : 180–280 ms.
- Transitions écran : 280–450 ms.
- Inspection mécha : rotation stable et inertie réglable.
- Transitions pilote/mécha synchronisées avec animation, caméra, audio et input.
- Option réduction des mouvements.
Les timings sont des valeurs de départ à tester, pas des obligations rigides.

## 13. Accessibilité
Sous-titres réglables, contraste, taille texte, indicateurs iconographiques, réduction flash/shake/motion blur/VFX, options hold/toggle, remapping lorsque possible, sensibilité et inversion caméra, layouts tactiles alternatifs, pause et reprise robustes.

## 14. Critères d'acceptation UX
- Toutes les entrées navigables.
- Aucun dead button.
- Retour/back stack cohérent.
- Aucun chevauchement HUD critique.
- États loading/empty/error/locked présents.
- Sauvegarde et sélection persistantes.
- Textes localisables.
- Tests portrait/paysage selon orientation retenue.
- Test sur écran 720x1600 et écrans desktop.
- Les deux HUD sont distincts et lisibles.
