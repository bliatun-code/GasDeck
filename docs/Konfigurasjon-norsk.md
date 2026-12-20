# GasDeck: illustrert konfigurasjonsguide

[Visningsgalleri: Deck og Digital med/uten bilde, valg og telemetrikilder](Visningsgalleri-norsk.md)

[Startside](../README.md) | [English](Configuration.md) | [Installasjon](GasDeck.md)

## Installasjon og oppgradering

**Ta først kopi av SD-kortet og modellene i ETHOS.** Ta med hele `/scripts/`, også løse `.cfg`- og `.dat`-filer med innstillinger, kildevalg og flytellere. Behold widgeten på modellen. Tidligere metodevalg og kilder beholdes. Eldre utgaver kan avvise nye innstillinger. Ved tilbakeføring gjenoppretter du modeller og skript fra samme kopi.

1. Last ned [GasDeck-2026.12-v2.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v2/GasDeck-2026.12-v2.zip). Åpne **FrSky Suite → Lua library → Install Lua Scripts**, velg ZIP-filen og trykk **Install scripts**. Ved manuell installasjon kopierer du alle seks utpakkede filer til `/scripts/GasDeck/`.
2. Start ETHOS på nytt og velg GasDeck i et felt som dekker hele skjermen. Åpne **Configure widget** og kontroller **2026.12-v2** øverst. Suite viser **26.12.2**. Hvis widgeten fortsatt viser feil versjon, fjern bare `/scripts/GasDeck/main.luac` og start på nytt.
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

Søk opp modellens sensorer i **ETHOS → Telemetry**. Åpne **Configure widget → Sensor setup**. Oppsummeringen viser manglende, frakoblede, utdaterte eller uforenlige målinger for aktive felt. På ETHOS 1.6.8 bruker du de vanlige kildefeltene manuelt.

- **Suggest sensors** hjelper deg å fylle tomme felt. Kontroller navn og enhet for hvert treff. Eksisterende kilder som finnes i listen beholdes selv om de er midlertidig frakoblet. Du velger selv erstatning for en kilde som er borte. **Apply... → Use suggestions** kan også foreslå Voltage estimate for batterier uten egen forbruksmåling eller Integrate flow ved nytt valg av flowmåler.
- **Remap sensors** lar deg endre eksisterende koblinger, også etter nytt sensorsøk i ETHOS. Batteri- og tankmetodene beholdes. Sjekk hver rad selv om det står **0 suggested**. Velg en sensor, behold valget med **Keep** eller fjern koblingen med **Remove link**. Du kan bytte om to sensorer i samme operasjon. Trykk **Apply...**, kontroller antall endringer og bekreft med **Apply changes**.
- **Cancel** avbryter uten å lagre. **Clear** forkaster forslaget. Kontroller målingene etter lagring. Sjekk brytere, gass og individuelle RX-kilder for strøm og mAh manuelt. Ny batterikilde gir ny kontroll. Bytte av kilde for integrert flow krever ny bekreftelse av tankmengden.

![Gjennomgang av koblinger med Remap sensors](images/sensor-remap.png)

**Gjenoppretting av kilder.** Med én GasDeck-widget på modellen lagres en egen kopi av kildevalgene. Hvis widgeten åpner med tom kildeliste og finner en passende kopi, bruker du **Source backup → Review... → Restore** før du redigerer. Bare bekreftede treff hentes tilbake. Sjekk alle felt og velg eventuelle manglende kilder manuelt. Dette gjenoppretter bare kildevalg. Bruk Remap sensors for å endre eksisterende koblinger.

<table>
<tr><td><img src="images/sensor-setup-menu.png" alt="GasDeck konfigurasjon og versjon"><br><b>Åpne Sensor setup</b></td><td><img src="images/sensor-setup-scan.png" alt="Seks foreslåtte koblinger og fire felt som krever valg"><br><b>Finn passende sensorer</b></td></tr>
<tr><td><img src="images/sensor-setup-choices.png" alt="Valg av RSSI eller VFR på 2,4 GHz eller 900 MHz for RF 1"><br><b>Velg mellom flere treff</b></td><td><img src="images/sensor-setup-confirm.png" alt="Bekreftelse av åtte sensorkoblinger"><br><b>Bekreft før lagring</b></td></tr>
</table>

I dette eksemplet foreslår **Suggest sensors** seks koblinger. Fire andre felt krever at du velger kilde selv. I listen for RF kan du velge mellom RSSI og VFR. Når du velger to kilder til, viser bekreftelsen åtte koblinger. Kontroller de resterende feltene manuelt. Antall treff avhenger av sensorene ETHOS har funnet.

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
| Voltage source | RxBatt1 — V | RxBatt2 — V |

Bildene viser to 2S LiPo-batterier på 2500 mAh hver. Velg en egen **Voltage source** for hvert batteri. Voltage estimate bruker spenning, kjemi og celletall. Resultatet er omtrentlig, særlig for LiFe. Se etter EST eller VOLT ESTIMATE. Legg felles RxCurrent i RX / ignition.

![RX battery 1 med Voltage estimate](images/gasdeck-setup-rx1.png)

![RX battery 2 med Voltage estimate](images/gasdeck-setup-rx2.png)

### Smart Fuel

Velg **Remaining from → Smart Fuel** for et LiPo-batteri med direkte måling av pakkespenning, egen strøm (A) og eget forbruk (mAh). Velg alle tre telemetrikildene i **RX battery 1** eller **RX battery 2**. En regulert BEC-utgang skjuler batteriets spenning. Felles målinger hører til i RX TOTAL. Har du bare felles strøm og forbruk, beholder du **Voltage estimate** på begge batterier.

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

I **Alerts** under Advanced settings gjelder **Smart warning** (70 %) og **Smart critical** (50 %) begge batterier. Godkjenn hvert gule batteri for seg. Rødt har prioritet. Godkjenningen gjelder til ny kontroll og er sperret hvis nivået har falt under kritisk grense. Normalt forbruk ned gjennom varselgrensen starter ingen nye pip. Vanlig reservevarsel for RX er separat.

#### Når målinger forsvinner

- Hvis pakkespenningen er gyldig mens strøm eller mAh mangler, skjules kapasiteten. Når målingene er tilbake og telleren fortsetter fremover, fortsetter anslaget fra opprinnelig måling med registrert forbruk trukket fra. Korte bortfall av alle tre signalene kan også håndteres slik.
- GasDeck kontrollerer batteriet på nytt etter 10 s uten spenning, omstart eller endret batterikilde eller metode. Kontrollen venter til tenningen er av. Etter registrert frakobling godtas én forsinket nullstilling innen tre sekunder fra første komplette måling i ro.
- Går telleren bakover uten registrert frakobling, må du kontrollere **COUNTER RESET**. Over 20 prosentpoeng gir **SMART BLOCKED** og sperrer godkjenning. På bakken kontrollerer du mAh-kilden og batteriet. Koble fra og vent minst 10 s fra **NO VOLTAGE** før du kobler til igjen med tenningen av. Vent på ny kontroll i ro. Et batteribytte uten synlig signalbrudd kan gå ubemerket.

## 3. RX / ignition

| Felt | Velg |
| --- | --- |
| RX total current | RxCurrent — A |
| RX total consumed | Egen kalkulert Consumption-sensor, for eksempel RxConsumption — mAh |
| Ignition status | Tenningsbryteren, kanalen eller en faktisk statuskilde |
| Ignition ON above (Advanced settings) | Vanligvis 0; kontroller at både ON og OFF vises riktig |
| TX voltage | Radioens batterikilde, eller tomt felt for innebygd kilde |

**RxConsumption** er et eksempel på et navn du kan gi en beregnet sensor. Den viser samlet RX-forbruk. Hvert batteri trenger sin egen teller for å vise individuelt forbruk i mAh.

### Hvis brukt mAh mangler

1. Åpne **Model > Telemetry**, oppdag **RxCurrent** og kontroller at den viser **A**.
2. Velg **Create calculated sensor > Consumption**. Har Telemetry fanen **Sensors**,
   åpner du først **+**-menyen.
3. Sett **Source = RxCurrent**, **Unit = mAh**, passende **Range** og et nyttig navn.
4. Slå på **Persistent** og la automatisk **Reset**-kilde stå tom.
5. Etter fullading av begge pakkene telleren måler, bruker du **Reset** i den
   kalkulerte sensorens redigeringsskjerm.
6. Velg denne sensoren under **RX total consumed** i GasDeck.

Ikke nullstill RX-forbruk ved tenningsendring eller RF-bortfall. Persistent beholder
avlesningen ved radioomstart; den kan ikke gjenskape forbruk mens strømmålingen manglet.
Se [ETHOS' Consumption-sensorer](https://ethos-doc.frsky-rc.com/model-setup/telemetry/#consumption-sensor).

![Kildefelter under RX / ignition](images/gasdeck-setup-rx-total.png)

## 4. AES engine sensors

| Felt | Velg |
| --- | --- |
| RPM displays | 1 |
| Temp displays | 2 |
| RPM 1 source | AES RPM 1 — r/m (rpm), noen ganger kalt AESRPM1 |
| Temp 1 source | Første måler, for eksempel AES temp. 5 — °C |
| Temp 2 source | Andre måler på en egen temperaturinngang — °C |
| Temperature unit | Celsius, eventuelt Fahrenheit |

**Temp 1** er det første visningsfeltet. Du velger selv hvilken temperaturinngang som hører til feltet. Kontroller at hver verdi følger riktig måler.
Slå på **Advanced settings** og åpne Configure på nytt. Velg **RPM scale max** og **RPM red zone**. For sylinder og eksosrør setter du **Temp displays** til 2 og velger de to kildene. Angi **Temp 1 warning** og **Temp 1 critical** for sylinderen og egne grenser for Temp 2 på eksosrøret. Hvert av de fire feltene beholder grensene når det skjules. Eldre fellesgrenser brukes på alle feltene til du endrer dem.

Angi varselgrense (30–300 °C) og kritisk grense (31–350 °C) i Celsius, også ved Fahrenheit-visning. Fargene i Deck, Digital og Flight log følger grensene til riktig måler. Innstillingene gir ingen ny lydalarm.

![Ett turtallsfelt og to temperaturfelt](images/gasdeck-setup-engine.png)

![Temperaturkilder og egne grenser for hver måler](images/gasdeck-setup-temperature.png)

## 5. Fuel / flowmeter

Nye oppsett bruker Integrate flow med 500 ml tank, 500 ml påfylt og 20 % reserve. Eksemplet viser en tank på 1000 ml. Oppgi størrelsen på din egen tank og hvor mye drivstoff du faktisk har fylt.

| Felt | Velg eller angi |
| --- | --- |
| Tank value from | Integrate flow |
| Tank capacity | Faktisk tankvolum i ml |
| Refill amount | Drivstoff i tanken etter fylling; ved full tank brukes Tank capacity |
| Flow source | AES flow — ml/min |
| Flow input units (Advanced settings) | Auto når sensoren viser ml/min (ETHOS kan skrive ml/m) |
| Flow calibration (Advanced settings) | 100 % til å begynne med; juster etter kontroll mot målt forbruk |
| Reserve / warning | Ønsket reserve, for eksempel 20 % |

Bruk **AES flow**, som er aktuell flow. **AES avg. flow** og **AES max flow** er
andre målinger og skal ikke brukes til integrasjonen.
**Fuel used source**, **Remaining source** og **Volume input units** er inaktive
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

**Low fuel alert** følger **Reserve / warning**. **Low RX alert** gjelder ved 30 % eller mindre. For Voltage estimate og Smart Fuel må du også aktivere **Alert RX estimate** i Advanced settings. Dette valget er normalt av. Startpipene for Smart Fuel har egen rytme. **Repeat interval** gjelder vanlige reservevarsler.

For talevarsler velger du **Audio folder**, **Fuel WAV** og **RX battery WAV** under **Advanced settings**.
Ingen lyder følger pakken. Manglende eller ugyldig fil gir tone.

## 7. RF sources / limits

| Felt | Eksempel |
| --- | --- |
| RF displays | 2 |
| RF 1 source | RSSI 2.4G — dB |
| RF 1 profile (Advanced settings) | ACCESS / TD / TW |
| RF 2 source | RSSI 900M — dB |
| RF 2 profile (Advanced settings) | ACCESS / TD / TW |

**RF n profile**, **Log RF n source**, RSSI-skalaen og RF-grensene ligger under **Advanced settings**.
La **Log RF 1 source / Log RF 2 source** stå tomme for å tegne de valgte RSSI-kildene.
Du kan i stedet velge **VFR 2.4G / VFR 900M** for å tegne gyldig rammerate i **%**.
RSSI-signalstyrke og VFR-rammelevering er forskjellige målinger.

![To RF-visninger med kildefelter](images/gasdeck-setup-rf.png)

![Grenser for RSSI og VFR på første RF-kanal](images/gasdeck-config-rf.png)

## 8. Flight session

La **Enable log** stå Off hvis du bare ønsker instrumentvisningen.
For flytelling slår du det på og velger **Throttle source**; tidligere valgt
**Ignition status** er flygingens tenningsvilkår. Kontroller rå gassverdier i
**Flight log > Diagnostics** før du setter **Throttle low/high (raw)** (Advanced settings).

Standardkravene er 60 sekunder og minst 5 sekunder over 50 % normalisert gass.
Velg **Airborne gate** bare hvis du har en egnet kilde.
Tom **Power loss source** bruker én gyldig positiv RX-spenning.
Gyldig tenning OFF avslutter sesjonen og beholder en kvalifisert logg. Neste ON
starter ny kvalifisering; en ukvalifisert start øker ikke telleren eller erstatter
siste logg. Ukjent tenning pauser samme sesjon til gyldige avlesninger kommer tilbake.

![Flysesjonsinnstillinger](images/gasdeck-setup-flight.png)

| Handling, nederst i Flight session | Resultat |
| --- | --- |
| Reset live peaks > Reset... | Tømmer aktuelle RPM- og temperaturmaksimum uten å endre flyteller eller registrert logg. |
| Reset flight count > Reset... | Åpner bekreftelse for modellens flyteller. Krever gyldig tenning OFF og avsluttet sesjon. |

![Kontroller for maksimumsverdier og flyteller](images/gasdeck-setup-flight-end.png)

## 9. Preview og sluttkontroll

Behold **Synthetic preview** Off for reell telemetri.
Med modellen på kontrollerer du begge batterispenningene, samlet RX-strøm/forbruk,
RPM, temperatur, aktuell flow og RF-målinger. Bekreft Refuel etter fylling og
kontroller at drivstoffmengden tilsvarer **Refill amount** når gyldig flow er tilgjengelig.

## Referanse

### Batterimetoder og sensortype

| Remaining from | Nødvendig måling | Bruk |
| --- | --- | --- |
| [Smart Fuel](#smart-fuel) | LiPo, direkte batterispenning, egen strøm og mAh | Startanslag med videre forbruk trukket fra |
| Voltage estimate | Pakkespenning i V; riktig batteritype/celletall | Omtrentlig kapasitet fra spenning |
| Consumed mAh | Individuelt brukt mAh; riktig Capacity | Gjenværende kapasitet fra pakkens forbruk |
| Percent sensor | Individuell gjenværende kapasitet i % | Bruker oppgitt prosent |

**Voltage source** viser fortsatt pakkespenning og brukes til strømbortfall i flyloggen.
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

Vanlige RX-farger er grønt over 40 %, gult ved 36–40 %, oransje ved 31–35 % og rødt ved 30 % eller mindre. Startfargene i Smart Fuel kan overstyre disse over 30 %. Manglende målinger vises med streker.

### Andre drivstoffmetoder og enheter

| Tank value from | Kilde/type | Innstillinger som brukes |
| --- | --- | --- |
| Capacity - consumed | Fuel used source — samlet brukt ml eller L | Tank capacity, Refill amount, Volume input units; bekreftet startverdi |
| Integrate flow | Flow source — ml/min, L/min eller ml/s | Tank capacity, Refill amount, Flow input units, Flow calibration |
| Remaining volume | Remaining source — sensorens gjenværende ml eller L | Tank capacity og Volume input units |
| Remaining percent | Remaining source — sensorens gjenværende % | Tank capacity gjør prosent om til vist ml |

**Flow source / Flow input units** brukes også til FLOW-visningen i de andre metodene.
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

Den svarte streken på tankmåleren viser reserven på 20 %. De tre strekene nederst viser hvor rødsonen for turtall begynner og når hver sylinder får temperaturvarsel. Begge varselgrensene er satt til 150 °C i eksempelet.

Gyllen aksent er normalfargen. Modellbildet kan være en BMP-fil fra Image manager
i FrSky Suite eller en RGB/RGBA 8-bit PNG, med høyst 160 000 piksler.
Velg **480 × 320** eller **480 × 272** under **Output size** i Image manager;
800 × 480, som kan være merket Recommended, er for stort. Se [bilde- og fontoppsett](GasDeck.md#model-image-and-fonts).

WAV-filer bør være PCM, 32 kHz, mono, 16-bit. Repeat interval er 1–600 sekunder;
varsler venter til aktuell lyd er ferdig. Preview spiller ingen varsler.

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
**Configure widget > Flight session > Reset live peaks** tømmer maksimumsverdier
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
| Configure widget | Åpner gruppene ovenfor, inkludert Reset live peaks i Flight session. |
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
