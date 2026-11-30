# Koppeling met de cursus en de projectvereisten

De vereisten komen uit de presentatie *MobileDevelopmentAR*, pagina 25. De implementatie
is vergeleken met de hoofdstukken Flutter, Unity en Vuforia en de drie Flutter-workshops.

## Projectvereisten in REALITY.EXE

| Vereiste | Implementatie |
| --- | --- |
| Zelfgekozen onderwerp | Drie oorspronkelijke puzzels rond fouten in een simulatie. |
| Minstens één AR-vorm in Unity en Vuforia | Drie fysieke kaarten met Vuforia Image Targets. Elke 3D-puzzel staat onder haar eigen target. |
| Firebase Authentication en een Firestore NoSQL-database | Registreren, aanmelden en afmelden met e-mail en wachtwoord. Profielen en herstellingen staan per Firebase UID in Firestore. |
| Firestore lezen binnen de AR-ervaring | Flutter deelt de opgeslagen tijd met Unity. Bij een herkansing wordt die tijd het doel van de 3D-puzzel en vergelijkt Unity beide speeltijden. |
| Firestore schrijven vanuit de AR-ervaring | Na drie opgeloste fases schrijft Unity de herstelling via de Firestore REST API. Flutter levert op dat moment een vers ID-token. |
| Unity geïntegreerd in Flutter en gegevensuitwisseling | De scanner opent Unity via Flutter Embed. Beide kanten sturen JSON met een sessie-ID. Flutter toont de uitkomst na de Firestore-bevestiging. |
| Professionele Flutter-interface | Gedeeld Material 3-thema, duidelijke missie- en laadstatussen, invoervalidatie en adaptieve navigatie. |
| Modulaire code | Flutter splitst modellen, pagina’s, widgets, services en repositories. Unity splitst puzzels, invoer, tracking, HUD en Firestore-communicatie. |

## Flutter-hoofdstukken en workshops

| Cursusonderdeel | Toepassing in dit project |
| --- | --- |
| Introduction, Get started en Creating your first app | Flutter 3.44.0, `MaterialApp`, `Scaffold`, aparte pagina’s en gedeelde widgets. |
| Designing the UI with Widgets, Building a Stateful App en workshop 1 | Widgets en formulieren met lokale schermstatus in `setState`, onder meer de scanner en filters. |
| Firebase project and Firestore, Firebase Authentication en workshop 2 | Configuratie met FlutterFire CLI, `AuthService`, een auth gate met `StreamBuilder`, registratie, profiel en afmelden. |
| Firestore data in a ListView | Een repository luistert in realtime naar het profiel en de op datum gesorteerde herstellingen. De missiegeschiedenis toont updates uit Firestore. |
| Forms and validation | `Form`, validators, controllers en opslagfeedback bij aanmelden, registreren en het wijzigen van de agentnaam. |
| Firestore security rules | Profiel en herstellingen zijn toegankelijk voor hun eigenaar. Regels controleren toegestane velden, missie-ID en duur. |
| Architecture and state management | Aparte verantwoordelijkheid per laag. `GameService` geeft veranderingen door met `ChangeNotifier`. |
| Material 3, Responsive and adaptive UI, Accessibility en Debugging | Centraal thema, SafeArea, NavigationBar en NavigationRail, tekstlabels, tests met grote tekst, analyse en foutmeldingen. |
| Workshop 3 | JSON van Flutter naar Unity, raycasting naar 3D-colliders, een vers Firebase ID-token, een REST-write vanuit C# en pas daarna een opslagbevestiging aan Flutter. |

## Unity en Vuforia

- De Unity-projectstructuur volgt de basislessen met GameObjects, transforms, componenten,
  MonoBehaviour, materialen, colliders en scènes. De eigen puzzels gebruiken animatie en geluid.
- Vuforia 11.4.4 komt uit de Git-package van de cursus. De drie kaartafbeeldingen zitten als
  **From Database**-targets in de Vuforia Device Database. De Unity-scène bevat een ARCamera.
- De Android-runner gebruikt Flutter Embed 2.0.0, AR Foundation, OpenGLES3,
  IL2CPP en ARM64. Impeller staat in de Android-runner uit zoals in het
  hoofdstuk Flutter integration. Vuforia verzorgt de tracking in de scène.
- De Unity-les over Firestore gebruikt HTTP vanuit C#. De app past dat toe op
  herstellingen onder de ingelogde UID. De Firestore-regels gelden ook voor Unity.
- Vlakke kaarten passen bij beeldherkenning. Objectherkenning vraagt een echt 3D-object
  als anker. Locatie-AR vraagt een plaatsgebonden spel. De projectfiche vraagt één werkende
  AR-vorm en de drie kaarten gebruiken die vorm in drie verschillende puzzels.

## Bronnen

- [Cursuswebsite met Flutter, Unity en Vuforia](https://itf-mobiledevelopment.netlify.app/)
- [Workshop 2 · Firebase in Flutter](https://itf-mobiledevelopment.netlify.app/flutter/workshop-2-firebase-swiping)
- [Workshop 3 · Flutter, Unity en Firestore](https://itf-mobiledevelopment.netlify.app/flutter/workshop-3-unity-ar-firestore)
- [Unity · Firebase en Firestore](https://itf-mobiledevelopment.netlify.app/unity/firebase-firestore)
- [Vuforia · Single image tracking](https://itf-mobiledevelopment.netlify.app/vuforia/single-image-tracking)
- [Vuforia · Flutter integration](https://itf-mobiledevelopment.netlify.app/vuforia/flutter-integration)
