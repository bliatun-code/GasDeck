# GasDeck: illustrert konfigurasjonsguide

[Visningsgalleri: Deck og Digital med/uten bilde, valg og telemetrikilder](Visningsgalleri-norsk.md)

[Startside](../README.md) | [English](Configuration.md) | [Installasjon](GasDeck.md)

## Installasjon og oppgradering

**Ta først kopi av SD-kortet og modellene i ETHOS.** Ta med hele `/scripts/`, også løse `.cfg`- og `.dat`-filer med innstillinger, kildevalg og flytellere. Behold widgeten på modellen. Tidligere metodevalg og kilder beholdes. Et uendret oppsett kan fortsatt leses av 2026.12-v2. Endrer du **RX battery reserve** eller **Temperature WAV**, eller slår du av **Alert on estimate** eller **High temp alert**, lagres oppsettet som GD9. Da viser 2026.12-v2 en feilmelding om innstillingene og lar filene ligge urørt. Ved tilbakeføring gjenoppretter du modeller og skript fra samme kopi.

1. Last ned [GasDeck-2026.12-v3.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v3/GasDeck-2026.12-v3.zip). Åpne **FrSky Suite → Lua library → Install Lua Scripts**, velg ZIP-filen og trykk **Install scripts**. Ved manuell installasjon kopierer du alle seks utpakkede filer til `/scripts/GasDeck/`.
2. Start ETHOS på nytt og velg GasDeck i et felt som dekker hele skjermen. Åpne **Configure widget** og kontroller **2026.12-v3** øverst. Suite viser **26.12.3**. Hvis widgeten fortsatt viser feil versjon, fjern bare `/scripts/GasDeck/main.luac` og start på nytt.
3. Slå av **Synthetic preview** for ekte telemetri. **Full screen required** betyr at du må velge et fullskjermsfelt. Ved **Screen size unavailable** prøver appen å lese skjermmålene igjen.

[Skjermbildene](images/README.md) er fra X20RS-EU-simulatoren med ETHOS 26.2.1. Du kan bruke **Sensor setup** med **Advanced settings** avslått. De detaljerte oppsettsbildene nedenfor viser de ekstra feltene du får når du slår det på. Noen kildefelt står fortsatt tomme. Målingene og flyloggen er eksempler.

Tabellene viser forslag til kildevalg for TD SR18 og AES II. Velg kilder etter funksjon og enhet på din egen radio. Kildenavnene kan avvike fra skjermbildene. Se også [Home-meny og navigasjon](#home-meny-og-navigasjon).

<table>
<tr>
<td><img src="images/native-gasdeck-widget-menu.png" alt="GasDecks widgetmeny"><br><b>Widgetmeny</b></td>
<td><img src="images/native-gasdeck-engine-count.png" alt="GasDeck Appearance"><br><b>Appearance</b></td>
</tr>
</table>

## Advanced settings

**Configure widget** åpner med de vanlige innstillingene. Slå på **Advanced settings** øverst og åpne Configure på nytt for å se finjusteringer som terskler, forsinkelser, skalaer, inngangsenheter og varsellyder. Skjulte felt beholder verdien og virker som før. Bryteren går tilbake til OFF etter omstart. Felt merket **(Advanced settings)** nedenfor vises bare når den er på.

## Sensor setup

Her velger du alle telemetrisensorene, én gang. Søk først etter sensorer i **ETHOS → Telemetry**. Brytere, gass, metoder og grenser blir stående ved funksjonen de hører til.

<table>
<tr><td><img src="images/gasdeck-setup-sensors.png" alt="Spenning, samlet strøm og samlet forbruk for mottakerbatteriene i Sensor setup"><br><b>RX-batterier</b></td><td><img src="images/gasdeck-setup-sensors-engine.png" alt="Drivstoffstrøm og turtall i Sensor setup"><br><b>Drivstoff og motor</b></td></tr>
<tr><td><img src="images/gasdeck-setup-sensors-more.png" alt="To temperaturer og RF-målingene i Sensor setup"><br><b>Temperaturer og RF</b></td></tr>
</table>

Eksemplet har to mottakerbatterier med felles strømmåler, en AES II med ett turtall og to temperaturfølere, og en flowmåler.

| Felt, i menyrekkefølge | Eksempel | Bruk |
| --- | --- | --- |
| RX1 voltage / RX2 voltage | RxBatt1 / RxBatt2 — V | Batteriets egen spenning, for alle batterimetodene. Flyloggen bruker den også for å se når modellen mister strømmen. |
| RX total current | RxCurrent — A | Samlet strøm for begge pakkene. |
| RX total mAh | RxConsumption — mAh | Samlet forbruk. [Opprett den i ETHOS](#hvis-brukt-mah-mangler) hvis den mangler. |
| RX1 / RX2 consumed mAh | Egen teller for hvert batteri — mAh | Til **Consumed mAh** og **Smart Fuel**. |
| RX1 / RX2 current | Egen måler for hvert batteri — A | Til **Smart Fuel**. |
| RX1 / RX2 battery % | Prosentsensor for hvert batteri — % | Til **Percent sensor**. |
| Fuel flow | AES flow — ml/min | Aktuell flow. **AES avg. flow** og **AES max flow** er andre målinger. |
| Fuel used | Samlet teller — ml eller L | Til **Capacity - consumed**. |
| Fuel remaining | Gjenværende volum eller prosent — ml, L eller % | Til **Remaining volume** og **Remaining percent**. |
| RPM 1–4 | AES RPM 1 — r/m (rpm) | Åpent opp til antallet i **RPM displays**. |
| Temperature 1–4 | AES temp. 5 — °C | Åpent opp til antallet i **Temp displays**. |
| RF1–RF3 (RSSI / VFR) | RSSI 2.4G — dB, eller VFR 2.4G — % | Åpent opp til antallet i **RF displays**. |
| Log RF1–Log RF3 (Advanced settings) | VFR 2.4G — % | Valgfri kilde til grafen i flyloggen. Tomt felt bruker RF1–RF3. |
| TX voltage | Senderbatteriet — V | Tomt felt bruker radioens egen batterikilde. |
| Power loss source | En spenning som forsvinner når modellen mister strømmen — V | Tomt felt bruker RX1 og RX2 voltage. |
| All source types (Advanced settings) | | Åpner den vanlige kildelisten for alle feltene, for eksempel for en Lua-kilde eller en analog inngang. Gjelder når Configure åpnes på nytt. |

En sensor du velger selv, lagres med en gang. Velg **---** for å fjerne en kobling. Grå felt hører til en annen metode eller et visningsfelt du ikke har slått på. De beholder sensoren. Ny batterikilde gir ny kontroll. Ny sensor for integrert flow krever ny [Refuel](#refuel-og-datagap).

På ETHOS 1.6.8 har siden vanlige kildefelt. Velg hver sensor selv. **Suggest** og **Remap** krever ETHOS 26.2.

### Kontroller sensorene i bruk

Linjen under **Find sensors** kontrollerer koblingene som er i bruk når skjemaet åpnes. **Check 2 | RX1 voltage - missing** betyr at to felt må sjekkes, og navngir det første. **No missing sensors.** betyr at ingenting ble funnet.

| Melding | Hva du gjør |
| --- | --- |
| missing | Et felt i bruk mangler sensor. Velg en. |
| unavailable | Sensoren står ikke lenger i ETHOS-listen, og feltet viser **---**. Velg på nytt eller bruk **Remap**. |
| offline / stale | Sensoren sender ikke, eller målingen er eldre enn tre sekunder. Slå på modellen og åpne skjemaet på nytt. |
| wrong unit / telemetry required | Kilden passer ikke til feltet eller batterimetoden. Velg en annen sensor. |

### Suggest på en ny modell

**Suggest** fyller tomme felt. En sensor som fortsatt står i ETHOS-listen, blir aldri byttet ut, selv om den er frakoblet. I eksemplet foreslår GasDeck seks sensorer. Flere sensorer passer til **Temperature 1**, **Temperature 2** og **RF1**, så dem velger du selv. Navn og antall treff avhenger av modellen din, og felt du ikke bruker, kan stå tomme.

<table>
<tr><td><img src="images/sensor-setup-menu.png" alt="Sensor setup under Advanced settings"><br><b>1. Åpne Sensor setup</b></td><td><img src="images/sensor-setup-scan.png" alt="Seks sensorer foreslått, to temperaturer og RF1 må velges"><br><b>2. Trykk Suggest og kontroller navnene</b></td></tr>
<tr><td><img src="images/sensor-setup-choices.png" alt="To temperaturinnganger fra AES å velge mellom for Temperature 1"><br><b>3. Velg resten. Hvert valg lagres med en gang</b></td><td><img src="images/sensor-setup-confirm.png" alt="Spørsmål om å lagre seks foreslåtte sensorer"><br><b>4. Apply... → Use suggestions</b></td></tr>
</table>

Forslagene vises i feltene med en gang, men **lagres ikke før du bekrefter**. Er et treff feil, velger du en annen sensor i feltet først. **Clear** fjerner forslagene. Spørsmålet forteller også om GasDeck vil sette **Voltage estimate** for et batteri uten egen mAh-teller, eller **Integrate flow** for en ny flowmåler. Se etter **Suggestions saved.**

### Remap etter nytt sensorsøk

**Remap** ser også på eksisterende koblinger. Slå på modellen først. Sensorer som er borte, blir erstattet, og to sensorer kan bytte plass i samme operasjon.

![Remap med to erstatninger som venter på Apply](images/sensor-remap.png)

Her er to gamle sensorer borte, og **Remap** har funnet erstatningene. Kontroller navnene, velg **Apply...** og se over antallet. **Apply changes** lagrer, og **Cancel** lar de lagrede valgene stå. Se etter **Sensor links updated.** Batteri- og tankmetodene beholdes.

Kontroller brytere og gass for seg etter et nytt sensorsøk. Har batteriene egne målere, kontrollerer du at hver strøm- og mAh-sensor hører til riktig batteri.

### Gjenopprett kildevalg

Med én GasDeck-widget på modellen lagres en egen kopi av kildevalgene. Hvis widgeten åpner med tom kildeliste og finner en passende kopi, bruker du **Source backup → Review... → Restore** før du redigerer. Bare bekreftede treff hentes tilbake. Sjekk alle felt og velg eventuelle manglende kilder manuelt. Dette gjenoppretter bare kildevalg. Bruk **Remap** for å endre eksisterende koblinger.

### Hvis brukt mAh mangler

1. Åpne **Model > Telemetry**, oppdag **RxCurrent** og kontroller at den viser **A**.
2. Velg **Create calculated sensor > Consumption**. Har Telemetry fanen **Sensors**,
   åpner du først **+**-menyen.
3. Sett **Source = RxCurrent**, **Unit = mAh**, passende **Range** og et nyttig navn.
4. Slå på **Persistent** og la automatisk **Reset**-kilde stå tom.
5. Etter fullading av begge pakkene telleren måler, bruker du **Reset** i den
   kalkulerte sensorens redigeringsskjerm.
6. Velg denne sensoren som **RX total mAh** i **Sensor setup**.

Ikke nullstill RX-forbruk ved tenningsendring eller RF-bortfall. Persistent beholder
avlesningen ved radioomstart; den kan ikke gjenskape forbruk mens strømmålingen manglet.
Se [ETHOS' Consumption-sensorer](https://ethos-doc.frsky-rc.com/model-setup/telemetry/#consumption-sensor).

## 1. Appearance

<table>
<tr>
<td><img src="images/native-gasdeck-style-choices.png" alt="Display style: Deck / Digital"><br><b>Display style</b></td>
<td><img src="images/native-gasdeck-image-choices.png" alt="Image source: Selected model / Image file / Hidden"><br><b>Image source</b></td>
</tr>
</table>

**Deck** samler drivstoff, reserve og flow ved siden av egne RX-søyler med motorinstrumentene under. **Digital** plasserer motorinstrumentene over tank og batterier. Begge bruker samme kilder og beregninger. **Image source** har valgene Selected model, Image file og Hidden. Bare Hidden gir bildeflaten til instrumentene. Inaktive felt beholder verdiene.

Oppgi **Engine brand**, **Displacement** og **Engine count**.
Eksemplet har én tosylindret motor på 120 cc. Velg **Displacement = 120 cc** og **Engine count = 1**.
Behold **Image source = Selected model** for å bruke bildet til den aktive ETHOS-modellen.
La **Font file** (Advanced settings) stå tomt for radioens innebygde fonter.

## 2. RX battery 1, deretter RX battery 2

Legg inn **Chemistry**, **Cells** og **Capacity** for hvert tilkoblet batteri. Alle tre står tomme ved nytt oppsett. **SET PACK** betyr at batteridata mangler. Nye oppsett bruker Voltage estimate for begge batterier. Tidligere valg beholdes.

| Felt | RX battery 1 | RX battery 2 |
| --- | --- | --- |
| Remaining from | Voltage estimate | Voltage estimate |
| RX1 / RX2 voltage i [Sensor setup](#sensor-setup) | RxBatt1 — V | RxBatt2 — V |

Bildene viser to 2S LiPo-batterier på 2500 mAh hver. Hvert batteri trenger sin egen spenningssensor. Voltage estimate bruker spenning, kjemi og celletall. Resultatet er omtrentlig, særlig for LiFe. Se etter EST eller VOLT ESTIMATE. En felles RxCurrent hører til i **RX total current**.

![RX battery 1 med Voltage estimate](images/gasdeck-setup-rx1.png)

![RX battery 2 med Voltage estimate](images/gasdeck-setup-rx2.png)

### Smart Fuel

Velg **Remaining from → Smart Fuel** for et LiPo-batteri med direkte måling av pakkespenning, egen strøm (A) og eget forbruk (mAh). Velg spenning, strøm og brukt mAh for dette batteriet i [Sensor setup](#sensor-setup). Feltene for strøm og mAh åpnes når du velger Smart Fuel. En regulert BEC-utgang skjuler batteriets spenning. Felles målinger hører til i RX TOTAL. Har du bare felles strøm og forbruk, beholder du **Voltage estimate** på begge batterier.

1. Legg inn riktige batteridata. Kontroller at **Ignition status** viser OFF. Hold strømforbruket lavt og variasjonen i hele pakkespenningen innenfor 0,2 V i 10 sekunder. **CHECKING PACK** teller ned. For 3300 mAh er hvilestrømgrensen 0,495 A.
2. GasDeck sammenligner anslaget fra hvilespenningen med kapasitet minus målt forbruk og bruker den laveste verdien. Et batteri på 3300 mAh med 60 % anslått lading og 100 mAh på telleren starter på 1980 mAh. Når telleren viser 200 mAh, gjenstår 1880 mAh.
3. Ved målt **0 mAh** ved tilkobling gjelder startvarslene nedenfor uansett avvik. Manglende måling teller aldri som null.

| Hvis telleren allerede viser forbruk | Etter stabil måling |
| --- | --- |
| Avvik opptil 10 prosentpoeng | Automatisk anslag. |
| Over 10 til og med 20 prosentpoeng | **SMART REVIEW**. Sjekk batteriet og telleren. Velg **Accept** for riktig batteri og bekreft anslaget hvis det stemmer. |
| Over 20 prosentpoeng ved ny start | Det laveste anslaget brukes automatisk med samme startvarsler som ved null. Sjekk kildevalgene. En teller som går bakover har egen beskyttelse. |

| Avrundet startnivå | Standardvisning og tiltak |
| --- | --- |
| Minst 70 % | Grønt uten startpip. |
| 50 til 69 % | Gult **ACCEPT PACK**. Ett pip omtrent hvert femte sekund. Med tenningen av og lav strøm velger du **Accept RX1 battery...** eller **Accept RX2 battery...** og deretter **Confirm**. Indikatoren blir grønn og dette batteriets startpip stopper. Kapasitetsanslaget beholdes. |
| Under 50 % | Rødt **LOW START**. Dobbeltpip omtrent hvert femte sekund. Batteriet kan ikke godkjennes for å stoppe pipingen. |

![Smart Fuel med gul start på 60 % for RX1](images/smart-fuel-start.png)

I **Alerts** under Advanced settings gjelder **Smart warning** (70 %) og **Smart critical** (50 %) begge batterier. Godkjenn hvert gule batteri for seg. Rødt har prioritet. Godkjenningen gjelder til ny kontroll og er sperret hvis nivået har falt under kritisk grense. Normalt forbruk ned gjennom varselgrensen starter ingen nye pip. Det vanlige varselet for [RX battery reserve](#6-alerts) er separat.

#### Når målinger forsvinner

- Hvis pakkespenningen er gyldig mens strøm eller mAh mangler, skjules kapasiteten. Når målingene er tilbake og telleren fortsetter fremover, fortsetter anslaget fra opprinnelig måling med registrert forbruk trukket fra. Korte bortfall av alle tre signalene kan også håndteres slik.
- GasDeck kontrollerer batteriet på nytt etter 10 s uten spenning, omstart eller endret batterikilde eller metode. Kontrollen venter til tenningen er av. Etter registrert frakobling godtas én forsinket nullstilling innen tre sekunder fra første komplette måling i ro.
- Går telleren bakover uten registrert frakobling, må du kontrollere **COUNTER RESET**. Over 20 prosentpoeng gir **SMART BLOCKED** og sperrer godkjenning. På bakken kontrollerer du mAh-kilden og batteriet. Koble fra og vent minst 10 s fra **NO VOLTAGE** før du kobler til igjen med tenningen av. Vent på ny kontroll i ro. Et batteribytte uten synlig signalbrudd kan gå ubemerket.

## 3. Ignition

| Felt | Velg |
| --- | --- |
| Ignition status | Tenningsbryteren, kanalen eller en faktisk statuskilde |
| Ignition ON above (Advanced settings) | Vanligvis 0; kontroller at både ON og OFF vises riktig |

**High temp alert**, Smart Fuel-kontrollen og flyloggen bruker alle **Ignition status**.

![Ignition status satt til bryter SF](images/gasdeck-setup-ignition.png)

## 4. RPM / temperature

| Felt | Velg |
| --- | --- |
| RPM displays | 1 |
| Temp displays | 2 |
| RPM style | Numeric eller Retro LCD |
| RPM scale max (Advanced settings) | Toppen av skalaen, for eksempel 10000 rpm |
| RPM red zone (Advanced settings) | Starten på rødsonen i prosent av skalaen |
| Temperature unit | Celsius, eventuelt Fahrenheit |

Velg sensorene som **RPM 1** og **Temperature 1–4** i [Sensor setup](#sensor-setup). Øker du antallet visningsfelt, åpnes flere sensorfelt. **Temperature 1** er det første visningsfeltet. Du velger selv hvilken temperaturinngang som hører til feltet. Kontroller at hver verdi følger riktig måler.

For sylinder og eksosrør setter du **Temp displays** til 2 og velger de to sensorene. Sett egne grenser for hver måler under [Alerts](#6-alerts). Fargene i Deck, Digital og Flight log bruker de samme grensene.

![Ett turtallsfelt og to temperaturfelt](images/gasdeck-setup-engine.png)

## 5. Fuel / flowmeter

Nye oppsett bruker Integrate flow med 500 ml tank, 500 ml påfylt og 20 % reserve. Eksemplet viser en tank på 1000 ml. Oppgi størrelsen på din egen tank og hvor mye drivstoff du faktisk har fylt.

| Felt | Velg eller angi |
| --- | --- |
| Tank value from | Integrate flow |
| Tank capacity | Faktisk tankvolum i ml |
| Refill amount | Drivstoff i tanken etter fylling; ved full tank brukes Tank capacity |
| Fuel flow i [Sensor setup](#sensor-setup) | AES flow — ml/min |
| Flow input units (Advanced settings) | Auto når sensoren viser ml/min (ETHOS kan skrive ml/m) |
| Flow calibration (Advanced settings) | 100 % til å begynne med; juster etter kontroll mot målt forbruk |
| Fuel reserve under [Alerts](#6-alerts) | Ønsket reserve, for eksempel 20 % |

Bruk **AES flow**, som er aktuell flow. **AES avg. flow** og **AES max flow** er
andre målinger og skal ikke brukes til integrasjonen.
**Fuel used**, **Fuel remaining** og **Volume input units** (Advanced settings) er inaktive
med **Integrate flow**.

![Integrate flow med en tank på 1000 ml](images/gasdeck-setup-fuel.png)

### Refuel og datagap

Sett **Refill amount** til samlet mengde i tanken etter fylling. Avslutt Synthetic preview og velg **Refuel... → Confirm** fra Home eller drivstoffinnstillingene. Med avslått modell husker GasDeck bekreftelsen og venter på første gyldige måling. Tidligere forbruk er ukjent. En aktiv, opptalt flyging sperrer Refuel. Bekreftelse under en pause avslutter økten. Sensorens egen teller forblir uendret.

**Flow hold time** under Advanced settings gjelder bare Integrate flow. Velg 0 til 15 sekunder. Standard er **10 sekunder** fra siste ferske måling. Null slår av funksjonen. En gyldig måling på 0 ml/min stopper forbruket.

![Flow hold time satt til standardverdien 10 sekunder](images/gasdeck-config-fuel.png)

| Ved telemetribortfall | Dette skjer |
| --- | --- |
| **FLOW HOLD** | Tallet viser medgåtte sekunder. GasDeck bruker siste kalibrerte gjennomstrømning og beholder et aktivert reservevarsel. Ved 60 ml/min og 100 % kalibrering tilsvarer 3 sekunder 3 ml. Gassendringer kan gjøre anslaget unøyaktig. |
| Ny måling innen grensen | Beregningen fortsetter automatisk. Ny gjennomstrømning gjelder fremover. |
| **FLOW GAP** | Siste anslag fryses i grått. Restmengden er ukjent og reservevarslet stopper. Ny flowmåling kan vises separat. |

![Beregnet drivstoffnivå ved kort bortfall](images/flow-hold.png)

![Siste anslag etter tidsgrensen](images/flow-gap.png)

Etter FLOW GAP, omstart, modellbytte eller endring av kilde for integrert flow kontrollerer du faktisk mengde på bakken med tenningen av. Angi Refill amount og bekreft Refuel på nytt. **Flight log** viser antall korte avbrudd og tidspunktet for det første. Et lengre avbrudd har prioritet.

## 6. Alerts

Alle varsler er på i et nytt oppsett. En oppgradering lar et varsel du har slått av, være av. **Alert on estimate** slås på én gang i eldre oppsett. Slår du av **Low RX battery alert**, **Low fuel alert** eller **High temp alert**, forsvinner bare lyden. Farger og varseltekster vises fortsatt.

<table>
<tr><td><img src="images/gasdeck-setup-alert.png" alt="Varsler for RX-batteri, drivstoff og motortemperatur"><br><b>Alerts</b></td><td><img src="images/gasdeck-setup-alert-more.png" alt="Grenser for Smart Fuel, tid mellom varsler og lydfiler"><br><b>Flere valg under Advanced settings</b></td></tr>
</table>

| Felt | Hva det gjør |
| --- | --- |
| Low RX battery alert | Én tone og **LOW RX BATTERY** ved **RX battery reserve** eller lavere. |
| Alert on estimate | Varsle også når ladenivået kommer fra Smart Fuel eller Voltage estimate. Et spenningsestimat må være lavt i fem sekunder først. Smart Fuel har egne startpip. |
| RX battery reserve | 1–90 %, normalt 30 %. Gjelder begge batteriene. Styrer også [batterifargene](#batterimetoder-og-sensortype). |
| Low fuel alert / Fuel reserve | Én lavere tone og **LOW FUEL** ved reserven eller lavere, normalt 20 %. |
| High temp alert | Lyd etter to sekunder ved en grense eller høyere. Én høy tone og **HIGH ENGINE TEMP** ved varselgrensen. Tre pip og **ENGINE OVERHEAT** ved kritisk grense, gjentatt minst hvert femte sekund. Stille når **Ignition status** viser OFF. |
| Temp 1–4 warning / critical | Nye oppsett starter på **140 °C** og **160 °C**. En oppgradering beholder grensene dine. |
| Smart warning / Smart critical (Advanced settings) | Startgrensene i [Smart Fuel](#smart-fuel), 70 % og 50 %. |
| Repeat interval (Advanced settings) | Tid mellom vanlige varsler, normalt 15 sekunder. |
| Audio folder (Advanced settings) | Mappe for lydvelgerne, normalt `/audio`. Åpne Configure på nytt etter endring. |
| RX battery WAV / Fuel WAV / Temperature WAV (Advanced settings) | Egne lyder. Ingen lyder følger pakken. Manglende eller ugyldig fil gir tone. |

Et konfigurert RX-batteri som viser 1 V eller mindre i fem sekunder, regnes som dødt. Da kommer RX-varselet selv om mAh-telleren eller prosentsensoren fortsatt viser ladning. En mistet sensor viser streker og regnes ikke som et dødt batteri. Er et batteri ikke montert, tømmer du spenningen i **Sensor setup** og setter **Chemistry**, **Cells** og **Capacity** til **--**.

### Velg temperaturgrenser

Angi varselgrense (30–300 °C) og kritisk grense (31–350 °C) i Celsius, også ved Fahrenheit-visning. Bare temperaturer som vises på skjermen, overvåkes. **Temp 1** og **Temp 2** står alltid i listen. Med tre eller fire målere slår du på **Advanced settings**, eller åpner Configure på nytt etter å ha økt **Temp displays**. Et skjult felt beholder grensene. Fellesgrenser fra en tidlig versjon gjelder alle feltene til du endrer dem.

![Egen varselgrense og kritisk grense for hver måler](images/gasdeck-setup-temperature.png)

Standardgrensene er forsiktige utgangspunkt for en føler under tennpluggen. Motorprodusentene måler på ulike steder, og avlesningen kan skille 20 °C eller mer. Følg håndboken for motoren, og noter hva din egen installasjon viser i vanlig flyging før du hever en grense. Et eksosrør er mye varmere enn sylinderen og trenger egne grenser.

<table>
<tr><td><img src="images/gasdeck-high-temperature.png" alt="146 °C med HIGH ENGINE TEMP og varselgrense på 140 °C"><br><b>Ved varselgrensen</b></td><td><img src="images/gasdeck-overheat.png" alt="163 °C med ENGINE OVERHEAT og kritisk grense på 160 °C"><br><b>Ved kritisk grense</b></td></tr>
</table>

## 7. RF limits

| Felt | Eksempel |
| --- | --- |
| RF displays | 2 |
| RSSI scale min / max (Advanced settings) | 0 / 100 dB |
| RF1 profile (Advanced settings) | ACCESS / TD / TW |
| RF2 profile (Advanced settings) | ACCESS / TD / TW |

Velg **RF1** og **RF2** i [Sensor setup](#sensor-setup), for eksempel RSSI 2.4G og RSSI 900M i **dB**. Profilen setter grensene for RSSI og VFR. [Se verdiene](#rf-profiler).

La **Log RF1 / Log RF2** stå tomme for å tegne de samme kildene i flyloggen.
Du kan i stedet velge **VFR 2.4G / VFR 900M** der for å tegne gyldig rammerate i **%**.
RSSI-signalstyrke og VFR-rammelevering er forskjellige målinger.

![To RF-visninger, RSSI-skalaen og den første profilen](images/gasdeck-setup-rf.png)

![Grenser for RSSI og VFR på første RF-kanal](images/gasdeck-config-rf.png)

## 8. Flight log

La **Enable log** stå Off hvis du bare ønsker instrumentvisningen.
For flytelling slår du det på og velger **Throttle source**; tidligere valgt
**Ignition status** er flygingens tenningsvilkår. Kontroller rå gassverdier i
**Flight log > Diagnostics** før du setter **Throttle low/high (raw)** (Advanced settings).

Standardkravene er 60 sekunder og minst 5 sekunder over 50 % normalisert gass.
Velg **Airborne gate** bare hvis du har en egnet kilde.
Tom **Power loss source** i Sensor setup bruker én gyldig positiv RX-spenning.
Gyldig tenning OFF avslutter sesjonen og beholder en kvalifisert logg. Neste ON
starter ny kvalifisering; en ukvalifisert start øker ikke telleren eller erstatter
siste logg. Ukjent tenning pauser samme sesjon til gyldige avlesninger kommer tilbake.

![Innstillinger for flyloggen](images/gasdeck-setup-flight.png)

| Handling, nederst i Flight log | Resultat |
| --- | --- |
| Reset live peaks > Reset... | Tømmer aktuelle RPM- og temperaturmaksimum uten å endre flyteller eller registrert logg. |
| Reset flight count > Reset... | Åpner bekreftelse for modellens flyteller. Krever gyldig tenning OFF og avsluttet sesjon. |

![Kontroller for maksimumsverdier og flyteller](images/gasdeck-setup-flight-end.png)

## 9. Preview og sluttkontroll

Behold **Synthetic preview** Off for reell telemetri.
Med modellen på kontrollerer du begge batterispenningene, samlet RX-strøm/forbruk,
RPM, temperatur, aktuell flow og RF-målinger. Se at varselgrensene passer til motoren
og batteriene. Bekreft Refuel etter fylling og
kontroller at drivstoffmengden tilsvarer **Refill amount** når gyldig flow er tilgjengelig.

## Referanse

### Batterimetoder og sensortype

| Remaining from | Nødvendig måling | Bruk |
| --- | --- | --- |
| [Smart Fuel](#smart-fuel) | LiPo, direkte batterispenning, egen strøm og mAh | Startanslag med videre forbruk trukket fra |
| Voltage estimate | Pakkespenning i V; riktig batteritype/celletall | Omtrentlig kapasitet fra spenning |
| Consumed mAh | Individuelt brukt mAh; riktig Capacity | Gjenværende kapasitet fra pakkens forbruk |
| Percent sensor | Individuell gjenværende kapasitet i % | Bruker oppgitt prosent |

**RX1 / RX2 voltage** viser fortsatt pakkespenning og brukes til strømbortfall i flyloggen.
Navnet på kilden endrer ikke målingstype eller enhet.

Ikke halver samlet **RxConsumption** eller bruk verdien som forbruk for begge batterier.
Individuelt gjenværende fra brukt mAh forblir ukjent uten egen måling.
GasDeck beregner ikke mAh fra strømfeltene eller summerer individuelle tellere.

En kalkulert ETHOS **Percent**-sensor kan gi en normalisert **%**-kilde.
Er den basert på spenning, er den fortsatt et spenningsestimat: kontroller mapping
for tomt/fullt batteri og ikke behandle verdien som målt kapasitet. GasDeck kan ikke
se hvordan en valgt %-sensor er beregnet. Endring av
**Range** på en rå spenningssensor alene gjør ikke avlesningen i V til gyldig prosent.
Se [ETHOS' Percent-sensorer](https://ethos-doc.frsky-rc.com/model-setup/telemetry/#percent-sensor).

For **Consumed mAh** må du sjekke lading og måler hvis telleren nullstilles uventet. Med forhåndsvisning av og bekreftet tenning OFF velger du **Accept RX batteries... → Confirm**. Hvis én pakke bruker Smart Fuel, navngir menyen det andre batteriet separat. Sensorer, drivstoff og flyteller påvirkes ikke.

Med **RX battery reserve** på 30 % er vanlige RX-farger grønt over 40 %, gult ved 36–40 %, oransje ved 31–35 % og rødt ved 30 % eller mindre. En annen reserve flytter alle grensene like mye. Startfargene i Smart Fuel kan overstyre disse over reserven. Manglende målinger vises med streker.

### Andre drivstoffmetoder og enheter

| Tank value from | Felt i Sensor setup | Innstillinger som brukes |
| --- | --- | --- |
| Capacity - consumed | Fuel used — samlet brukt ml eller L | Tank capacity, Refill amount, Volume input units; bekreftet startverdi |
| Integrate flow | Fuel flow — ml/min, L/min eller ml/s | Tank capacity, Refill amount, Flow input units, Flow calibration |
| Remaining volume | Fuel remaining — sensorens gjenværende ml eller L | Tank capacity og Volume input units |
| Remaining percent | Fuel remaining — sensorens gjenværende % | Tank capacity gjør prosent om til vist ml |

**Fuel flow / Flow input units** brukes også til FLOW-visningen i de andre metodene.
Flow, samlet forbruk og gjenværende volum er ulike sensortyper.
Auto følger oppgitt enhet; velg riktig overstyring hvis kilden er feilmerket.
**Flow calibration** påvirker bare integrert flow.

Med **Capacity - consumed** registreres Refuel uten telemetri og venter på den
første gyldige tellerverdien som nytt utgangspunkt. Tidligere forbruk kan ikke
gjenskapes. Uventet nedgang i telleren gjør estimatet ukjent.

**AES res. vol.** (ml) og **AES res. pect.** (%) kan velges for tilhørende metode
først når tankkapasitet og fyllings-/nullstillingsfunksjon er konfigurert på
AES-/ETHOS-siden. Kontroller avlesningene mot faktisk full tank før bruk.
Refuel i GasDeck endrer ikke dette eksterne tankoppsettet eller nullstiller målingene.
Bruk nullstillingsprosedyren som AES-fastvaren støtter.
Se [FrSkys AES II-manual](https://www.flyingtech.co.uk/wp-content/uploads/2024/05/Advanced-Engine-Suite-II-Manual.pdf).

Kontroller flowmeterets kalibrering, drivstofftype, montering, luftbobler og måleområde.
Tankens reservesegmenter og gjenværende mengde ved/under reserve er røde;
normalt brukes aksentfargen.

### Visning, bilder og lydvalg

RPM- og temperaturantall velges uavhengig, fra 0 til 4 hver. Flere visningsfelt
oppretter ikke sensorer. RPM-kalibrering gjøres i sensoren/AES/ETHOS.
MAX viser høyeste observerte verdi. Temperaturgrensene legges inn i °C,
også når temperaturen vises i Fahrenheit.

Bakgrunn kan være **Radio theme**, **Black** eller **Custom**.

Velg **Background → Custom** og sett **Background color**. Bruk en farge som gjør det lett å skille grønne, gule og røde verdier fra bakgrunnen. I Deck skifter grensestrekene mellom lyst og mørkt. RX-batteriene har hver sin liggende måler.

![Tank på 76 % med reservestrek ved 20 % og egne streker for turtall og sylindertemperatur](images/gasdeck-custom-markers.png)

Den svarte streken på tankmåleren viser reserven på 20 %. De tre strekene nederst viser hvor rødsonen for turtall begynner og når hver sylinder får temperaturvarsel. Begge varselgrensene er satt til 140 °C i eksempelet.

Gyllen aksent er normalfargen. Modellbildet kan være en BMP-fil fra Image manager
i FrSky Suite eller en RGB/RGBA 8-bit PNG, med høyst 160 000 piksler.
Velg **480 × 320** eller **480 × 272** under **Output size** i Image manager;
800 × 480, som kan være merket Recommended, er for stort. Se [bilde- og fontoppsett](GasDeck.md#model-image-and-fonts).

WAV-filer bør være PCM, 32 kHz, mono, 16-bit. Repeat interval er 1–600 sekunder;
**ENGINE OVERHEAT** gjentas minst hvert femte sekund. Varsler venter til aktuell lyd er ferdig. Preview spiller ingen varsler.

### RF-profiler

| Profil | RSSI varsel / kritisk | VFR tidlig / lav |
| --- | --- | --- |
| ACCESS / TD / TW | 35 / 32 dB | 95 / 50 % |
| ACCST | 45 / 42 dB | 95 / 50 % |
| Custom | Egne dB-grenser | Egne %-grenser |

RSSI-skalaen er normalt 0–100 dB og styrer visningsområdet, ikke radioalarmen.
Ukjente RF-verdier er nøytrale. Velg bare kilder mottakeren faktisk rapporterer;
antenneantall bestemmer ikke antall målinger. Behold radioens egne varsler.

### Sesjonsslutt, diagnose og lagring

Gyldig tenning OFF avslutter sesjonen selv om mottakerbatteriene er tilkoblet.
En kvalifisert logg beholdes én gang; neste ON starter ny kvalifisering.
Ukjent tenning pauser i stedet for å avslutte. Bruk Refuel etter faktisk tankfylling.

Power loss delay er normalt 10 sekunder (3–120). Ett manglende RX-batteri avslutter
ikke sesjonen mens den andre spenningskilden er gyldig. Langt RF-bortfall kan ligne
strømbortfall. Valgfri **Auto-open log** åpner kvalifisert logg etter **Extra log delay**
(normalt 5 sekunder) fra tenning OFF. Ved strømbortfall venter den **Power loss delay**
pluss denne ekstratiden. Tenning ON, ny spenning etter strømbortfall eller manuelt
visnings-/innstillingsbytte avbryter. Refuel åpner ikke loggen automatisk.

Bare en kvalifisert flyging erstatter siste logg. Flytid teller kvalifiserende
intervaller; RF-grafer inkluderer pauser. **Flight time from** kan bruke en ETHOS-timer.
Benkkjøring kan kvalifisere; slå av logging under benkarbeid ved behov.

**Flight log > Diagnostics** viser gass, tenning, airborne-/strømvilkår og sperreårsak.
**Configure widget > Flight log > Reset live peaks** tømmer maksimumsverdier
uten å endre telleren eller registrert logg.
**Reset flight count** gjelder modellen; avslutt sesjonen med gyldig OFF først.
Widgeten viser tenningsstatus og styrer aldri tenning eller gass.

Innstillinger og flyteller lagres per modell; detaljerte logger og grafer tømmes
ved radioomstart eller modellbytte. Ta sikkerhetskopi av SD-kort og modell sammen, og kontroller
kildene hvis du kopierer en modell.

### Home-meny og navigasjon

Åpne **Home** med et kort trykk. Batterivalgene tilpasses metodene du bruker.

| Menyvalg | Resultat |
| --- | --- |
| Flight log / Dashboard | Bytter mellom hovedvisning og flylogg. |
| Refuel... | Bekrefter fylt drivstoffmengde for et estimat som widgeten beregner. |
| Accept RX batteries... eller Accept RX1 / RX2 battery... | Sjekk teller eller godkjenn gul Smart Fuel-start for angitt batteri. |
| Configure widget | Åpner gruppene ovenfor, inkludert Reset live peaks i Flight log. |
| Configure screens | Åpner ETHOS' skjermkonfigurasjon. |

Velg **Flight log**, og bruk **Diagnostics** nederst til høyre. Knappen er tilgjengelig
også uten registrert flyging. Rull hjulet til høyre for å velge knappen og korttrykk
for å åpne; rull til venstre for å fjerne markeringen. Berøring åpner den direkte.

![Flylogg med turtall, temperaturer og to VFR-kurver](images/gasdeck-flight-log.png)

I dette eksemplet brukte motoren 240 ml på 7 minutter og 17 sekunder. **FLOW HOLD x1 @05:38** viser ett kort avbrudd etter 5 minutter og 38 sekunder.

![Diagnostics-knapp i en tom flylogg](images/gasdeck-flight-log-empty.png)

![Flydiagnostikk og kvalifiseringsstatus](images/gasdeck-diagnostics.png)

Når Flight log eller Diagnostics er valgt, går **RTN** til Dashboard. Er en meny eller
dialog åpen, lukker første RTN den. Et ekstra RTN på Dashboard følger ETHOS' vanlige
navigasjon og kan fjerne widgetens fokus. Langt trykk åpner fortsatt ETHOS-menyen
Reset flight / Reset telemetry / Reset timers.

Når en av Home-menyene er åpen, står bakgrunnen stille i opptil **30 sekunder**.
Den oppdateres når menyen lukkes eller tiden er ute. Telemetri, varsler og flylogging
fortsetter hele tiden.

### Feilsøking

| Symptom | Kontroller |
| --- | --- |
| Widget mangler | scripts/GasDeck/main.lua, omstart og Lua-feil under Info |
| Tom RX-måler | Valgt metode/kilde, batteritype/celletall eller Capacity, preview Off |
| Ukjent fuel etter Refuel uten telemetri | Bekreftelsen er registrert; slå på modellen og vent på gyldig valgt drivstoffmåling |
| FLOW GAP | Kontroller mengden på bakken og bekreft Refuel. Se [datagap](#refuel-og-datagap). |
| Ingen flytelling | Enable log, tenning, gassverdier og kvalifiseringskrav; diagnose |
| Tenning OFF avslutter ikke flygingen | Kontroller at valgt tenningskilde gir gyldig OFF; ukjent status pauser bare |
| Bilde mangler | Modellsti; BMP fra Suite Image manager eller RGB/RGBA 8-bit PNG |
| «Max 160k pixels; try 290x191» | Bildet er for stort. Velg 480 × 320 eller 480 × 272 under Output size i Suite Image manager, ikke 800 × 480 |

[Installasjon](GasDeck.md) | [Startside](../README.md)
