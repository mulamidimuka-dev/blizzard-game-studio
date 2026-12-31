# CRINGE FARTOM - obtenir l'APK Android

Le workflow Android est déjà installé dans ce dépôt.

## La seule action manuelle restante

1. Télécharge le fichier `cringe-fartom-build-ready.zip` fourni dans la conversation.
2. Ouvre l'onglet **Code** de ce dépôt : https://github.com/mulamidimuka-dev/blizzard-game-studio
3. Choisis **Add file → Upload files**.
4. Envoie le ZIP à la racine du dépôt. Le nom doit rester exactement `cringe-fartom-build-ready.zip`.
5. Valide **Commit changes** sur la branche `main`.

Le dépôt contient déjà le workflow `.github/workflows/cringe-fartom-android.yml`. L'ajout du ZIP déclenche automatiquement GitHub Actions. Aucune commande à exécuter sur ton téléphone ou ton PC.

## Récupérer l'APK

Ouvre l'onglet **Actions**, puis le workflow **CRINGE FARTOM - Android APK**. Quand l'exécution est terminée avec le statut vert **Success**, ouvre son exécution et télécharge l'artefact **CRINGE-FARTOM-APK**. Décompresse l'artefact : il contient `app-debug.apk`.

Si l'exécution échoue, ouvre le journal du job et partage-moi le message d'erreur pour que je corrige le workflow ou le projet.

**Important :** le dépôt et le workflow sont préparés, mais l'APK n'est pas encore compilé. Il ne sera disponible qu'après l'envoi du ZIP et une compilation réussie.
