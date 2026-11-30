# Firebase voor REALITY.EXE

Het Firebase-project is [reality-exe-ar-g7x](https://console.firebase.google.com/project/reality-exe-ar-g7x/overview).
De Firestore-database gebruikt de Europese regio `europe-west1`. FlutterFire
leest de clientconfiguratie uit `lib/firebase_options.dart` voor web en de
gewone app, en uit `ar_mobile/lib/firebase_options.dart` voor de mobiele AR-app.
Het project gebruikt Flutter 3.44.0 en `cloud_firestore` 6.5.0 met `firebase_core`
4.10.0. Deze Firestore-versie bevat de correctie voor de Xcode-build met Swift
Package Manager. [Firestore-releaseopmerkingen](https://pub.dev/packages/cloud_firestore/changelog)

## Gegevens per account

| Pad | Inhoud |
| --- | --- |
| `users/{uid}` | `agentName` |
| `users/{uid}/repairs/{glitchId}` | `repairedAt` en `durationSeconds` |

Flutter luistert naar het profiel en de herstellingen. XP, level, stabiliteit en
prestaties worden daaruit berekend. De vaste missie-ID’s staan in Dart, Unity en
de regels. Unity doet na een voltooide AR-puzzel een geauthenticeerde REST-commit
met een serverdatum. De voorwaarde `exists: false` houdt het eerste resultaat
per missie bij. Bij opnieuw spelen gebruikt Unity die eerste tijd als doel.

`firestore.rules` controleert de UID en de velden. Elke speler kan alleen zijn
eigen profiel en voortgang lezen en wijzigen. **Voortgang wissen** verwijdert de
eigen herstellingen en behoudt de agentnaam. Wie de oude app gebruikte, kan lokaal
bewaarde gegevens via **Profiel → Eerdere voortgang importeren** aan het huidige
account koppelen. De import vult ontbrekende gegevens aan.

## Testen met de Firebase Emulator Suite

Voer deze opdracht uit vanuit de hoofdmap en laat de terminal open.

```sh
npx --yes firebase-tools@14.22.0 emulators:start --project demo-reality-exe --only auth,firestore
```

Start de Flutter-webversie met de emulators vanuit een tweede terminal.

```sh
flutter run -d chrome --web-port 8765 --dart-define=FIREBASE_EMULATOR=true
node test/firestore_rules_test.mjs
```

De emulator bewaart alleen testaccounts en testgegevens. Gebruik het cloudproject
voor de volledige mobiele AR-keten. De browser toont de Flutter-schermen en de
live Firestore-voortgang.

## Een eigen cloudproject koppelen

Schakel in Firebase Console **Authentication → Sign-in method → Email/Password**
in. Maak Cloud Firestore aan en voer vanuit de hoofdmap het volgende uit. Gebruik
jullie eigen Firebase Project ID.

```sh
firebase login
flutterfire configure --project JULLIE_PROJECT_ID --platforms=web,android,ios
firebase deploy --only firestore:rules --project JULLIE_PROJECT_ID
cd ar_mobile
flutterfire configure --project JULLIE_PROJECT_ID --platforms=android,ios
```

FlutterFire genereert de platformconfiguratie. De Firebase-clientconfiguratie mag
in Git. Een service-accountbestand is voor deze implementatie overbodig. Flutter
vraagt een Firebase ID-token op het moment dat Unity de herstelling gaat opslaan.
