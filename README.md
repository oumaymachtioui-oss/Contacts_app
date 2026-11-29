# Mon Répertoire

Application Flutter de gestion de contacts connectée à une API REST FastAPI.
Les données de l’API sont stockées dans SQLite; les mots de passe sont hachés et
les routes des contacts sont protégées par un jeton JWT.

## Démarrer le serveur l’API FastAPI

Depuis la racine du projet, dans PowerShell :

```powershell
py -m venv backend\.venv
.\backend\.venv\Scripts\Activate.ps1
python -m pip install -r backend\requirements.txt
$env:JWT_SECRET = python -c "import secrets; print(secrets.token_urlsafe(32))"
python -m uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000
Laissez cette fenêtre ouverte. L’API est accessible sur http://localhost:8000/docs.
```

Le fichier SQLite `backend\contacts.db` est créé au premier démarrage. La
documentation interactive de l’API est disponible à
`http://localhost:8000/docs`. Gardez `JWT_SECRET` privé et utilisez HTTPS et
des origines CORS restreintes en production.

## Démarrer Flutter

Dans un autre terminal :

```powershell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run
```

La commande `setup` prépare le stockage SQLite utilisé par la version Chrome.

L’émulateur Android utilise `http://10.0.2.2:8000`; le navigateur et les autres
cibles locales utilisent `http://localhost:8000` ou `http://127.0.0.1:8000`.
Pour un téléphone physique, remplacez l’adresse dans
`lib\services\api_client.dart` par l’adresse IP locale de l’ordinateur qui
exécute l’API. L’API et Flutter doivent être sur le même réseau.

## Architecture

- `lib/screens/` contient les écrans de connexion, d’accueil, d’ajout et de
  détail d’un contact.
- `lib/providers/contacts_model.dart` expose les contacts et observe le
  `ContactRepository` ainsi que le retour du réseau et de l’application au premier plan.
- `lib/services/` contient le dépôt local-first, les dépôts REST et SQLite,
  l’import/export CSV ainsi que l’authentification. Les contacts sont conservés
  dans un cache SQLite local et synchronisés avec FastAPI; le backend enregistre
  les données dans `backend\contacts.db`. Les modifications hors ligne restent
  dans une file d’attente locale jusqu’au retour du réseau.
- `lib/theme/app_theme.dart` centralise le thème.
- `lib/l10n/app_fr.arb` et `lib/l10n/app_ar.arb` définissent les textes en
  français et en arabe. Pour régénérer les localisations : `flutter gen-l10n`.
- Les favoris, le tri par nom/date, les actions d’appel/SMS et l’import/export
  CSV sont disponibles depuis l’écran des contacts et les détails.

## Tests

```powershell
flutter analyze
flutter test
```

La CI GitHub exécute l’analyse et les tests, puis construit les versions Web
pour Chrome et Android.

## Publication Android

Une clé de signature locale `android/upload-keystore.jks` et les paramètres
`android/key.properties` sont configurés pour le build release. Ces fichiers sont
ignorés par Git. Pour construire l’APK après configuration de l’environnement :

```powershell
flutter build apk --release
```

## Routes principales

- `POST /inscription` et `POST /login`
- `GET /personnes`, `POST /personnes`
- `GET /personnes/{id}`, `PUT /personnes/{id}`, `DELETE /personnes/{id}`

Les routes des contacts nécessitent l’en-tête `Authorization: Bearer <jeton>`.
