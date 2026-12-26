# GasDeck — visninger og sensoroppsett

[Home](../README.md) | [English](Display-gallery.md) | [Oppsett](Konfigurasjon-norsk.md)

[Skjermbildene](images/README.md) er fra X20RS-EU-simulatoren med ETHOS 26.2.1. Målingene er eksempler. Sammenlign Deck og Digital, og velg antall turtalls- og temperaturfelt som passer modellen din. Se [Sensor setup](Konfigurasjon-norsk.md#sensor-setup) for hjelp med kildevalgene.

## Deck og Digital, med og uten bilde

<table>
<tr>
<td><a href="images/native-gasdeck-deck-photo.png"><img src="images/native-gasdeck-deck-photo.png" alt="Deck / modellbilde" width="400"></a><br><b>Deck / modellbilde</b></td>
<td><a href="images/native-gasdeck-deck-hidden.png"><img src="images/native-gasdeck-deck-hidden.png" alt="Deck / Hidden" width="400"></a><br><b>Deck / Hidden</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-digital-photo.png"><img src="images/native-gasdeck-digital-photo.png" alt="Digital / modellbilde" width="400"></a><br><b>Digital / modellbilde</b></td>
<td><a href="images/native-gasdeck-digital-hidden.png"><img src="images/native-gasdeck-digital-hidden.png" alt="Digital / Hidden" width="400"></a><br><b>Digital / Hidden</b></td>
</tr>
</table>

Velg Deck eller Digital under **Appearance → Display style**. Bildene til venstre bruker **Image source → Image file**. Velg **Selected model** for å bruke modellbildet fra ETHOS. Visningene til høyre bruker **Hidden**, som gir bildeflaten til instrumentene. Deck er standard. Valg av visning bevarer kilder og beregningsmetoder.

## Valgene i programmet

Åpne **Configure widget → Appearance**. Du kan velge visningsstil og bildekilde uavhengig av hverandre.

<table>
<tr>
<td><img src="images/native-gasdeck-style-choices.png" alt="Display style: Deck / Digital"><br><b>Display style</b></td>
<td><img src="images/native-gasdeck-image-choices.png" alt="Image source: Selected model / Image file / Hidden"><br><b>Image source</b></td>
</tr>
</table>

De fire visningene over bruker **Retro LCD** for turtall og **Celsius** for temperatur. Tanken på **1000 ml** bruker **Integrate flow** med **20 %** reserve. Under **Advanced settings** er enheten for flow satt til **Auto** (ml/min) og kalibreringen til **100 %**. To RF-felt viser VFR i prosent.

Begge RX-batteriene er 2S LiPo på 2500 mAh hver. Disse instrumentbildene bruker **Consumed mAh** med egen teller for hvert batteri. [Oppsettsguiden](Konfigurasjon-norsk.md) viser **Voltage estimate** for modeller som bare har en felles forbruksteller.

## Modell, verdier og telemetri

Akroflyet illustrerer en tosylindret motor på 120 cc. Velg **Engine count = 1**, **RPM displays = 1** og **Temp displays = 2** for å se turtallet og temperaturen på hvert av de to sylinderhodene.

**B-24-modellen** har fire motorer på 20 cc hver i dette eksemplet. Sett **Engine count**, **RPM displays** og **Temp displays** til **4** for å vise turtall og temperatur for hver motor. Tankvisningen krever en samlet drivstoffmåling for alle fire motorene.

| Rolle i programmet | Telemetri i eksemplene | Aktuelt oppsett |
| --- | --- | --- |
| RX1 / RX2 voltage | Separat batterispenning — V | Mottaker/strømfordeler med måling av begge batteritilførslene |
| RX1 / RX2 consumed mAh | Separate forbrukstellere — mAh | Uavhengig strøm-/forbruksmåling for hvert batteri |
| RX total current / mAh | Samlet strøm — A; samlet forbruk — mAh | Målt totalstrøm og teller / ETHOS Consumption |
| RPM 1–4 | Uavhengig mekanisk turtall — rpm | AES II RPM-innganger eller kompatibel tredjeparts motortelemetri |
| Temperature 1–4 | Uavhengige CHT-prober — °C | AES II med prober som passer de valgte inngangene, eller kompatibel temperaturtelemetri |
| Fuel flow | Øyeblikkelig drivstoffstrøm — ml/min | AES II med kompatibel flowmeter; velg aktuell flow, ikke gjennomsnitt/maksimum |
| Fuel used / Fuel remaining | Volum eller gjenværende prosent | Velg feltet som Tank value from faktisk trenger |
| Ignition | Faktisk status eller bryter-/kanalkommando | En kommando beviser ikke at tenningen har strøm |
| RF / TX / timer | VFR %, senderspenning V, modelltimer s | Oppdagede mottaker-, radio- og modellkilder |

Verdiene varierer med modellen. Ett eksempel bruker RX1 7,80 V / 87 % / 325 mAh, RX2 7,60 V / 85 % / 375 mAh, 2500 mAh per batteri. Samlet forbruk er 700 mAh og strømmen 1,80 A. Tank 1000 ml, gjenværende 760 ml / 76 %, flow 18,0 ml/min. Ikke del en samlet forbrukskilde i to oppdiktede tellere for hvert batteri.

**Engine count**, **RPM displays** og **Temp displays** er uavhengige. Én motor kan ha fire prober; flere motorer kan ha færre sensorer. Null skjuler instrumentfamilien uten å fremstille en manglende måling som null.

Se [FrSkys AES II-beskrivelse](https://www.frsky-rc.biz/ws/frsky-advanced-engine-suite-ii-aes-ii.html) og [FrSkys AES II-manual](https://www.flyingtech.co.uk/wp-content/uploads/2024/05/Advanced-Engine-Suite-II-Manual.pdf) for RPM-, temperatur- og flowinnganger og krav til elektrisk tilkobling/prober. AES II har flere temperaturinnganger enn GasDecks fire visningsfelt; velg probene du trenger. Tredjepartstelemetri kan brukes når ETHOS tilbyr riktig numerisk måling og enhet. Kontroller protokoll og inngangskompatibilitet uavhengig av antallet visningsfelt.

## Antall RPM- og temperaturfelt

Disse 25 Deck-visningene bruker **Hidden** med null til fire turtallsfelt og null til fire temperaturfelt. Velg et bilde for å se det i full oppløsning. Eksemplene har én motor per turtallsfelt og alltid minst én motor. Du kan bruke flere temperaturmålere på samme motor.

<table>
<tr>
<td><a href="images/native-gasdeck-deck-rpm0-temp0.png"><img src="images/native-gasdeck-deck-rpm0-temp0.png" alt="0 RPM / 0 temperaturfelt" width="150"></a><br><b>0 RPM / 0 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp1.png"><img src="images/native-gasdeck-deck-rpm0-temp1.png" alt="0 RPM / 1 temperaturfelt" width="150"></a><br><b>0 RPM / 1 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp2.png"><img src="images/native-gasdeck-deck-rpm0-temp2.png" alt="0 RPM / 2 temperaturfelt" width="150"></a><br><b>0 RPM / 2 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp3.png"><img src="images/native-gasdeck-deck-rpm0-temp3.png" alt="0 RPM / 3 temperaturfelt" width="150"></a><br><b>0 RPM / 3 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp4.png"><img src="images/native-gasdeck-deck-rpm0-temp4.png" alt="0 RPM / 4 temperaturfelt" width="150"></a><br><b>0 RPM / 4 temperaturfelt</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm1-temp0.png"><img src="images/native-gasdeck-deck-rpm1-temp0.png" alt="1 RPM / 0 temperaturfelt" width="150"></a><br><b>1 RPM / 0 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp1.png"><img src="images/native-gasdeck-deck-rpm1-temp1.png" alt="1 RPM / 1 temperaturfelt" width="150"></a><br><b>1 RPM / 1 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp2.png"><img src="images/native-gasdeck-deck-rpm1-temp2.png" alt="1 RPM / 2 temperaturfelt" width="150"></a><br><b>1 RPM / 2 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp3.png"><img src="images/native-gasdeck-deck-rpm1-temp3.png" alt="1 RPM / 3 temperaturfelt" width="150"></a><br><b>1 RPM / 3 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp4.png"><img src="images/native-gasdeck-deck-rpm1-temp4.png" alt="1 RPM / 4 temperaturfelt" width="150"></a><br><b>1 RPM / 4 temperaturfelt</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm2-temp0.png"><img src="images/native-gasdeck-deck-rpm2-temp0.png" alt="2 RPM / 0 temperaturfelt" width="150"></a><br><b>2 RPM / 0 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp1.png"><img src="images/native-gasdeck-deck-rpm2-temp1.png" alt="2 RPM / 1 temperaturfelt" width="150"></a><br><b>2 RPM / 1 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp2.png"><img src="images/native-gasdeck-deck-rpm2-temp2.png" alt="2 RPM / 2 temperaturfelt" width="150"></a><br><b>2 RPM / 2 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp3.png"><img src="images/native-gasdeck-deck-rpm2-temp3.png" alt="2 RPM / 3 temperaturfelt" width="150"></a><br><b>2 RPM / 3 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp4.png"><img src="images/native-gasdeck-deck-rpm2-temp4.png" alt="2 RPM / 4 temperaturfelt" width="150"></a><br><b>2 RPM / 4 temperaturfelt</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm3-temp0.png"><img src="images/native-gasdeck-deck-rpm3-temp0.png" alt="3 RPM / 0 temperaturfelt" width="150"></a><br><b>3 RPM / 0 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp1.png"><img src="images/native-gasdeck-deck-rpm3-temp1.png" alt="3 RPM / 1 temperaturfelt" width="150"></a><br><b>3 RPM / 1 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp2.png"><img src="images/native-gasdeck-deck-rpm3-temp2.png" alt="3 RPM / 2 temperaturfelt" width="150"></a><br><b>3 RPM / 2 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp3.png"><img src="images/native-gasdeck-deck-rpm3-temp3.png" alt="3 RPM / 3 temperaturfelt" width="150"></a><br><b>3 RPM / 3 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp4.png"><img src="images/native-gasdeck-deck-rpm3-temp4.png" alt="3 RPM / 4 temperaturfelt" width="150"></a><br><b>3 RPM / 4 temperaturfelt</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm4-temp0.png"><img src="images/native-gasdeck-deck-rpm4-temp0.png" alt="4 RPM / 0 temperaturfelt" width="150"></a><br><b>4 RPM / 0 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp1.png"><img src="images/native-gasdeck-deck-rpm4-temp1.png" alt="4 RPM / 1 temperaturfelt" width="150"></a><br><b>4 RPM / 1 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp2.png"><img src="images/native-gasdeck-deck-rpm4-temp2.png" alt="4 RPM / 2 temperaturfelt" width="150"></a><br><b>4 RPM / 2 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp3.png"><img src="images/native-gasdeck-deck-rpm4-temp3.png" alt="4 RPM / 3 temperaturfelt" width="150"></a><br><b>4 RPM / 3 temperaturfelt</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp4.png"><img src="images/native-gasdeck-deck-rpm4-temp4.png" alt="4 RPM / 4 temperaturfelt" width="150"></a><br><b>4 RPM / 4 temperaturfelt</b></td>
</tr>
</table>

### Digital

Disse ni visningene bruker **Hidden**. Med null turtallsfelt og null temperaturfelt viser Digital drivstoffreserven på plassen til motorinstrumentene.

<details>
<summary>0 RPM / 0 temperaturfelt</summary>

![0 RPM / 0 temperaturfelt](images/native-gasdeck-digital-rpm0-temp0.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 0** · **Temp displays = 0** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>0 RPM / 1 temperaturfelt</summary>

![0 RPM / 1 temperaturfelt](images/native-gasdeck-digital-rpm0-temp1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 0** · **Temp displays = 1** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 0 temperaturfelt</summary>

![1 RPM / 0 temperaturfelt](images/native-gasdeck-digital-rpm1-temp0.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 0** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 1 temperaturfelt</summary>

![1 RPM / 1 temperaturfelt](images/native-gasdeck-digital-rpm1-temp1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 1** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 2 temperaturfelt</summary>

![1 RPM / 2 temperaturfelt](images/native-gasdeck-digital-rpm1-temp2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>2 RPM / 2 temperaturfelt</summary>

![2 RPM / 2 temperaturfelt](images/native-gasdeck-digital-rpm2-temp2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 2** · **RPM displays = 2** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>2 RPM / 4 temperaturfelt</summary>

![2 RPM / 4 temperaturfelt](images/native-gasdeck-digital-rpm2-temp4.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 2** · **RPM displays = 2** · **Temp displays = 4** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>3 RPM / 3 temperaturfelt</summary>

![3 RPM / 3 temperaturfelt](images/native-gasdeck-digital-rpm3-temp3.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 3** · **RPM displays = 3** · **Temp displays = 3** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>4 RPM / 4 temperaturfelt</summary>

![4 RPM / 4 temperaturfelt](images/native-gasdeck-digital-rpm4-temp4.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 4** · **RPM displays = 4** · **Temp displays = 4** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Firemotorseksempel med riktig modellbilde

<table>
<tr>
<td><a href="images/native-gasdeck-quad-deck-photo.png"><img src="images/native-gasdeck-quad-deck-photo.png" alt="Firemotors B-24 / Deck / modellbilde" width="400"></a><br><b>Firemotors B-24 / Deck / modellbilde</b></td>
<td><a href="images/native-gasdeck-quad-deck-hidden.png"><img src="images/native-gasdeck-quad-deck-hidden.png" alt="Firemotors B-24 / Deck / Hidden" width="400"></a><br><b>Firemotors B-24 / Deck / Hidden</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-quad-digital-photo.png"><img src="images/native-gasdeck-quad-digital-photo.png" alt="Firemotors B-24 / Digital / modellbilde" width="400"></a><br><b>Firemotors B-24 / Digital / modellbilde</b></td>
<td><a href="images/native-gasdeck-quad-digital-hidden.png"><img src="images/native-gasdeck-quad-digital-hidden.png" alt="Firemotors B-24 / Digital / Hidden" width="400"></a><br><b>Firemotors B-24 / Digital / Hidden</b></td>
</tr>
</table>

## RPM-presentasjon

<details>
<summary>Deck / numerisk turtall</summary>

![Deck / numerisk turtall](images/native-gasdeck-numeric-deck.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Numeric** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Digital / numerisk turtall</summary>

![Digital / numerisk turtall](images/native-gasdeck-numeric-digital.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Numeric** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Drivstoffmetoder

Alle eksemplene viser 760 ml igjen på en tank på 1000 ml. Nederste linje viser valgt metode. Sammenlign [FLOW HOLD](images/flow-hold.png) og [FLOW GAP](images/flow-gap.png) ved korte og lange avbrudd med **Integrate flow**.

<details>
<summary>Capacity - consumed</summary>

![Capacity - consumed](images/native-gasdeck-fuel-method-1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Capacity - consumed** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Integrate flow</summary>

![Integrate flow](images/native-gasdeck-fuel-method-2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Remaining volume</summary>

![Remaining volume](images/native-gasdeck-fuel-method-3.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Remaining volume** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Remaining percent</summary>

![Remaining percent](images/native-gasdeck-fuel-method-4.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Remaining percent** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## RX-batterimetoder

I Digital står metoden under spenningen for hvert batteri. Har LiPo-batteriet egne målinger av spenning, strøm og forbruk, se [Smart Fuel ved 60 % startkapasitet](images/smart-fuel-start.png) og [reglene for godkjenning](Konfigurasjon-norsk.md#smart-fuel).

<details>
<summary>Consumed mAh</summary>

![Consumed mAh](images/native-gasdeck-rx-method-1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Percent sensor</summary>

![Percent sensor](images/native-gasdeck-rx-method-2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Percent sensor / Percent sensor**.

</details>

<details>
<summary>Voltage estimate</summary>

![Voltage estimate](images/native-gasdeck-rx-method-3.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Voltage estimate / Voltage estimate**.

</details>

<details>
<summary>RX1 consumed mAh / RX2 voltage estimate</summary>

![RX1 consumed mAh / RX2 voltage estimate](images/native-gasdeck-rx-mixed.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Voltage estimate**.

</details>

## Temperaturenheter

<details>
<summary>Temperatur i Fahrenheit</summary>

![Temperatur i Fahrenheit](images/native-gasdeck-fahrenheit.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Temperature unit = Fahrenheit**.

</details>

## Tema og farger

<details>
<summary>Radio theme</summary>

![Radio theme](images/native-gasdeck-radio-theme.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Background = Radio theme**.

</details>

<details>
<summary>Egen bakgrunns- og aksentfarge</summary>

![Egen bakgrunns- og aksentfarge](images/native-gasdeck-custom-theme.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Background = Custom**.

På mørk bakgrunn blir strekene for reserve, turtall og temperatur lyse.

</details>

<details>
<summary>Lys bakgrunn med modellbilde</summary>

![Tank på 76 % med reservestrek ved 20 % og egne streker for turtall og sylindertemperatur](images/gasdeck-custom-markers.png)

**Display style = Deck** · **Background = Custom** · **Image source = Selected model**.

Den svarte streken på tankmåleren viser reserven på 20 %. De tre strekene nederst viser hvor rødsonen for turtall begynner og når hver sylinder får temperaturvarsel. Begge varselgrensene er satt til 140 °C i eksempelet.

</details>

## RF

<details>
<summary>Tre uavhengige RF-målinger</summary>

![Tre uavhengige RF-målinger](images/native-gasdeck-rf-three.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **RF displays = 3**.

</details>

## Manglende data og varsling

De to første bildene viser høy motortemperatur ved varselgrensen og ved kritisk grense. Sammenlign de manglende målingene nedenfor med [varselet om lite drivstoff](images/gasdeck-low-fuel.png) ved 12 % igjen og 20 % reserve.

<details>
<summary>Høy motortemperatur</summary>

![Første føler på 146 °C med HIGH ENGINE TEMP og varselgrense på 140 °C](images/gasdeck-high-temperature.png)

**Display style = Deck** · **Image source = Image file** · **Temp displays = 2** · **High temp alert = ON** · **Temp 1 warning = 140 °C**.

</details>

<details>
<summary>For varm motor</summary>

![Første føler på 163 °C med ENGINE OVERHEAT og kritisk grense på 160 °C](images/gasdeck-overheat.png)

**Display style = Deck** · **Image source = Image file** · **Temp displays = 2** · **High temp alert = ON** · **Temp 1 critical = 160 °C**.

</details>

<details>
<summary>Mangler turtall, temperatur, drivstoffnivå og forbruk for RX1</summary>

![Mangler turtall, temperatur, drivstoffnivå og forbruk for RX1](images/native-gasdeck-missing-telemetry.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Øvrige valg og kildeavhengigheter

Dette galleriet dekker de ulike visningsvalgene; det er ikke alle kombinasjoner av egendefinerte farger, sensornavn og tallverdier. **Radio theme / Black / Custom**, egen aksentfarge og valgfri font kan tilpasses uavhengig. La Font file (**Advanced settings**) være tom for native ETHOS-fonter. Fullskjerm betyr hele LCD-flaten til radioen, også ved lavere oppløsning.

[Smart Fuel](Konfigurasjon-norsk.md#smart-fuel) krever egen spenning, strøm og forbruk for hvert LiPo-batteri. Nye oppsett bruker Voltage estimate og Integrate flow. Hver temperaturmåler har egne grenser.

Hvert RX-batteri velges som **LiPo / LiFe**, med eget celletall og metode. Drivstoff kan beregnes fra **Capacity - consumed / Integrate flow / Remaining volume / Remaining percent**. Bruk **ml eller L** for volum og **ml/min, L/min eller ml/s** for flow etter kildens faktiske enhet; visningen bruker ml og ml/min. RF har 1–3 faktiske kilder. RPM-/temperaturgrenser, reservemengde, alarmer og flylogg er forklart i oppsettsguiden.

Grå felt beholder verdiene sine. En kilde kan fortsatt være nødvendig for beregning, alarm eller logg når et instrument er skjult. Manglende måling vises som ukjent, ikke null eller fullt. Slå av **Synthetic preview** for å vise direkte telemetri. Se [oppsettsguiden](Konfigurasjon-norsk.md) for full feltreferanse og [NOTICE](../NOTICE.md) for modellbilder.

B-24-illustrasjon av [charner1963, Wikimedia Commons / Openclipart, CC0 1.0](https://commons.wikimedia.org/wiki/File:Consolidated_B-24_Liberator.svg).
