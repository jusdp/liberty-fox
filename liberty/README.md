# Liberty Fox pour Windows x64

Extrayez toute l’archive dans un nouveau dossier accessible en écriture. Lancez **app\firefox.exe**. Le choix fait partie du navigateur. Il n’y a plus de lanceur LibertyFox.exe. Le fichier app\liberty.ini active cette fonction dans le paquet.

- Oui sélectionne le profil portable dans Data\Profile. Gardez ensemble app, Data et mode.txt. Aucun service ni élévation n’est demandé. Windows peut conserver des traces hors du dossier.
- Non installe pour le compte courant dans %LOCALAPPDATA%\Programs\LibertyFox\app. Utilisez ensuite le raccourci Liberty Fox ou firefox.exe dans ce dossier. Le profil reste dans %LOCALAPPDATA%\LibertyFox\Profile. Le dossier extrait reste indépendant.
- Annuler quitte sans enregistrer le choix.

Une installation existante ne doit pas être écrasée en choisissant Non. Utilisez le processus de mise à jour. Les profils explicitement indiqués en ligne de commande et les tâches techniques sont exemptés du choix.

## Préférences

Dans about:config, définissez liberty.newtab.url sur une adresse HTTP ou HTTPS. Laissez la valeur vide pour rétablir la page habituelle. Les extensions déjà responsables des nouveaux onglets, le mode privé et la désactivation de la page restent prioritaires. Placez vos politiques dans app\distribution\policies.json et vérifiez about:policies après redémarrage.

## Distribution et mises à jour

Les paquets de test non signés sont destinés au développement local. Sur un poste géré, obtenez l’approbation du service informatique. Une signature n’accorde pas de permission d’exécution.

Pour mettre à jour, fermez le navigateur et sauvegardez le profil. Vérifiez la provenance du nouveau paquet et l’identité du signataire. Définissez $empreinte avec l’empreinte du certificat de l’éditeur reçue par un canal de confiance. Depuis le dossier de la nouvelle version signée extraite séparément, exécutez dans PowerShell une seule des commandes suivantes selon votre installation.

    .\Update.ps1 -PublisherThumbprint $empreinte -Destination "$env:LOCALAPPDATA\Programs\LibertyFox"
    .\Update.ps1 -PublisherThumbprint $empreinte -Destination "G:\Mon dossier portable"

Le script conserve le profil, le choix et le fichier policies.json existant. Il sauvegarde les fichiers précédents dans previous-*. Il n’effectue aucun téléchargement automatique. La signature de l’exécutable ne couvre pas les autres fichiers du ZIP.

## Désinstallation et confidentialité

Fermez le navigateur. En mode standard, retirez le dossier %LOCALAPPDATA%\Programs\LibertyFox et le raccourci Liberty Fox du menu Démarrer. Conservez le profil %LOCALAPPDATA%\LibertyFox jusqu’à sauvegarde des données souhaitées. En mode portable, sauvegardez Data avant de retirer le dossier extrait. La suppression du profil efface les données locales.

[Code signing policy](SIGNING.md) · [Confidentialité](PRIVACY.md)
