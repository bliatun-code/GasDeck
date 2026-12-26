# GasDeck: installation and usage

[Display gallery: Deck and Digital with/without a picture, settings and telemetry sources](Display-gallery.md)

[Home](../README.md) | [Illustrated guide](Configuration.md) | [Norsk](Konfigurasjon-norsk.md)

## Installation

Back up your [models and scripts](#upgrading-and-rollback) before updating. Download the release asset [GasDeck-2026.12-v3.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v3/GasDeck-2026.12-v3.zip).

- In **FrSky Suite**, connect your radio, open **Lua library → Install Lua Scripts**, select the ZIP and click **Install scripts**.
- For manual installation, create `/scripts/GasDeck/` on the radio's script drive. Copy all six files from the ZIP into it. The loader requires both Lua files.

```text
scripts/
  GasDeck/
    main.lua
    deck.lua
    ethos_lua_manifest.json
    INSTALL.txt
    LICENSE
    NOTICE.md
```

Restart ETHOS after installation.
On first installation, select **GasDeck** in a full-screen widget area and configure your model's sources,
capacities and fuel method.
Open **Configure widget** from the widget menu and check for **2026.12-v3** at the top.
Suite displays this release as **26.12.3**.
If Suite's installed entry has not refreshed, leave and reopen **Lua library**.

If the widget still shows an older version after restarting, reconnect the radio,
remove only `/scripts/GasDeck/main.luac` and restart ETHOS again.

Logging and **Synthetic preview** default to Off. Keep preview off for live telemetry. For a TD SR18 with AES II, follow the illustrated guide in [English](Configuration.md) or [Norwegian](Konfigurasjon-norsk.md).

## Display style and model picture

Use a full-screen area covering the entire radio LCD. A split area shows **Full screen required**. If ETHOS cannot report the LCD dimensions, GasDeck retries automatically.

Under **Appearance**, Deck puts the tank beside separate RX battery bars and shows RPM and temperatures below. Digital places the engine instruments above the fuel and battery panels. Both offer **Selected model**, **Image file** or **Hidden**. Hidden gives instruments the picture area. Display changes preserve sensor choices, calculations, alerts and logging.

## Upgrading and rollback

Back up the SD card and ETHOS model storage together. Include the full `/scripts/` directory with every loose `.cfg` and `.dat` file. Keep your existing widget. Saved methods, sources, temperature limits and flight counts carry forward. Older models with a single temperature limit pair use it for all four slots. A missing Flow hold time defaults to 10 s. An alert you turned off stays off, except **Alert on estimate**, which is turned on once.

An unchanged setup can still be read by 2026.12-v2. A changed **RX battery reserve** or **Temperature WAV**, or **Alert on estimate** or **High temp alert** turned off, is saved as GD9. 2026.12-v2 then shows a settings error and leaves the files untouched. Other new settings can prevent older releases from opening a model's setup. Before rolling back, save a separate copy of the current state. Restore the older scripts, model and settings files together from the matching backup. A display change cannot convert saved files to an earlier format.

## Quick setup

- Enter the chemistry, cell count and capacity of each connected battery. New models use **Voltage estimate** and **Integrate flow**. Check both tank size and actual fuel loaded.
- Discover sensors in ETHOS. Choose them all in [Sensor setup](Configuration.md#sensor-setup). **Suggest** fills gaps and **Remap** revises saved links. On ETHOS 1.6.8, pick each sensor yourself on the same page.
- If the source list is empty, a matching **Source backup** may be available with one widget per model. Choose **Review... → Restore** before editing, then check every field.
- Under **Alerts**, set **Temp 1 warning**, **Temp 1 critical** and the corresponding limits for each additional probe. Enter limits in Celsius.

## Hardware mapping

Discover sensors in ETHOS first. This example uses two RX voltage estimates,
combined RX consumption, one RPM input, two temperature probes and integrated fuel flow.

| Example source and unit | GasDeck assignment |
| --- | --- |
| RxBatt1 / RxBatt2 — V | RX1 voltage / RX2 voltage; Remaining from = Voltage estimate |
| RxCurrent — A | RX total current |
| Calculated RxConsumption — mAh | RX total mAh |
| AES RPM 1 — r/m | RPM 1 |
| AES temp. 5 — °C | Temperature 1 |
| Second temperature probe — °C | Temperature 2 |
| AES flow — ml/min | Fuel flow; Tank value from = Integrate flow |
| Ignition switch/channel/status | Ignition status under Ignition; never inferred from RPM |
| RSSI 2.4G / RSSI 900M — dB | RF1 / RF2 |
| VFR 2.4G / VFR 900M — % | Optional Log RF1 / Log RF2 |

Sensor names are editable; the reading type and unit must match the field.
Inactive configuration fields are grey. GasDeck can display up to four selected RPM
and temperature readings; it does not create additional sensors.

Create an ETHOS **Consumption** sensor and name it **RxConsumption** or another useful name. Use **Source = RxCurrent**, **mAh** and
**Persistent**, then reset manually after fully charging both packs it measures.
Do not reset it on ignition changes or RF loss. Combined consumption cannot identify
each pack's use; do not halve it or assign it to both batteries.
Follow the [step-by-step recipe](Configuration.md#if-consumed-mah-is-missing).

For other battery/fuel methods, see the [advanced reference](Configuration.md#reference).
AES remaining-volume/percent sources need their own tank/reset setup; GasDeck Refuel
does not change those external readings.
Consult the [FrSky AES II manual](https://www.flyingtech.co.uk/wp-content/uploads/2024/05/Advanced-Engine-Suite-II-Manual.pdf)
and [FrSky TD SR18 manual](https://www.frsky-rc.com/wp-content/uploads/Downloads/Amanual/TD%20SR18%20Manual.pdf)
for hardware setup, and [ETHOS telemetry documentation](https://ethos-doc.frsky-rc.com/model-setup/telemetry/)
for sensor discovery and calculated sources.

## Alerts

All alerts are on in a new setup. **Low RX battery alert** sounds at **RX battery reserve** and also when a configured pack reads 1 V or less for five seconds. **Low fuel alert** sounds at **Fuel reserve**. **High temp alert** sounds when a temperature on the display reaches its warning or critical limit and is silent while **Ignition status** reads OFF. New setups start at 140 °C and 160 °C, which are cautious values for a probe under the spark plug. See [Alerts](Configuration.md#6-alerts).

## Estimates and safety

**Voltage estimate** is approximate, especially with LiFe. For a LiPo with its own direct voltage, current and consumption, [Smart Fuel](Configuration.md#smart-fuel) uses the lower starting charge estimate and tracks further mAh use. Keep ignition OFF during the 10-second check. Review yellow starts for each pack separately. Red starts cannot be acknowledged. Always check the actual charge and the source if a counter falls unexpectedly.

**Integrate flow** uses the last rate for up to 10 seconds by default. Set **Flow hold time** from 0 to 15 seconds. **FLOW GAP** freezes the last estimate and stops reserve alerts. Check the amount on the ground and confirm Refuel to resume.

A command alone cannot verify ignition power. GasDeck never controls ignition, throttle, receiver power, safety switches or failsafe. Keep native alerts and physical safeguards in place.

## Model image and fonts

Reuse the model's selected image path; fitting preserves aspect ratio. **320 x 180** is a good 16:9 illustration size
for this GasDeck panel; 290 x 191 also works with different unused margins.
A picture can have at most 160,000 pixels. An 800 x 480 image is over that limit,
and the picture area then shows "Max 160k pixels; try 290x191".
In FrSky Suite's Image manager, set Output size to **480 x 320** or **480 x 272**,
not the 800 x 480 that may be marked Recommended. The BMP file it saves works.
An RGB/RGBA 8-bit PNG also works, but not palette/16-bit PNG.
A larger picture uses more radio memory and does not look sharper in this area.
The example artwork is optional; you can use your model's own picture.
Leave **Font file** (Advanced settings) blank to use the radio's native fonts.

## Flight logs and model settings

Receiver batteries often stay connected between flights. With valid ignition OFF,
GasDeck ends the current session and retains its qualified log. The next ignition
ON starts a new qualification. Unknown ignition pauses the same session; an
unqualified start does not count or replace the previous log.

After filling the tank, set **Refill amount**, exit **Synthetic preview** and choose
**Refuel... > Confirm**. Refuel works with the model switched off or ignition ON.
It is blocked while a counted flight is still running, with an explanation in the
dialog. A paused flight is completed without changing its count. With the sensor
offline, confirmation is registered while the tank meter stays unknown. The estimate
appears when the model is switched on and the first valid fuel reading arrives;
earlier consumption cannot be recovered. Direct remaining sensors are not changed.
See [Refuel and data gaps](Configuration.md#refuel-and-data-gaps).

The last qualified log stays visible after aircraft shutdown and while the next
flight qualifies. A radio restart or model switch clears its statistics and graphs; the flight count
is saved for each model. GasDeck loads only for models that use it and is released
again when you switch to a model without it. Graphs retain brief signal drops and show gaps when readings
are missing. Live traces can take a few seconds to update.

Choose **Flight log** from the Home menu. **Diagnostics** is the button
at the bottom right, also available with an empty log. Turn the wheel right to
select it, then short-press, or touch it directly. **RTN** returns from the log or
diagnostics to Dashboard; close any open menu first. Another RTN uses ETHOS's normal
navigation. The background stays still while Home is open, for up to 30 seconds;
telemetry, alerts and logging continue. **Reset live peaks** is under
**Configure widget > Flight log**. See [Home menu and navigation](Configuration.md#home-menu-and-navigation).

Settings and flight counts are saved separately for each model. Keep the model,
widget settings and flight-counter files together in your backup when updating
or moving to another SD card.

[License](../LICENSE) | [Notice](../NOTICE.md) | [Change log](../CHANGELOG.md)
