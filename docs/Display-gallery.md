# GasDeck — display and telemetry gallery

[Home](../README.md) | [Norsk](Visningsgalleri-norsk.md) | [Configuration](Configuration.md)

The [screenshots](images/README.md) come from the X20RS-EU simulator running ETHOS 26.2.1. The readings are illustrative. Compare Deck and Digital below, then choose the RPM and temperature displays that match your model. For help linking sources, see [Sensor setup](Configuration.md#sensor-setup).

## Deck and Digital, with and without a picture

<table>
<tr>
<td><a href="images/native-gasdeck-deck-photo.png"><img src="images/native-gasdeck-deck-photo.png" alt="Deck / model picture" width="400"></a><br><b>Deck / model picture</b></td>
<td><a href="images/native-gasdeck-deck-hidden.png"><img src="images/native-gasdeck-deck-hidden.png" alt="Deck / Hidden" width="400"></a><br><b>Deck / Hidden</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-digital-photo.png"><img src="images/native-gasdeck-digital-photo.png" alt="Digital / model picture" width="400"></a><br><b>Digital / model picture</b></td>
<td><a href="images/native-gasdeck-digital-hidden.png"><img src="images/native-gasdeck-digital-hidden.png" alt="Digital / Hidden" width="400"></a><br><b>Digital / Hidden</b></td>
</tr>
</table>

Choose **Appearance → Display style** for Deck or Digital. The views on the left use **Image source → Image file**. Choose **Selected model** to use the picture assigned in ETHOS. The views on the right use **Hidden**, which gives the picture area to the instruments. Deck is the default. Display choices preserve sources and calculation methods.

## Choices in the app

Open **Configure widget → Appearance**. You can set the display style and image source independently.

<table>
<tr>
<td><img src="images/native-gasdeck-style-choices.png" alt="Display style: Deck / Digital"><br><b>Display style</b></td>
<td><img src="images/native-gasdeck-image-choices.png" alt="Image source: Selected model / Image file / Hidden"><br><b>Image source</b></td>
</tr>
</table>

The four views above use **Retro LCD** for RPM and **Celsius** for temperature. Their **1000 ml** tank uses **Integrate flow** with a **20%** reserve. Under **Advanced settings**, flow input units are **Auto** (ml/min) and calibration is **100%**. Two RF readings show VFR in percent.

Both RX batteries are 2S LiPo packs rated at 2500 mAh. These dashboard examples use **Consumed mAh** with a separate counter for each pack. The [configuration guide](Configuration.md) shows the **Voltage estimate** setup for models with only a shared consumption counter.

## Aircraft, readings and telemetry

The aerobatic model illustrates a 120 cc twin-cylinder engine. Set **Engine count = 1**, **RPM displays = 1** and **Temp displays = 2** for one RPM reading and two cylinder head temperatures.

The **B-24 scale example** has four 20 cc engines. Set **Engine count**, **RPM displays** and **Temp displays** to **4** for one RPM reading and one temperature per engine. The tank display needs a combined fuel reading for all four engines.

| Program role | Readings represented in these examples | Suitable installation |
| --- | --- | --- |
| RX1 / RX2 voltage | Separate battery voltage — V | A receiver/power-management unit with both feeds measured |
| RX1 / RX2 consumed mAh | Separate consumption counters — mAh | Independent current/consumption measurement per battery |
| RX total current / mAh | Combined current — A; combined consumption — mAh | Measured aggregate current and its counter / ETHOS Consumption |
| RPM 1–4 | Independent mechanical RPM — rpm | AES II RPM inputs or compatible third-party engine telemetry |
| Temperature 1–4 | Independent CHT probes — °C | AES II with probes suitable for the selected inputs, or compatible temperature telemetry |
| Fuel flow | Instantaneous fuel flow — ml/min | AES II with a compatible flowmeter; select current flow, not average/maximum |
| Fuel used / Fuel remaining | Volume or remaining percent | Select only the field required by Tank value from |
| Ignition | Actual status or a switch/channel command | A command is not proof that ignition power is present |
| RF / TX / timer | VFR %, transmitter V, model timer s | Discovered receiver/radio/model sources |

Example readings vary by model. One setup uses RX1 7.80 V / 87% / 325 mAh, RX2 7.60 V / 85% / 375 mAh, 2500 mAh per battery. Total consumption is 700 mAh and current is 1.80 A. Tank 1000 ml, remaining 760 ml / 76%, flow 18.0 ml/min. Do not split a combined consumption source into two invented per-battery counters.

**Engine count**, **RPM displays** and **Temp displays** are independent. A single engine may have four probes; a multi-engine installation may have fewer sensors. Zero hides that instrument family without pretending a missing reading is zero.

See the [FrSky AES II description](https://www.frsky-rc.biz/ws/frsky-advanced-engine-suite-ii-aes-ii.html) and [FrSky AES II manual](https://www.flyingtech.co.uk/wp-content/uploads/2024/05/Advanced-Engine-Suite-II-Manual.pdf) for RPM, temperature and flow inputs and their electrical/probe requirements. AES II supports more temperature inputs than GasDeck's four display slots; select the probes you need. Third-party telemetry is usable when ETHOS exposes the required numeric role/unit. Verify protocol and input compatibility separately from selecting a display slot.

## RPM and temperature counts

These 25 Deck views use **Hidden** with zero to four RPM readings and zero to four temperature probes. Select a picture to see it at full resolution. The examples use one engine per RPM reading, with a minimum of one engine. You can add extra temperature probes to a single engine.

<table>
<tr>
<td><a href="images/native-gasdeck-deck-rpm0-temp0.png"><img src="images/native-gasdeck-deck-rpm0-temp0.png" alt="0 RPM / 0 temperatures" width="150"></a><br><b>0 RPM / 0 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp1.png"><img src="images/native-gasdeck-deck-rpm0-temp1.png" alt="0 RPM / 1 temperature" width="150"></a><br><b>0 RPM / 1 temperature</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp2.png"><img src="images/native-gasdeck-deck-rpm0-temp2.png" alt="0 RPM / 2 temperatures" width="150"></a><br><b>0 RPM / 2 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp3.png"><img src="images/native-gasdeck-deck-rpm0-temp3.png" alt="0 RPM / 3 temperatures" width="150"></a><br><b>0 RPM / 3 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm0-temp4.png"><img src="images/native-gasdeck-deck-rpm0-temp4.png" alt="0 RPM / 4 temperatures" width="150"></a><br><b>0 RPM / 4 temperatures</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm1-temp0.png"><img src="images/native-gasdeck-deck-rpm1-temp0.png" alt="1 RPM / 0 temperatures" width="150"></a><br><b>1 RPM / 0 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp1.png"><img src="images/native-gasdeck-deck-rpm1-temp1.png" alt="1 RPM / 1 temperature" width="150"></a><br><b>1 RPM / 1 temperature</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp2.png"><img src="images/native-gasdeck-deck-rpm1-temp2.png" alt="1 RPM / 2 temperatures" width="150"></a><br><b>1 RPM / 2 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp3.png"><img src="images/native-gasdeck-deck-rpm1-temp3.png" alt="1 RPM / 3 temperatures" width="150"></a><br><b>1 RPM / 3 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm1-temp4.png"><img src="images/native-gasdeck-deck-rpm1-temp4.png" alt="1 RPM / 4 temperatures" width="150"></a><br><b>1 RPM / 4 temperatures</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm2-temp0.png"><img src="images/native-gasdeck-deck-rpm2-temp0.png" alt="2 RPM / 0 temperatures" width="150"></a><br><b>2 RPM / 0 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp1.png"><img src="images/native-gasdeck-deck-rpm2-temp1.png" alt="2 RPM / 1 temperature" width="150"></a><br><b>2 RPM / 1 temperature</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp2.png"><img src="images/native-gasdeck-deck-rpm2-temp2.png" alt="2 RPM / 2 temperatures" width="150"></a><br><b>2 RPM / 2 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp3.png"><img src="images/native-gasdeck-deck-rpm2-temp3.png" alt="2 RPM / 3 temperatures" width="150"></a><br><b>2 RPM / 3 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm2-temp4.png"><img src="images/native-gasdeck-deck-rpm2-temp4.png" alt="2 RPM / 4 temperatures" width="150"></a><br><b>2 RPM / 4 temperatures</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm3-temp0.png"><img src="images/native-gasdeck-deck-rpm3-temp0.png" alt="3 RPM / 0 temperatures" width="150"></a><br><b>3 RPM / 0 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp1.png"><img src="images/native-gasdeck-deck-rpm3-temp1.png" alt="3 RPM / 1 temperature" width="150"></a><br><b>3 RPM / 1 temperature</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp2.png"><img src="images/native-gasdeck-deck-rpm3-temp2.png" alt="3 RPM / 2 temperatures" width="150"></a><br><b>3 RPM / 2 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp3.png"><img src="images/native-gasdeck-deck-rpm3-temp3.png" alt="3 RPM / 3 temperatures" width="150"></a><br><b>3 RPM / 3 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm3-temp4.png"><img src="images/native-gasdeck-deck-rpm3-temp4.png" alt="3 RPM / 4 temperatures" width="150"></a><br><b>3 RPM / 4 temperatures</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-deck-rpm4-temp0.png"><img src="images/native-gasdeck-deck-rpm4-temp0.png" alt="4 RPM / 0 temperatures" width="150"></a><br><b>4 RPM / 0 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp1.png"><img src="images/native-gasdeck-deck-rpm4-temp1.png" alt="4 RPM / 1 temperature" width="150"></a><br><b>4 RPM / 1 temperature</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp2.png"><img src="images/native-gasdeck-deck-rpm4-temp2.png" alt="4 RPM / 2 temperatures" width="150"></a><br><b>4 RPM / 2 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp3.png"><img src="images/native-gasdeck-deck-rpm4-temp3.png" alt="4 RPM / 3 temperatures" width="150"></a><br><b>4 RPM / 3 temperatures</b></td>
<td><a href="images/native-gasdeck-deck-rpm4-temp4.png"><img src="images/native-gasdeck-deck-rpm4-temp4.png" alt="4 RPM / 4 temperatures" width="150"></a><br><b>4 RPM / 4 temperatures</b></td>
</tr>
</table>

### Digital

These nine views use **Hidden**. With both display counts at zero, Digital uses the engine area for the fuel reserve.

<details>
<summary>0 RPM / 0 temperatures</summary>

![0 RPM / 0 temperatures](images/native-gasdeck-digital-rpm0-temp0.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 0** · **Temp displays = 0** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>0 RPM / 1 temperature</summary>

![0 RPM / 1 temperature](images/native-gasdeck-digital-rpm0-temp1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 0** · **Temp displays = 1** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 0 temperatures</summary>

![1 RPM / 0 temperatures](images/native-gasdeck-digital-rpm1-temp0.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 0** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 1 temperature</summary>

![1 RPM / 1 temperature](images/native-gasdeck-digital-rpm1-temp1.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 1** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>1 RPM / 2 temperatures</summary>

![1 RPM / 2 temperatures](images/native-gasdeck-digital-rpm1-temp2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>2 RPM / 2 temperatures</summary>

![2 RPM / 2 temperatures](images/native-gasdeck-digital-rpm2-temp2.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 2** · **RPM displays = 2** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>2 RPM / 4 temperatures</summary>

![2 RPM / 4 temperatures](images/native-gasdeck-digital-rpm2-temp4.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 2** · **RPM displays = 2** · **Temp displays = 4** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>3 RPM / 3 temperatures</summary>

![3 RPM / 3 temperatures](images/native-gasdeck-digital-rpm3-temp3.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 3** · **RPM displays = 3** · **Temp displays = 3** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>4 RPM / 4 temperatures</summary>

![4 RPM / 4 temperatures](images/native-gasdeck-digital-rpm4-temp4.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 4** · **RPM displays = 4** · **Temp displays = 4** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Four-engine example with matching aircraft artwork

<table>
<tr>
<td><a href="images/native-gasdeck-quad-deck-photo.png"><img src="images/native-gasdeck-quad-deck-photo.png" alt="Four-engine B-24 / Deck / picture" width="400"></a><br><b>Four-engine B-24 / Deck / picture</b></td>
<td><a href="images/native-gasdeck-quad-deck-hidden.png"><img src="images/native-gasdeck-quad-deck-hidden.png" alt="Four-engine B-24 / Deck / Hidden" width="400"></a><br><b>Four-engine B-24 / Deck / Hidden</b></td>
</tr>
<tr>
<td><a href="images/native-gasdeck-quad-digital-photo.png"><img src="images/native-gasdeck-quad-digital-photo.png" alt="Four-engine B-24 / Digital / picture" width="400"></a><br><b>Four-engine B-24 / Digital / picture</b></td>
<td><a href="images/native-gasdeck-quad-digital-hidden.png"><img src="images/native-gasdeck-quad-digital-hidden.png" alt="Four-engine B-24 / Digital / Hidden" width="400"></a><br><b>Four-engine B-24 / Digital / Hidden</b></td>
</tr>
</table>

## RPM presentation

<details>
<summary>Deck / Numeric RPM</summary>

![Deck / Numeric RPM](images/native-gasdeck-numeric-deck.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Numeric** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

<details>
<summary>Digital / Numeric RPM</summary>

![Digital / Numeric RPM](images/native-gasdeck-numeric-digital.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Numeric** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Fuel methods

Each example shows 760 ml left in a 1000 ml tank. The bottom line identifies the active method. For interruptions during **Integrate flow**, compare [FLOW HOLD](images/flow-hold.png) and [FLOW GAP](images/flow-gap.png).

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

## RX battery methods

Check the method under each voltage in Digital. For a LiPo with individual voltage, current and consumption readings, see the [Smart Fuel start at 60%](images/smart-fuel-start.png) and [acceptance rules](Configuration.md#smart-fuel).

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

## Temperature units

<details>
<summary>Fahrenheit temperature labels</summary>

![Fahrenheit temperature labels](images/native-gasdeck-fahrenheit.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Temperature unit = Fahrenheit**.

</details>

## Theme and colors

<details>
<summary>Radio theme</summary>

![Radio theme](images/native-gasdeck-radio-theme.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Background = Radio theme**.

</details>

<details>
<summary>Custom background/accent</summary>

![Custom background/accent](images/native-gasdeck-custom-theme.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **Background = Custom**.

The reserve, RPM and temperature markers turn light on the dark background.

</details>

<details>
<summary>Light custom background with a model picture</summary>

![Tank at 76% with a reserve line at 20% and separate RPM and cylinder temperature markers](images/gasdeck-custom-markers.png)

**Display style = Deck** · **Background = Custom** · **Image source = Selected model**.

The black line on the fuel gauge marks the 20% reserve. The three lines below it mark the RPM red zone and the two cylinder warnings, both set to 140 °C in this example.

</details>

## RF

<details>
<summary>Three independent RF displays</summary>

![Three independent RF displays](images/native-gasdeck-rf-three.png)

**Display style = Deck** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh** · **RF displays = 3**.

</details>

## Missing data and warnings

The first two screens show high engine temperature at the warning limit and at the critical limit. Compare the missing readings below with the [low fuel warning](images/gasdeck-low-fuel.png) at 12% remaining and a 20% reserve.

<details>
<summary>High engine temperature</summary>

![First probe at 146 °C with HIGH ENGINE TEMP and the warning limit at 140 °C](images/gasdeck-high-temperature.png)

**Display style = Deck** · **Image source = Image file** · **Temp displays = 2** · **High temp alert = ON** · **Temp 1 warning = 140 °C**.

</details>

<details>
<summary>Engine overheat</summary>

![First probe at 163 °C with ENGINE OVERHEAT and the critical limit at 160 °C](images/gasdeck-overheat.png)

**Display style = Deck** · **Image source = Image file** · **Temp displays = 2** · **High temp alert = ON** · **Temp 1 critical = 160 °C**.

</details>

<details>
<summary>Missing RPM, temperature, fuel and RX1 consumption readings</summary>

![Missing RPM, temperature, fuel and RX1 consumption readings](images/native-gasdeck-missing-telemetry.png)

**Display style = Digital** · **Image source = Hidden** · **Engine count = 1** · **RPM displays = 1** · **Temp displays = 2** · **RPM style = Retro LCD** · **Tank value from = Integrate flow** · **RX1 / RX2 remaining = Consumed mAh / Consumed mAh**.

</details>

## Other choices and source dependencies

This gallery covers the distinct display choices, rather than every combination of arbitrary colors, sensor names and readings. **Radio theme / Black / Custom**, an accent color and optional font can be set independently. Leave Font file (**Advanced settings**) blank for native ETHOS fonts. Full screen means the radio’s complete LCD, including at a lower resolution.

[Smart Fuel](Configuration.md#smart-fuel) requires separate voltage, current and consumption for each LiPo. New setups start with Voltage estimate and Integrate flow. Each temperature probe has its own pair of limits.

Each RX battery has **LiPo / LiFe**, its own cell count and method. Fuel methods are **Capacity - consumed / Integrate flow / Remaining volume / Remaining percent**. Match **ml or L** volume and **ml/min, L/min or ml/s** flow inputs to the actual source; the display uses ml and ml/min. RF has 1–3 actual sources. RPM/temperature limits, reserve, alerts and flight logging are covered in the configuration guide.

Inactive fields retain their values. A source may still be required for calculation, alarm or logging when a display is hidden. Missing measurements remain unknown, not zero or full. Turn **Synthetic preview** off for live telemetry. See the [configuration guide](Configuration.md) for the complete field reference and [NOTICE](../NOTICE.md) for aircraft artwork.

B-24 artwork by [charner1963, Wikimedia Commons / Openclipart, CC0 1.0](https://commons.wikimedia.org/wiki/File:Consolidated_B-24_Liberator.svg).
