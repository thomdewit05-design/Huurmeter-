# Open punten

Stand: 15-11-2026. Geraadpleegde bronnen: zie [BRONNEN.md](BRONNEN.md).

## A. Niet geverifieerd (waarde staat er, maar niet uit een geraadpleegde officiële tekst)

| # | Wat | Waar | Status |
|---|-----|------|--------|
| A1 | Datum inwerkingtreding Wet betaalbare huur = **2024-07-01** | `prijsopslagen.inwerkingtredingWetBetaalbareHuur` | Art. 8a noemt alleen "het tijdstip van inwerkingtreding". Gemarkeerd `geverifieerd: false`; de app toont een waarschuwing als de datum gebruikt wordt. Graag bevestigen (Staatsblad / inwerkingtredingsbesluit). |
| A2 | Segmentgrenzen **143 / 186 punten** | `segmenten` | **Opgelost (15-11-2026).** Art. 13 lid 1 onder a Wet op de huurtoeslag: € 932,93 (= 143 punten in de huurtabel); art. 2 lid 1 Besluit huurprijzen woonruimte: de grens is de huurprijsgrens bij 186 punten. Let op art. 2 lid 2: een woning die bij aanvang boven 186 punten zat, zakt tijdens het contract niet onder die grens door minder WOZ-punten (nog niet in WWSKit verwerkt). |
| A3 | Verwachte uitkomsten van de tien voorbeeldwoningen | `WWSKit/Tests/Fixtures/*.json`, veld `verwacht` | **Besluit Thom (15-11-2026), afwijking van spec §4:** de build hoeft niet te wachten op deze waarden. Woningen zonder uitkomst worden overgeslagen; een ingevulde uitkomst die afwijkt, laat de build falen. Zolang niets is ingevuld, is niet getoetst of Huurmeter gelijk rekent met de officiële Huurprijscheck. Invulblad: `docs/VOORBEELDWONINGEN.md`. |
| A4 | Beleidsboek waarderingsstelsel zelfstandige woonruimte (Huurcommissie) | – | **Niet geraadpleegd.** Alles is gebaseerd op de wettekst en de toelichting. Het Beleidsboek kan veel van de punten in B oplossen; het is ook de bron voor de meetregels in fase 3. |

## B. De bron is hier niet eenduidig; gekozen interpretatie graag bevestigen

1. **Rubrieknummering wijkt af van de spec.** De wet nummert: 10 = gemeenschappelijke parkeerruimten,
   11 = WOZ-waarde, 12 = bijzondere voorzieningen (zorgwoning, video-aanbel, laadpaal). Prijsopslagen zijn
   geen rubriek maar een opslag op de maximale huur (art. 8a). WWSKit volgt de wet.
2. **Energie-Index precies 0,6** valt in geen klasse (A++: "EI < 0,6"; A+: "0,6 < EI ≤ 0,8").
   WWSKit geeft dan de fout `nietEenduidig`, in plaats van te gokken.
3. **Laadpaal**: in de tabel valt die onder rubriek 12, in de toelichting bij rubriek 10 wordt hij in rubriek 10
   meegeteld. Gekozen: rubriek 12. Verschil zit alleen in de afronding per rubriek en in de grondslag voor de zorgwoningopslag.
4. **WOZ-minimumwaarde (€ 85.806)**: de tekst zegt "en anders een minimumwaarde". Gekozen: alleen als terugval
   (geen WOZ-waarde en geen taxatie), **niet** als ondergrens bij een lagere WOZ-waarde. De spec spreekt van "inclusief minimumwaarde"; graag checken.
5. **WOZ per m² afronden op centen**: staat niet in de regel, maar volgt uit rekenvoorbeeld 1 van de toelichting
   (€ 398.000 / 70 m² → 23,49466942). Overgenomen.
6. **11.2 uitzonderingsregel**: de bijlage zegt "onderdelen 1 tot en met 10 en 12", de toelichting
   "1 tot en met 8 en 12". Gekozen: de bijlage.
7. **11.2 en zorgwoning lopen in een cirkel** (de zorgopslag rekent met 11.1; 11.2 rekent met 12).
   Gekozen: zorgopslag op 11.1 vóór de verhoging naar 40 punten.
8. **+50 punten rijksmonument** (contract vóór de Wet betaalbare huur, art. 8a lid 2): opgeteld bij het
   eindtotaal, ná de cap op de WOZ.
9. **"Woning tot 40 m²"** (11.1 onder a): opgevat als kleiner dan 40 m², na afronding op hele m².
10. **Rubriek 7 (€ 332 per punt)**: gekozen voor gewone deling gevolgd door afronding op 0,25 (dus geen hele
    punten per volle € 332).
11. **Rubriek 6**: de grens voor extra voorzieningen (maximaal de punten voor douche/bad) is toegepast op de hele
    woning, niet per badkamer. Meerdere baden en douches in één ruimte worden in paren van 7 punten geteld.
    Mengkranen tellen per stuk. Wastafel en meerpersoonswastafel in hetzelfde vertrek hebben elk een eigen maximum.
12. **Rubriek 8 en 9**: als gedeelde ruimten verschillende aantallen adressen hebben, wordt de oppervlakte per
    ruimte op hele m² afgerond (de toelichting zegt "per categorie").
13. **Rubriek 3**: "woningen die zonder koeling voldoende koel kunnen blijven" (NTA 8800-label met oververhittingsrisico
    "laag") kunnen ook tot 2 punten krijgen. Niet geïmplementeerd, want onduidelijk hoeveel punten per wat.
14. **Geldigheid energielabel**: het Bbl rekent tien jaar vanaf de **datum van opname**, niet vanaf de
    registratiedatum (spec, scherm 6). De invoer vraagt dus om de opnamedatum. Of labels van vóór het Bbl
    (NEN 7120, Energie-Index) een andere geldigheid hadden, is niet nagezocht.
15. **Contracten van vóór de Wet betaalbare huur**: art. 12a laat het oude art. 2 gelden. Voor die contracten
    kunnen andere segmentgrenzen gelden (oude liberalisatiegrens). WWSKit waarschuwt, maar rekent dat niet door.
16. **Boven 186 punten**: de tabel loopt tot 250 punten, maar WWSKit geeft dan "vrije sector, geen maximum".
17. **Afronding van de maximale huur na prijsopslag**: niet voorgeschreven. Gekozen: op hele centen (0,5 cent naar boven).
18. **Eisen aan een vertrek** (breedte 1,50 m over 80%, vrije hoogte 2,10 m, raam 0,5 m², ventilatie, stopcontact):
    WWSKit controleert alleen de minimumoppervlakte; de rest moet de gebruiker in de app aangeven. In de bron is
    het stuk "50% van de oppervlakte of over een oppervlakte van 11 m²" slecht opgemaakt.
19. **Oppervlakte type I-parkeerplek in de WOZ-oppervlakte**: bij een gedeelde garage is onduidelijk welke
    oppervlakte meetelt. De invoer neemt de opgegeven oppervlakte over (bedoeld: de eigen plek).
20. **Rubriek 9**: maximum en koeling uit rubriek 3, en rubriek 7, zijn voor gedeelde ruimten niet uitgewerkt.

## C. Vooruitkijken

- Op wetten.overheid.nl staan al wijzigingen aangekondigd per **01-01-2027** voor Bijlage I en de
  Uitvoeringsregeling. Daarvoor komt `wws-zelfstandig-2027.json` erbij; de app kiest het bestand op peildatum.
- Fase 2 kan pas als A3 is ingevuld en de groene build er is, of als je besluit fase 2 alvast te starten.

## D. Fase 2 (schermen 1 t/m 7)

1. **Niet op een echt toestel getest.** De app-code is gecompileerd via GitHub Actions (macOS, Xcode), maar
   niemand heeft hem nog in de simulator of op een iPhone doorgelopen. Graag een eerste rondje in Xcode.
2. **Bouwjaar uit de BAG**: bij meerdere panden neemt de app het oudste bouwjaar. Bij verbouw tot woning kan
   een ander jaar gelden; de gebruiker kan het aanpassen.
3. **COROP-gebied Amsterdam/Utrecht** wordt aan de gebruiker gevraagd (alleen bij kleine woningen uit 2018 t/m
   2022). Automatisch afleiden uit de gemeente kan later met een gemeente-COROP-tabel.
4. **Sanitair**: de vragenlijst ondersteunt maximaal twee badkamers en telt wastafels in andere kamers als één per kamer.
5. **Gedeelde ruimtes en parkeren**: één gedeelde woonruimte, één gedeelde berging en één groep parkeerplekken.
   Complexere situaties (verschillende aantallen adressen per plek) vragen later een uitgebreider scherm.
6. **Privacy**: "Adres opzoeken" stuurt postcode en huisnummer naar PDOK. Dat staat in Info; voor het
   App Store-privacylabel is dat geen gegevensverzameling door de app zelf, maar laat dit nog checken.
7. **Bundel-ID en team**: voorlopig `nl.huurmeter.app` (zie open punt in de spec).

## E. Fase 3 (inmeten met RoomPlan)

1. **Niet op een toestel met LiDAR getest.** De scan is gecompileerd (CI), maar RoomPlan werkt alleen op een
   iPhone Pro met LiDAR. Graag een proefscan van een rechthoekige én een L-vormige kamer, en de uitkomst
   vergelijken met een rolmaat.
2. **Meethoogte**: het WWS meet van muur tot muur op 1,50 m hoogte. RoomPlan geeft de vloerpolygoon; bij rechte
   muren is dat hetzelfde. Plinten, scheve muren of een uitstekende vensterbank kunnen een klein verschil geven.
3. **Schuin dak en schachten** vult de gebruiker zelf in als af te trekken m² (spec §6). De app rekent die
   oppervlakte niet zelf uit de scan.
4. **Meerdere vloervlakken** (bijv. een kamer met een opstap): de app telt alle vloervlakken op en tekent het grootste.
5. **Plattegrond**: één PNG per ruimte (1200 × 1200), bewaard op het toestel voor het dossier van fase 4.
   Deuren zijn als onderbreking in de muur getekend, ramen blauw.
6. **Beleidsboek** (A4) is nog steeds niet geraadpleegd; de meetregels komen uit de toelichting in het Besluit
   (opgenomen als `meetregels` in het regelbestand).

## F. Fase 4 (PDF-dossier, brief, StoreKit)

1. **Brieftekst laten nalezen** door iemand met huurrechtkennis (stond al in de spec). De brief vraagt om
   verlaging naar de maximale huur, noemt bij een contract jonger dan zes maanden de toetsing van de
   aanvangshuur (art. 7:249 BW) en anders in algemene termen de Huurcommissie. Geen wetsartikelen voor de
   procedure na zes maanden: dat graag laten aanvullen.
2. **App Store Connect**: product `nl.huurmeter.app.dossier` (niet-verbruikbaar, richtprijs € 9,99) moet nog
   worden aangemaakt. Tot dan werkt de aankoop alleen in de simulator via `Configuratie/Huurmeter.storekit`.
3. **Dossier**: A4-PDF met kerncijfers, ruimtes (gescand of handmatig), puntentelling met tussenstappen en
   bron per rubriek, prijsopslag, plattegronden, bewijsfoto's, bronnen en de disclaimer op elke pagina.
   Persoonsgegevens van de huurder staan er niet in; die vult de huurder zelf in de brief in.
4. **Brief alleen bij te hoge huur**: in de vrije sector of als de huur niet te hoog is, toont de app uitleg in plaats van een brief.

## G. Fase 5 (afwerking)

1. **Schermafbeeldingen**: de CI-job is op verzoek van Thom weggehaald (15-11-2026). De UI-tests in
   `HuurmeterUITests/` blijven bestaan; in Xcode maken ze met de demowoning dezelfde schermafbeeldingen
   (Product → Test, daarna de bijlagen in het testrapport).
2. **Toegankelijkheid**: `performAccessibilityAudit()` zit in dezelfde UI-tests en draait dus alleen nog lokaal.
   Laatst bekende bevinding: "Dynamic Type font sizes are partially unsupported" op het woningscherm
   (element nog onbekend). Een echte VoiceOver-ronde en een test met de grootste tekstgrootte blijven nodig.
3. **Demovlaggen** `-demo` en `-demoOntgrendeld` werken alleen in ontwikkelbuilds (DEBUG), zodat de betaalde
   inhoud in de winkelversie niet zonder aankoop te openen is.
4. **Privacy-manifest** (`PrivacyInfo.xcprivacy`): geen tracking, geen verzamelde gegevens, geen API's met reden.
5. **Icoon**: eigen ontwerp (huis met meter). Laat het eventueel nog door een ontwerper verfijnen.

## H. Extra functies (november 2026)

1. **Huurverhoging middenhuur**: het maximale percentage voor 2026 is niet in een geraadpleegde bron gevonden
   (formule: Uitvoeringswet art. 10 lid 4). De app zegt dan dat het maximum niet te bepalen is. Graag aanvullen.
2. **EP-Online**: vraag een gratis API-sleutel aan op apikey.ep-online.nl en zet hem als GitHub-geheim
   `EP_ONLINE_API_KEY`. Zonder sleutel verbergt de app de knop. Let op: de sleutel zit dan in de app en is
   daaruit te halen; controleer of de voorwaarden van de RVO dat toestaan, of zet later een eigen tussenserver op.
3. **Widget**: op verzoek uit de app gehaald (november 2026), omdat ondertekenen met de API-sleutel de App Group
   niet kon aanmaken. De code staat nog in de git-geschiedenis en `WidgetGegevens` in HuurmeterCore. Terugzetten
   kan nadat de App Group `group.nl.huurmeter.app` en het App ID `nl.huurmeter.app.widget` handmatig in het
   developer-account zijn aangemaakt.
4. **Contract scannen, hele woning scannen, aanrecht meten**: niet op een toestel getest.
5. **Stappenplan Huurcommissie**: termijnen uit BW 7:249, 7:252-254, 7:257, 7:259-260 en 7:262; leges uit het
   Besluit huurprijzen woonruimte art. 4. Er is geen juridische toets op de teksten gedaan; laat ze bij twijfel
   nalezen door bijvoorbeeld een huurteam.
6. **Gebreken**: de app toont alleen de ondergrens uit art. 6 lid 1 (20/30/40% van de huur). Het gebrekenboek van
   de Huurcommissie (de werkelijke percentages per gebrek) is niet opgenomen.
7. **Servicekosten**: de normbedragen voor gas, water en elektriciteit (Bijlage VIII) hangen af van CBS-prijzen per
   jaar; de app noemt alleen de hoeveelheden. De lijst van wat als servicekosten mag worden gerekend (Besluit
   servicekosten) is niet opgenomen: die bron was hier niet bereikbaar.
8. **Kamers (WWS onzelfstandig)** – gekozen interpretaties, graag bevestigen:
   - De m² van rubriek 1 en 2 (privé plus uw deel van gedeelde ruimten) worden na optellen op hele m² afgerond,
     zoals bij zelfstandige woningen (de toelichting onder A geldt "van overeenkomstige toepassing").
   - Verwarming, keuken en sanitair in een binnenruimte die met meerdere adressen wordt gedeeld, tellen in
     rubriek 9 (volgt het rekenvoorbeeld in de toelichting bij rubriek 9).
   - Rubriek 7 (gehandicaptenvoorzieningen): kosten / € 332 zonder afronding vooraf, gelijk aan de berekening voor
     zelfstandige woningen.
   - Rubriek 13 "minder dan 8 m²" gebruikt de toegerekende m² uit rubriek 1.
   - Bij 0 punten of minder geeft de huurprijstabel (die begint bij 1 punt) geen bedrag; de app toont dan geen maximum.
   - Het COROP-gebied kiest de gebruiker zelf; er is geen koppeling van gemeente naar COROP-gebied opgenomen.
   - Zorgwoning, parkeren en laadpaal zitten in de rekenkern maar nog niet in het kamerscherm.
   - De kamerinvoer wordt bewaard voor één kamer (op het toestel), niet per woning.
9. **Engelse versie**: vertaald zijn de schermen, vragen, rubrieknamen, stappenplannen en gebrekencategorieën.
   Bewust Nederlands gebleven: de conceptbrief en het PDF-dossier (voor verhuurder en Huurcommissie), de
   bronvermeldingen en de rekenstappen per rubriek. De vertalingen zijn niet door een moedertaalspreker nagelezen.
   De CI-stap "Engelse vertalingen controleren" meldt teksten die Xcode vindt maar die nog geen vertaling hebben.
   Ook de App Store-teksten (docs/APP-STORE.md) zijn nog alleen Nederlands.
10. **Betaalmuur voor de maximale huur**: de maximale huur en het verschil staan nu achter de eenmalige aankoop
    (advies € 9,99, zie docs/PRIJS.md). Pas in App Store Connect naam en beschrijving van het product
    `nl.huurmeter.app.dossier` aan naar "Volledige uitkomst" (het ID blijft hetzelfde). Wie de app al kocht voor
    dossier en brief, krijgt de maximale huur er automatisch bij.

## I. Regels 2027 (bijgewerkt op 15-12-2026)

Bron: de beleidsboeken Waarderingsstelsel zelfstandige en onzelfstandige woonruimte van de Huurcommissie, versie
januari 2027, en het nieuwsbericht van 29-10-2026 over het Besluit optimalisatie regelgeving voor de verhuur (Borv,
Stb. 2026, 267). De wettekst zelf (wetten.overheid.nl) was niet te raadplegen: de site laat geen automatische
downloads meer toe. Controleer de regelbestanden tegen de wettekst zodra dat kan.

**Verwerkt** (`wws-zelfstandig-2027.json`, `wws-onzelfstandig-2027.json`, geldig vanaf 1-1-2027):
- huurprijstabellen per 1-1-2027 (zelfstandig 40–250 punten, kamers 1–250 punten, formule boven 250 punten);
- zelfstandig: geen aftrek meer zonder buitenruimte; los bad + losse douche tellen apart (10 punten),
  bad/douchecombinatie 7; klein rijksmonument (< 40 m²) deler € 233; minimale WOZ-waarde als ondergrens;
  WOZ-prijsopslag bij toepassing van de cap op de WOZ;
- kamers: aftrek van 4 punten per situatie bij toegang via andermans privévertrek en omgekeerd (vervangt de regel
  over een vertrek van de verhuurder).

**Nog niet gepubliceerd op 15-12-2026 – niet geschat, aanvullen zodra bekend** (de minister stelt ze eind december vast):
1. Kengetallen WOZ voor beschikkingen 2027 (waardepeildatum 1-1-2026): onderdeel I en II, kleine nieuwbouw en klein
   rijksmonument. Tot die tijd kan de app in 2027 alleen rekenen met de WOZ-beschikking 2026 (waardepeildatum 1-1-2025).
2. Minimale WOZ-waarde per 1-1-2027. Zonder WOZ-waarde kan de app in 2027 dus niet rekenen (melding); met een
   WOZ-waarde volgt een waarschuwing dat het minimum nog onbekend is.
3. COROP-gemiddelden voor kamers met waardepeildatum 1-1-2026.
4. Huurverhogingspercentages 2027 voor midden- en vrije sector (de huurverhogingscheck gebruikt nog de regels 2026;
   sociale huur loopt tot 1-7-2027).
5. Grens sociale huur 2027 (huurtoeslaggrens): 143 punten overgenomen van 2026, gemarkeerd als niet geverifieerd;
   de app toont daarbij een waarschuwing.

**Twijfel in de bron**
6. Huurprijstabel zelfstandig, 96 punten: de Huurcommissie vermeldt € 622,71; het patroon wijst op € 627,71.
   De gepubliceerde waarde is overgenomen en de app waarschuwt bij precies 96 punten. Navragen of nalezen in de
   Uitvoeringsregeling.
7. In beide tabellen stonden verkeerde scheidingstekens (bijv. "1,552,86"); die zijn gelezen als € 1.552,86 enz.
   Er is geen cijfer gewijzigd.

**Nog niet verwerkt**
8. De Borv-regels gelden voor contracten die vanaf 1-1-2027 ingaan en voor huurverlagingsvoorstellen met een
   ingangsdatum vanaf 1-1-2027. De app kiest de regels nu op de datum van vandaag, niet op de ingangsdatum van het contract.
9. Wet toekomstbestendige Huurcommissie en Wet modernisering servicekosten (per 1-1-2027): gevolgen voor het
   stappenplan (o.a. schriftelijke gebrekenmelding, verzettermijn 6 weken), de gebrekenlijst en de servicekosten-check
   (o.a. glasbewassing, normbedragen) zijn nog niet verwerkt; de app gebruikt daar de teksten van 2026.
10. Overige Borv-wijzigingen die de beleidsboeken noemen maar hier niet zijn nagelopen: wastafels in verkeers- en
    buitenruimtes, minimale oppervlakte parkeerplaats (11,5 m²), verduidelijking/aftopping verwarming bij kamers.
