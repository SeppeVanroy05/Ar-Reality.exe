# Code begrijpen, stap voor stap

## 1. Begin bij main.dart

`lib/main.dart` initialiseert Firebase via `firebase_bootstrap.dart` en opent
`RealityApp`. `AuthGate` volgt met een `StreamBuilder` de aanmeldstatus. Na
aanmelden wordt voor die UID de Firestore-voortgang geladen.

De versie in `ar_mobile/lib/main.dart` start dezelfde `RealityApp`, maar geeft
ook een functie mee die het Unity-scherm kan maken. Daardoor hoeven we de zes
gewone schermen niet tweemaal te schrijven.

## 2. Wat is een model?

Een model is een klasse met gegevens. `Glitch` beschrijft een missie.
`RepairRecord` beschrijft een voltooide missie. Deze klassen weten niets over
knoppen, kleuren of de camera.

De vaste missies staan in `lib/data/glitches.dart`. Nieuwe beschrijving?
Verander ze daar. Een nieuwe missie toevoegen vraagt ook een Unity-puzzel en kaart.

## 3. Waarom aparte pagina's en widgets?

Elke pagina heeft een eigen bestand. Zo vind je het zoekveld in
`database_page.dart` en het formulier in `profile_page.dart`.

Een `GlitchCard` is een herbruikbaar stukje interface. Het toont een missie en
krijgt een `onTap`-functie mee. Het beslist zelf niet hoe de database werkt.

`StatelessWidget` gebruik je voor weergave zonder eigen veranderlijke waarden.
`StatefulWidget` gebruik je bijvoorbeeld voor een zoekterm, de geselecteerde
filter of een laadstatus. `setState` laat Flutter dat scherm opnieuw tekenen.

## 4. Waar staan de spelregels?

`GameService` volgt de Firestore-stream en stuurt de nieuwe voortgang door via
`ChangeNotifier`. `PlayerProgress` leidt de spelstatus af uit de herstellingen.
Het vaste Firestore-document per missie bewaakt de eenmalige XP-beloning.

`ListenableBuilder` in de hoofdpagina luistert naar die melding. Het dashboard,
profiel en de andere pagina's gebruiken daarna dezelfde bijgewerkte voortgang.
Er is geen extra state-managementpakket nodig.

XP, level en prestaties worden uit de herstellingen berekend. We bewaren geen
losse XP-teller die per ongeluk kan afwijken van de missiestatus.

## 5. Wat doet een repository?

Een repository leest en schrijft gegevens. `FirestoreProgressRepository`
luistert naar `users/{uid}` en `users/{uid}/repairs`, sorteert de
missiegeschiedenis en bewaart de agentnaam. `LegacyProgressRepository` leest
eventuele voortgang uit de oude app voor een eenmalige import.

## 6. Wat betekent async/await?

Opslaan en laden duurt even. Een `Future` stelt het resultaat voor dat later
beschikbaar wordt. Met `await` wacht die functie tot het resultaat er is.
De interface kan intussen een laadindicator tonen.

Daarom worden opslaanknoppen tijdelijk uitgeschakeld. Na een `await` controleert
een pagina met `mounted` of ze nog in beeld mag veranderen. Je voorkomt daarmee
een `setState` op een pagina die de gebruiker al gesloten heeft.

## 7. Hoe loopt één missie door de app?

1. Je kiest Mini Black Hole op de Flutter-detailpagina.
2. De scanner vraagt de mobiele runner om het Unity-scherm te openen.
3. Unity meldt dat het klaar is. Flutter stuurt de missie-ID, een nieuwe sessie-ID en de vorige speeltijd uit Firestore als doel bij een herkansing.
4. Vuforia herkent de kaart. Unity plaatst het zwarte gat op het Image Target.
5. `PointerInput` schiet een onzichtbare straal vanuit de camera door je tikpositie.
6. Een `TapTarget` op de collider geeft de tik door aan `BlackHoleMission`.
7. De puzzel controleert timing en ladingen. Drie verzegelde kernen melden voltooiing.
8. `RealityBridge` stuurt een JSON-bericht naar Flutter.
9. `ArBridge` controleert of missie, sessie en aantal stappen kloppen.
10. Flutter haalt een vers Firebase ID-token op. `FirestoreRest` in Unity schrijft de herstelling naar Firestore.
11. Na bevestiging meldt Unity dat de herstelling is opgeslagen. De Firestore-stream ververst XP, status en prestaties.

JSON is gewoon tekst met benoemde velden, zoals `{"glitchId":"glitch_001"}`.
Een sessie-ID koppelt berichten aan de huidige poging. De Firebase UID en de
Firestore-regels begrenzen toegang tot de gegevens van het account.

## 8. Waar vind ik de Unity-code?

- `GlitchMission`: gedeelde start-, stop-, tracking- en voltooiingsregels.
- `BlackHoleMission`: draaiende kernen, twee ladingen per kern en een tijdvenster.
- `GravityMission`: toont lichtcodes van twee, drie en vier knoppen en controleert de invoer.
- `EntityMission`: beweegt het wezen en de lokvogels, regelt het schild en telt drie geldige treffers.
- `PointerInput`: muis/touch omzetten naar een 3D-raycast.
- `TargetTracking`: trackingstatus doorgeven aan de puzzel.
- `ArBootstrap`: Vuforia starten; de Image Targets staan vooraf ingesteld in de scène.
- `RealityBridge`: starten vanuit Flutter en resultaten terugsturen.
- `FirestoreRest`: één geauthenticeerde schrijfactie per herstelling met een serverdatum.
- `MissionHud`: opdracht, voortgang, tijdsdoel en herhalen van de lichtcode.
- `MissionEffects`: ringen, vonken en korte geluiden; deze klasse beslist niet of een actie juist is.

De drie spellen houden dezelfde uitkomst aan: drie voltooide fases. Daardoor blijft het
bericht naar Flutter hetzelfde. `AdvanceTime` verplaatst de spelklok en animaties;
`Update` roept dat elke frame aan. De editorcontroles kunnen diezelfde klok gericht
vooruitzetten om schilden, lichtcodes en kaartverlies te testen.

De editorbestanden onder `Assets/Reality/Editor` zijn hulpmiddelen voor het
maken en controleren van scènes. Je hoeft die niet eerst te begrijpen om de
puzzels te wijzigen. De scènes staan al klaar en zijn gewoon bewerkbaar.

## 9. Bewuste keuzes

We gebruiken gewone klassen, `setState`, een kleine service en repositories.
Er zijn twee Flutter-startpunten, maar er is maar één implementatie van de UI.
Dit voorkomt dat een ontbrekende Unity-export het werken aan Flutter blokkeert.

De Dart-bestandsnamen en klassen zijn Engels, zoals in de cursus en Flutter.
De uitleg, foutmeldingen en opmerkingen zijn Nederlands.
