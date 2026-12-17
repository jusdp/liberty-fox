# Publication Windows x64

Le workflow Liberty Fox Windows est volontairement inactif sans configuration. La branche de référence est main. Les versions signées n’embarquent pas le filtre local des stratégies Windows. Le nom produit Windows est Liberty Fox. La version interne suit Firefox. Le tag identifie la version de distribution.

## Avant la candidature

1. Activer GitHub Actions pour le fork. Exiger la double authentification, les revues avant fusion et la protection de main, des workflows et des tags liberty-v*. Confirmer les rôles dans SIGNING.md.
2. Configurer LIBERTY_WINDOWS_RUNNER dans les variables Actions du dépôt. Indiquer le label d’un runner Windows x64 éphémère accepté par SignPath, avec PowerShell 7, Git, Rust, SDK et outils Visual Studio, droits pour installer MozillaBuild, 32 Go de RAM conseillés, chemins sans espaces et au moins 50 Gio libres après checkout. Les petits runners standard sont insuffisants. Un grand runner peut être payant. Ne jamais exposer ce runner aux PR externes.
3. Depuis Actions, sélectionner Liberty Fox Windows puis Run workflow sur main. Ce mode produit des artefacts de test non signés, sans publier. Vérifier les modes portable et standard, les politiques, le produit, la confidentialité et les droits sur les marques. Pour la candidature, publier après revue une première préversion de test clairement indiquée non signée avec lien vers la Code signing policy et attribution conditionnelle. Ne pas présenter le projet comme accepté.
4. Justifier la maintenance, les utilisateurs et la filiation avec une branche amont normalement signée. Vérifier les licences des dépendances et les [conditions](https://signpath.org/terms). [Déposer la candidature](https://signpath.org/apply).

## Après acceptation

Installer l’application GitHub SignPath pour ce seul dépôt et suivre le [guide officiel](https://docs.signpath.io/trusted-build-systems/github). Faire vérifier la provenance GitHub Actions de ce dépôt, la référence, le workflow et la compilation. Configurer une archive ZIP contenant uniquement firefox.exe à la racine, traitement PE Authenticode horodaté, nom de produit imposé Liberty Fox et version du produit conforme à celle du build. Refuser tout fichier supplémentaire. Exiger une approbation humaine à chaque signature.

Créer les environnements signpath et github-release, limités aux tags protégés liberty-v*. Donner au jeton le seul rôle de soumission. Ne jamais enregistrer le jeton dans Git.

| Emplacement | Paramètres |
| --- | --- |
| Secret de signpath | SIGNPATH_API_TOKEN |
| Variables de signpath | SIGNPATH_ORGANIZATION_ID, SIGNPATH_PROJECT_SLUG, SIGNPATH_POLICY_SLUG, SIGNPATH_ARTIFACT_SLUG |
| Variable de github-release | SIGNPATH_CERT_SHA256, empreinte SHA-256 du certificat final vérifiée auprès de SignPath, 64 caractères hexadécimaux sans séparateurs |
| Variables du dépôt | LIBERTY_WINDOWS_RUNNER et, en dernier, SIGNPATH_READY avec la valeur true |

Après revue, créer sur le dernier commit main un tag léger tel que liberty-v1.0.0 puis pousser uniquement ce tag. Attendre la demande dans SignPath et vérifier le contenu avant approbation. La publication échoue si le certificat, la version, le produit ou l’horodatage ne correspondent pas. Le délai de signature est de 110 minutes. En cas de rotation du certificat, vérifier la nouvelle empreinte avant de mettre à jour la variable. Supprimer SIGNPATH_READY suspend les nouvelles demandes. Ne pas réutiliser un tag existant.

Le fichier .sha256 accompagne le ZIP. Ce contrôle ne remplace pas une vérification de provenance. Le script de mise à jour demande l’empreinte Windows du signataire (40 caractères), distincte du SHA-256 utilisé en CI. La mise à jour des postes reste manuelle.
