# GasDeck

GasDeck puts fuel, receiver batteries and engine readings on one full-screen dashboard for FrSky ETHOS. Use **ETHOS 26.2.1** for sensor suggestions and remapping. ETHOS 1.6.8 supports manual setup.

**GasDeck 2026.12-v3** · FrSky Suite **26.12.3** · [Norsk veiledning](docs/Konfigurasjon-norsk.md)

[Download GasDeck-2026.12-v3.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v3/GasDeck-2026.12-v3.zip) | [Release notes](https://github.com/bliatun-code/GasDeck/releases/tag/gasdeck-2026.12-v3)

<table>
<tr>
<td><img src="docs/images/native-gasdeck-deck-photo.png" alt="Deck / model picture" width="400"><br><b>Deck / model picture</b></td>
<td><img src="docs/images/native-gasdeck-deck-hidden.png" alt="Deck / Hidden" width="400"><br><b>Deck / Hidden</b></td>
</tr>
<tr>
<td><img src="docs/images/native-gasdeck-digital-photo.png" alt="Digital Engine / model picture" width="400"><br><b>Digital Engine / model picture</b></td>
<td><img src="docs/images/native-gasdeck-digital-hidden.png" alt="Digital Engine / Hidden" width="400"><br><b>Digital Engine / Hidden</b></td>
</tr>
<tr>
<td><img src="docs/images/native-gasdeck-custom-theme.png" alt="Fuel reserve, RPM and temperature markers on a dark background" width="400"><br><b>Deck / dark Custom background</b></td>
<td><img src="docs/images/gasdeck-custom-markers.png" alt="Tank at 76% with a reserve line at 20% and separate RPM and cylinder temperature markers" width="400"><br><b>Deck / light Custom background</b></td>
</tr>
</table>

The [screenshots](docs/images/README.md) come from the X20RS-EU simulator running ETHOS 26.2.1. The sensor readings and flight history are illustrative.

[Full display gallery and sensor setups](docs/Display-gallery.md) |
[Norsk visningsgalleri](docs/Visningsgalleri-norsk.md) |
[Illustrated configuration guide](docs/Configuration.md) |
[Norsk veiledning](docs/Konfigurasjon-norsk.md) |
[Installation and usage](docs/GasDeck.md) |
[Lua source](scripts/GasDeck/deck.lua)

## What's new in December

- [Sensor setup](docs/Configuration.md#sensor-setup) is the one place where you choose every telemetry sensor. **Suggest** fills empty fields and **Remap** also replaces links after a new discovery. Suggestions are saved only when you confirm.
- [Alerts](docs/Configuration.md#6-alerts) are on from the start. High engine temperature has its own sound, and **RX battery reserve** can be set from 1 to 90%.
- **Custom backgrounds** now show the fuel reserve line, RPM red zone and temperature warnings in Deck. The two RX indicators keep their horizontal bars.
- **Deck** groups the tank level, reserve and flow beside two separate RX battery readings. **Digital** gives engine instruments more space. Choose **Hidden** under Image source to use the picture area for readings.
- [Smart Fuel](docs/Configuration.md#smart-fuel) estimates the starting charge of a partially charged LiPo, then tracks each receiver battery by its own mAh counter.
- [Integrate flow](docs/Configuration.md#refuel-and-data-gaps) can bridge short telemetry gaps. **Flow hold time** defaults to 10 seconds. The display marks the last estimate if the gap lasts longer.
- [Recover matching sources](docs/Configuration.md#restoring-missing-sources) from a separate copy when the widget has lost its source selections.
- Set separate temperature warnings and critical limits for up to four probes, including a cylinder head and exhaust pipe.

## Choose your engine deck

<table>
<tr><td><img src="docs/images/native-gasdeck-deck-photo.png" alt="One RPM and two temperatures"><br><b>One engine</b><br>RPM, flow and tank reserve.</td><td><img src="docs/images/native-gasdeck-deck-rpm1-temp4.png" alt="One RPM and four temperatures"><br><b>Four temperatures</b><br>Independently chosen measurement points.</td></tr>
<tr><td><img src="docs/images/native-gasdeck-quad-deck-photo.png" alt="Four RPM, four temperatures and two RF slots"><br><b>Four engines</b><br>Up to four RPM and four temperatures.</td><td><img src="docs/images/native-gasdeck-numeric-deck.png" alt="Numeric measured RPM"><br><b>Numeric RPM</b><br>Measured speed and session peak.</td></tr>
<tr><td><img src="docs/images/gasdeck-flight-log.png" alt="Illustrative flight summary"><br><b>Flight summary</b><br>Peaks, fuel use and RF signal history.</td><td><img src="docs/images/gasdeck-low-fuel.png" alt="Low fuel at 12% with a 20% reserve and separate receiver battery readings"><br><b>Reserve and alerts</b><br>12% remaining with a 20% reserve.</td></tr>
</table>

## Set up a model

1. Select **GasDeck** in a full-screen area. Discover sensors in ETHOS, then choose **Configure widget → Sensor setup → Suggest**. Review each match and confirm with **Apply... → Use suggestions**. Choose the remaining sensors on the same page.
2. Enter **Chemistry**, **Cells** and **Capacity** for each connected battery. New setups start with **Voltage estimate** for both packs. **RX total current** and **RX total mAh** take shared readings.
3. Choose **RPM displays** and **Temp displays** independently. Check the temperature limits under **Alerts** against your engine manual. Turn on **Advanced settings** and reopen Configure widget for tuning, input units and alert sounds.
4. New tanks start with **Integrate flow**. Check the live fuel flow, tank size and actual amount loaded. Choose **Refuel... → Confirm** on the ground and verify the level when readings arrive.

Existing models retain their saved methods. See the [illustrated guide](docs/Configuration.md) for other battery and tank options.

<table>
<tr><td><img src="docs/images/gasdeck-setup-sensors.png" alt="Sensor setup with the receiver battery sensors chosen" width="400"><br><b>Sensor setup</b></td><td><img src="docs/images/gasdeck-setup-alert.png" alt="Alerts for RX battery, fuel and engine temperature" width="400"><br><b>Alerts</b></td></tr>
</table>

## Alerts

GasDeck sounds at your **RX battery reserve**, normally 30%, at your **Fuel reserve**, normally 20%, and when an engine temperature reaches its limit. New setups start at 140 °C for the warning and 160 °C for critical. These are cautious values. Follow the manual for your engine. An upgrade keeps your own limits. See [Alerts](docs/Configuration.md#6-alerts).

![163 °C on the first probe with ENGINE OVERHEAT and the critical limit at 160 °C](docs/images/gasdeck-overheat.png)

## Install GasDeck

Back up the SD card and ETHOS models together, including loose files under `/scripts/`. Keep the configured widget. Read [upgrading and rollback](docs/GasDeck.md#upgrading-and-rollback) before installing.

Download [GasDeck-2026.12-v3.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v3/GasDeck-2026.12-v3.zip) from the release assets.

- In **FrSky Suite**, open **Lua library → Install Lua Scripts**, select the ZIP and choose **Install scripts**.
- For manual installation, copy all six files from the ZIP into `/scripts/GasDeck/`. Keep both `main.lua` and `deck.lua`.

Restart ETHOS. Check **2026.12-v3** at the top of **Configure widget** and turn **Synthetic preview** off before using live telemetry. [Installation troubleshooting](docs/GasDeck.md#installation)

## Ignition and sorties

A switch reports the ignition command. Verify actual ignition power separately. Green **ON**, red **OFF** and neutral **--** show the selected source's status. GasDeck never controls the aircraft.

![Ignition OFF and TX voltage](docs/images/gasdeck-ignition-off.png)

Enable **Flight log → Enable log** and select throttle and ignition sources. With the default settings a flight counts after 60 seconds including 5 seconds above 50% throttle. Ignition OFF ends the session. Unknown ignition pauses it. Loss of both RX feeds for the configured delay can also end a flight.

Open **Flight log → Diagnostics** from the widget menu to see what is delaying a count. **RTN** returns to the dashboard. A qualified log stays available until the next flight qualifies, a model switch or a restart. The per-model count is saved. [Flight settings and navigation](docs/Configuration.md#home-menu-and-navigation)

## Safety and compatibility

Keep native alarms, failsafe, pre-flight checks and physical ignition safety
enabled. Check sources and settings on your own model when using other radio
or firmware combinations.

## License

GasDeck is available under [MIT](LICENSE). The example artwork has separate
terms described in [NOTICE](NOTICE.md).

## Deck family

| App | Best suited to | Main instruments |
| --- | --- | --- |
| [VoltDeck](https://github.com/bliatun-code/VoltDeck) | Electric powered models | Flight-pack capacity, current, electrical power and motor telemetry. |
| [GasDeck](https://github.com/bliatun-code/GasDeck) | Gasoline powered models | Receiver batteries, engine RPM, temperatures and fuel. |
| [SoarDeck](https://github.com/bliatun-code/SoarDeck) | Sailplanes and motor gliders | Altitude, vario, history and motor-battery capacity when applicable. |

Each project has its own repository, illustrated guides and releases.
