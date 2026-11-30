# Projectvoorstel — REALITY.EXE

## Teamleden

| Naam | GitHub-gebruikersnaam |
| --- | --- |
| [Volledige naam invullen] | nickhsm |
| [Volledige naam invullen] | SeppeVanroy05 |

## Thema en onderwerp

REALITY.EXE is een mobiele AR-game. De echte wereld blijkt een computersimulatie
waarin fouten ontstaan. De speler is een agent die deze glitches onderzoekt en
herstelt. Het controlecentrum en de voortgang staan in Flutter. De speler scant
een fysieke kaart om een interactieve 3D-puzzel in Unity te openen.

De eerste versie bevat drie missies: een klein zwart gat stabiliseren, een
zwaartekrachtcode herstellen en een ontsnapt digitaal wezen vangen.

## Noodzakelijke pagina's

1. **Dashboard:** wereldstabiliteit, XP, level en volgende actieve missie.
2. **Glitch database:** alle glitches met zoeken en filters voor actief/hersteld.
3. **Glitch details:** verhaal, opdracht, moeilijkheid, beloning en bijbehorende kaart.
4. **AR-scanner:** missie kiezen, kaart tonen en de Unity-camera openen.
5. **Prestaties:** vrijgespeelde en nog vergrendelde achievements.
6. **Profiel:** agentnaam wijzigen, voortgang en missiegeschiedenis bekijken.

## AR flavor en meerwaarde

We gebruiken **marker-based AR met Vuforia Image Targets in Unity**. De kaart
vormt het anker voor een 3D-object. De speler tikt op echte 3D-colliders via
raycasting en lost een puzzel op terwijl de kaart in beeld blijft.

De meerwaarde is dat fouten uit het verhaal zichtbaar worden op de tafel van de
speler. De speler moet een fysieke afbeelding herkennen en de virtuele inhoud
in de echte omgeving herstellen. AR is daarmee nodig om missies te voltooien;
het is meer dan een losse 3D-viewer.

Voor de eerste versie gebruiken we de drie dinokaarten uit workshop 1 als
herkenningskaarten. We koppelen deze aan onze eigen glitchmodellen. De Image Targets zijn gemaakt in **Vuforia Target Manager** en de database is geïmporteerd in Unity.
In de Unity-scène staat voor elke missie een Image Target met **Type: From Database**.
De puzzel staat als child onder het bijbehorende Image Target, zoals in de cursus.
De trackingkwaliteit moet nog op een echte telefoon getest worden.

## Welke data gebruikt de app?

- **Glitches:** vaste ID, naam, beschrijving, moeilijkheid, instructie, kaart, XP en aantal stappen.
- **Profiel:** Firebase-account met e-mail en wachtwoord en een agentnaam in Firestore.
- **Herstellingen:** glitch-ID, voltooiingsdatum en gespeelde tijd.
- **Berekende voortgang:** XP, level, wereldstabiliteit en prestaties.
- **AR-inhoud:** afbeeldingen, 3D-objecten, materialen, colliders en puzzelregels in Unity.

Het profiel en de herstellingen staan per Firebase UID in Firestore. Flutter
luistert naar beide gegevensbronnen en werkt de schermen bij. Spelers kunnen
hun voortgang meenemen naar een ander toestel door zich aan te melden.

## Data die AR nodig heeft

Flutter stuurt bij de start de glitch-ID, een nieuwe sessie-ID en de versie van
het berichtcontract. Flutter stuurt ook de eerste gespeelde tijd uit Firestore
mee als die al bestaat. Bij een herkansing toont Unity die tijd als doel en
vergelijkt het de tijden wanneer de speler de puzzel voltooit. Unity gebruikt
de bijbehorende afbeelding, scèneobjecten en interactieregels. Vuforia heeft cameratoegang en een eigen licentiesleutel
nodig. De sleutel blijft buiten Git.

## Data die AR verandert

Unity meldt bij voltooiing de glitch-ID, sessie-ID, opgeloste fases en gespeelde
tijd aan Flutter. Flutter controleert het bericht en geeft Unity een vers
Firebase ID-token. Unity maakt vervolgens het Firestore-document van de
herstelling aan met een serverdatum en bevestigt de uitkomst aan Flutter.

Het glitch-ID is de document-ID. Een tweede poging overschrijft de eerste
tijd niet. Flutter leidt de beloning en de nieuwe wereldstabiliteit af uit
de bijgewerkte Firestore-gegevens.

## Haalbaarheid en afbakening

We beperken de eerste versie tot drie kaarten en drie korte puzzels.
Unity gebruikt eenvoudige eigen 3D-vormen, zodat het project niet afhankelijk
is van grote externe modellen. De oefenscène werkt zonder camera in de editor.
De echte camera-ervaring vereist nog een geldige Vuforia-sleutel en
end-to-endtests op Android.

De Flutter-interface is cross-platform opgezet. De eerste Unity-integratie is
op Android gericht. De mobiele runner bevat ook een iOS-configuratie. De
Firebase-keten moet op een fysiek toestel samen met de camera worden getest.
