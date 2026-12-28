# Vuforia-database REALITY_EXE_V2

De database is aangemaakt in het Vuforia-account van de gebruiker, met toestemming
om de database en targets te maken. Bestaande lesdatabases zijn behouden.

Open `REALITY_EXE_V2` in [Target Manager](https://developer.vuforia.com/develop/databases).

| Targetnaam | Afbeelding | Afmeting in meters (breedte × hoogte) | Missie | Status in Target Manager |
| --- | --- | --- | --- | --- |
| glitch_001 | glitch_001.png | 0.200000 × 0.122000 | Mini Black Hole | Zie Target Manager |
| glitch_002 | glitch_002.png | 0.200000 × 0.122000 | Gravity Error | Zie Target Manager |
| glitch_003 | glitch_003.png | 0.300000 × 0.183000 | Entity Escaped | Zie Target Manager |

De kaart van `glitch_003` staat in Target Manager op 0.30 m. `ConfigureDatabase` schaalt
de puzzel mee, zodat die op papier even groot is als de andere. De breedte van de afbeelding op papier
moet 20 cm zijn. Houd de oorspronkelijke verhouding aan.

De originele download voor Unity Editor staat in
`unity/Database/REALITY_EXE_V2.unitypackage`. De geïmporteerde database staat in:

- `unity/RealityUnity/Assets/StreamingAssets/Vuforia/REALITY_EXE_V2.xml`
- `unity/RealityUnity/Assets/StreamingAssets/Vuforia/REALITY_EXE_V2.dat`

De preview-afbeeldingen uit de officiële export staan in
`Assets/Editor/Vuforia/ImageTargetTextures/REALITY_EXE_V2`.

In `RealityAR.unity` staan de drie Image Targets met **Type: From Database**,
**Database: REALITY_EXE_V2** en hun eigen targetnaam. De juiste puzzel staat onder
elk target. Er worden geen Image Targets vanuit losse textures aangemaakt tijdens
het spelen.

De Unity-exportcontrole controleert de componenten, child-puzzels en aanwezigheid
van de XML en DAT. De Vuforia-licentiesleutel moet nog lokaal toegevoegd worden
zoals uitgelegd in `UNITY_STARTEN.md`. Camera- en herkenningstests op een echte
telefoon zijn nog niet uitgevoerd.
