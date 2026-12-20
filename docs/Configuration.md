# GasDeck illustrated configuration guide

[Display gallery: Deck and Digital with/without a picture, settings and telemetry sources](Display-gallery.md)

[Home](../README.md) | [Norsk](Konfigurasjon-norsk.md) | [Installation](GasDeck.md)

Back up the SD card and your ETHOS models together, including all files in `/scripts/`. Keep your configured widget. Read [upgrading and rollback](GasDeck.md#upgrading-and-rollback) before installing.

1. Install [GasDeck-2026.12-v2.zip](https://github.com/bliatun-code/GasDeck/releases/download/gasdeck-2026.12-v2/GasDeck-2026.12-v2.zip) in **FrSky Suite → Lua library → Install Lua Scripts**. For [manual installation](GasDeck.md#installation), copy all six extracted files to `/scripts/GasDeck/`.
2. Restart ETHOS. Select GasDeck in a full-screen area and open **Configure widget**. Check for **2026.12-v2** at the top. Suite displays **26.12.2**.
3. Turn **Synthetic preview** off for live telemetry. **Full screen required** means the widget needs the entire LCD. If screen dimensions are unavailable, GasDeck retries automatically.

The [screenshots](images/README.md) come from the X20RS-EU simulator running ETHOS 26.2.1. The examples show a model partway through setup. **Sensor setup** works with **Advanced settings** off. The detailed settings below show the extra fields available when it is on. Some sources are still blank. The readings and flight history are illustrative.

The tables give example assignments for a TD SR18 and an AES II. Select sources by function and unit on your own radio. Names can differ from those on the screens. See [Home menu and navigation](#home-menu-and-navigation).

<table>
<tr>
<td><img src="images/native-gasdeck-widget-menu.png" alt="GasDeck widget menu"><br><b>Widget menu</b></td>
<td><img src="images/native-gasdeck-engine-count.png" alt="GasDeck Appearance"><br><b>Appearance</b></td>
</tr>
</table>

## Advanced settings

**Configure widget** opens with the everyday settings. Turn on **Advanced settings** at the top and reopen Configure to show tuning fields such as thresholds, delays, scales, input units and alert sounds. Hidden fields keep their values and continue to work. The switch returns to OFF after a restart. Fields marked **(Advanced settings)** below appear only when it is on.

## Sensor setup

Discover the model's sensors in **ETHOS → Telemetry**, then open **Configure widget → Sensor setup**. The summary reports missing, offline, stale or incompatible readings for active fields. With ETHOS 1.6.8 use the ordinary source fields instead.

- **Suggest sensors** helps fill empty fields. Check the name and unit of each match. Available links stay in place, even when temporarily offline. A missing link requires an explicit replacement. **Apply... → Use suggestions** can also propose Voltage estimate for packs without individual consumption or Integrate flow for a newly selected flow sensor.
- **Remap sensors** is for changing existing links, including after a new ETHOS discovery. It keeps the battery and tank methods. Review each row, even when the count says **0 suggested**. Pick a sensor, **Keep** the existing choice or select **Remove link**. Swap two assignments in the same operation. Choose **Apply...**, check the counts and confirm with **Apply changes**.
- **Cancel** leaves saved settings untouched. **Clear** discards the draft. After applying, check the readings and verify switches, throttle and individual RX current and mAh fields manually. Changing a battery source starts a fresh check. Changing the integrated flow source requires a new fuel reference.

![Review existing links with Remap sensors](images/sensor-remap.png)

**Restoring missing sources.** With one GasDeck widget on the model, GasDeck saves a separate copy of source selections. If the widget opens with an empty source block and a matching copy, use **Source backup → Review... → Restore** before editing. Only verified matches return. Check every field and set unmatched sources manually. This restores links only. Use Remap sensors to change links that are still present.

<table>
<tr><td><img src="images/sensor-setup-menu.png" alt="GasDeck configuration and version"><br><b>Open Sensor setup</b></td><td><img src="images/sensor-setup-scan.png" alt="Six suggested links and four fields to review"><br><b>Find suitable sensors</b></td></tr>
<tr><td><img src="images/sensor-setup-choices.png" alt="RF 1 source options for RSSI and VFR at 2.4 GHz and 900 MHz"><br><b>Choose between alternatives</b></td><td><img src="images/sensor-setup-confirm.png" alt="Confirmation for eight sensor links"><br><b>Confirm before saving</b></td></tr>
</table>

In this example, **Suggest sensors** proposes six links and asks you to choose sources for four more fields. The RF list offers both RSSI and VFR. Selecting two additional sources brings the confirmation to eight links. Check any remaining fields manually. The counts depend on the sensors ETHOS has discovered.

## 1. Appearance

<table>
<tr>
<td><img src="images/native-gasdeck-style-choices.png" alt="Display style: Deck / Digital"><br><b>Display style</b></td>
<td><img src="images/native-gasdeck-image-choices.png" alt="Image source: Selected model / Image file / Hidden"><br><b>Image source</b></td>
</tr>
</table>

**Deck** groups fuel, reserve and flow beside separate RX bars, with engine readings below. **Digital** puts the engine instruments above the fuel and battery panels. Both styles retain the same sources and calculations. **Image source** offers Selected model, Image file and Hidden. Only Hidden gives the picture area to the instruments. Inactive fields keep their settings.

Enter your engine's **Engine brand**, **Displacement** and **Engine count**.
The example has one 120 cc twin-cylinder engine. Set **Displacement = 120 cc** and **Engine count = 1**.
Keep **Image source = Selected model** to use the active ETHOS model's picture.
Leave **Font file** (Advanced settings) blank for the radio's built-in fonts.

## 2. RX battery 1, then RX battery 2

For each connected pack, fill in **Chemistry**, **Cells** and **Capacity**. New setups leave all three blank. **SET PACK** means details are missing. New RX batteries default to Voltage estimate. Existing models keep their choices.

| Field | RX battery 1 | RX battery 2 |
| --- | --- | --- |
| Remaining from | Voltage estimate | Voltage estimate |
| Voltage source | RxBatt1 — V | RxBatt2 — V |

The screens show two 2S LiPo packs rated at 2500 mAh each. Assign a separate **Voltage source** to each one. Voltage estimate uses voltage, chemistry and cell count. It is approximate, especially with LiFe. Check for the EST or VOLT ESTIMATE label. Use the combined RxCurrent in RX / ignition.

![RX battery 1 with Voltage estimate](images/gasdeck-setup-rx1.png)

![RX battery 2 with Voltage estimate](images/gasdeck-setup-rx2.png)

### Smart Fuel

Choose **Remaining from → Smart Fuel** for a LiPo with its own direct pack voltage, current (A) and consumed charge (mAh). Assign the three telemetry sources in **RX battery 1** or **RX battery 2**. A regulated BEC output hides the pack voltage. Shared readings belong in RX TOTAL. If you have only shared current and consumption, keep **Voltage estimate** for both packs.

1. Enter the correct pack details. Verify **Ignition status** reads OFF. Keep the load low and the whole pack voltage within a 0.2 V range for 10 seconds. **CHECKING PACK** counts down. For a 3300 mAh pack the idle limit is 0.495 A.
2. GasDeck compares the resting voltage estimate with capacity minus recorded consumption, then uses the lower estimate. A 3300 mAh pack at 60% with 100 mAh already on the meter starts at 1980 mAh. When the meter reaches 200 mAh, 1880 mAh remain.
3. With a measured **0 mAh** at connection, the start warnings below apply regardless of the difference. Missing data never counts as zero.

| If the meter already shows consumption | Result after a stable check |
| --- | --- |
| Difference up to 10 percentage points | Automatic estimate. |
| Over 10 through 20 points | **SMART REVIEW**. Check the pack and meter. Open its **Accept** action and confirm the proposed estimate if correct. |
| Over 20 points on a fresh start | Automatic lower estimate with the same start warnings as a zero start. Check the source assignments. A falling counter has separate protection. |

| Rounded starting charge | Default indication and action |
| --- | --- |
| 70% or more | Green, no start tone. |
| 50% to 69% | Yellow **ACCEPT PACK**. One beep about every 5 s. Choose **Accept RX1 battery...** or **Accept RX2 battery...**, then **Confirm** with ignition OFF and low current. The indicator turns green and that pack's start beep stops. Charge stays unchanged. |
| Below 50% | Red **LOW START**. Double beep about every 5 s. You cannot silence it by accepting the battery. |

![Smart Fuel with RX1 at a yellow 60% start](images/smart-fuel-start.png)

Under **Alerts** in Advanced settings, **Smart warning** (70%) and **Smart critical** (50%) apply to both packs. Each yellow pack needs its own confirmation. Red takes priority. Acceptance expires on a new check and is blocked if charge has fallen below critical. Normal consumption through the warning threshold does not trigger a new start alarm. The ordinary RX reserve alert is separate.

#### When readings disappear

- With valid pack voltage, a missing current or mAh reading hides capacity. When measurements return and the counter continues forward, the original estimate resumes, including the increase in recorded consumption. A short loss of all three readings can also resume.
- GasDeck checks the pack again after 10 s without voltage, a restart or a change of battery source or method. With ignition ON, the new check waits. A delayed meter reset to zero after a recognized disconnect can qualify once within three seconds of complete idle readings.
- If the counter goes backwards without a recognized disconnect, **COUNTER RESET** requires review. A difference above 20 points gives **SMART BLOCKED** and prevents acceptance. On the ground, check the mAh source and the battery. Disconnect the pack, wait at least 10 s from **NO VOLTAGE**, then reconnect with ignition OFF. Allow a fresh idle check. GasDeck cannot detect every battery swap if telemetry never drops.

## 3. RX / ignition

| Field | Select |
| --- | --- |
| RX total current | RxCurrent — A |
| RX total consumed | Your calculated Consumption sensor, for example RxConsumption — mAh |
| Ignition status | Your ignition switch, channel or actual status source |
| Ignition ON above (Advanced settings) | Usually 0; verify that both ON and OFF display correctly |
| TX voltage | Your transmitter battery source, or leave blank for the built-in source |

**RxConsumption** is an example name for a calculated sensor. It measures the combined RX consumption. Each battery needs its own counter for individual mAh readings.

### If consumed mAh is missing

1. Open **Model > Telemetry**, discover **RxCurrent** and check that it reports **A**.
2. Choose **Create calculated sensor > Consumption**. If there is a **Sensors**
   tab, first open its **+** menu.
3. Set **Source = RxCurrent**, **Unit = mAh**, a suitable **Range** and a useful name.
4. Enable **Persistent** and leave the automatic **Reset** source unset.
5. After fully charging both packs covered by this counter, use **Reset** in the
   calculated sensor's edit screen.
6. Select that calculated sensor in GasDeck's **RX total consumed**.

Do not reset RX consumption on ignition changes or RF loss. Persistent retains the
reading across radio restarts; it cannot recover consumption while current data
was missing. See [ETHOS Consumption sensors](https://ethos-doc.frsky-rc.com/model-setup/telemetry/#consumption-sensor).

![RX / ignition source fields](images/gasdeck-setup-rx-total.png)

## 4. AES engine sensors

| Field | Select |
| --- | --- |
| RPM displays | 1 |
| Temp displays | 2 |
| RPM 1 source | AES RPM 1 — r/m (rpm), sometimes named AESRPM1 |
| Temp 1 source | First probe, for example AES temp. 5 — °C |
| Temp 2 source | Second probe on a separate temperature input — °C |
| Temperature unit | Celsius, or Fahrenheit if preferred |

**Temp 1** is the first display slot. Its sensor can be on any temperature input. Check that each reading follows the intended probe.
Turn on **Advanced settings** and reopen Configure. Choose **RPM scale max** and **RPM red zone**. For a cylinder and exhaust pipe, set **Temp displays** to 2 and select the two sources. Give **Temp 1 warning** and **Temp 1 critical** their own values, then do the same for Temp 2. Each of the four slots keeps its limits when hidden. Earlier shared limits apply to all slots until edited.

Enter warning (30–300 °C) and critical (31–350 °C) values in Celsius even if you display Fahrenheit. The colors in Deck, Digital and Flight log use the matching probe's limits. These settings do not add a sound alarm.

![One RPM and two temperature displays](images/gasdeck-setup-engine.png)

![Temperature sources and separate limits for each probe](images/gasdeck-setup-temperature.png)

## 5. Fuel / flowmeter

New setups use Integrate flow with 500 ml tank capacity, 500 ml loaded and a 20% reserve. The example uses a 1000 ml tank. Enter your own tank size and the amount actually loaded.

| Field | Select or enter |
| --- | --- |
| Tank value from | Integrate flow |
| Tank capacity | Actual tank volume in ml |
| Refill amount | Fuel in the tank after filling; for full tank, use Tank capacity |
| Flow source | AES flow — ml/min |
| Flow input units (Advanced settings) | Auto when the sensor reports ml/min (ETHOS may label it ml/m) |
| Flow calibration (Advanced settings) | 100% initially; adjust after checking measured consumption |
| Reserve / warning | Your chosen reserve, for example 20% |

Use **AES flow**, the current flow rate. **AES avg. flow** and **AES max flow** are
different readings and should not drive integration.
**Fuel used source**, **Remaining source** and **Volume input units** (Advanced settings) are inactive
for **Integrate flow**.

![Integrate flow with a 1000 ml tank](images/gasdeck-setup-fuel.png)

### Refuel and data gaps

Set **Refill amount** to the total fuel actually in the tank after filling. Exit Synthetic preview and choose **Refuel... → Confirm** in the Home menu or fuel settings. With the model off, GasDeck records the confirmation and waits for a valid reading. Any earlier consumption is unknown. A counted, active flight blocks Refuel. Confirming while paused completes the session. This action leaves the sensor's own counter unchanged.

**Flow hold time** in Advanced settings applies only to Integrate flow. Select 0 to 15 seconds. The default is **10 seconds** from the last fresh reading. Zero disables the hold. A valid 0 ml/min reading stops consumption.

![Flow hold time at its default of 10 seconds](images/gasdeck-config-fuel.png)

| During a telemetry gap | What to expect |
| --- | --- |
| **FLOW HOLD** | The timer shows elapsed seconds. GasDeck uses the last calibrated rate and keeps the reserve alert active if enabled. At 60 ml/min with 100% calibration, 3 seconds use 3 ml. Changes in throttle can make this estimate inaccurate. |
| Fresh data within the limit | Calculation continues automatically. The new rate applies going forward. |
| **FLOW GAP** | The last estimate freezes in grey. Remaining fuel is unknown and the reserve alert stops. A live flow reading can return separately. |

![Estimated fuel during a short interruption](images/flow-hold.png)

![Last estimate after the time limit](images/flow-gap.png)

After FLOW GAP, a restart, a model switch or a change of integrated flow source, check the actual amount on the ground with ignition OFF. Set Refill amount and confirm Refuel again. **Flight log** shows the number of holds and the first occurrence. A longer gap takes priority.

## 6. Alerts

**Low fuel alert** follows **Reserve / warning**. **Low RX alert** applies at 30% or less. For Voltage estimate and Smart Fuel also enable **Alert RX estimate** in Advanced settings. This defaults off. The separate Smart Fuel start beeps have their own timing. Set **Repeat interval** for ordinary reserve alerts.

For spoken alerts, select **Audio folder**, **Fuel WAV** and **RX battery WAV** under **Advanced settings**.
No sounds are bundled. Missing or invalid files use a tone.

## 7. RF sources / limits

| Field | Example |
| --- | --- |
| RF displays | 2 |
| RF 1 source | RSSI 2.4G — dB |
| RF 1 profile (Advanced settings) | ACCESS / TD / TW |
| RF 2 source | RSSI 900M — dB |
| RF 2 profile (Advanced settings) | ACCESS / TD / TW |

**RF n profile**, **Log RF n source**, the RSSI scale and RF thresholds are under **Advanced settings**.
Leave **Log RF 1 source / Log RF 2 source** blank to graph the selected RSSI sources.
Alternatively select **VFR 2.4G / VFR 900M** to graph valid-frame rate in **%**.
RSSI signal strength and VFR frame delivery are separate measurements.

![Two RF displays and their source fields](images/gasdeck-setup-rf.png)

![RSSI and VFR thresholds for the first RF channel](images/gasdeck-config-rf.png)

## 8. Flight session

Leave **Enable log** Off if you only want the dashboard.
To count flights, enable it and select **Throttle source**; the **Ignition status**
selected earlier is the flight gate. Check raw throttle endpoints in
**Flight log > Diagnostics** before setting **Throttle low/high (raw)** (Advanced settings).

Default qualification needs 60 seconds and at least 5 seconds above 50% normalized
throttle; these limits are under **Advanced settings**. Set **Airborne gate** only if you have a suitable source.
Blank **Power loss source** uses either valid positive RX voltage.
Valid ignition OFF ends the session and retains a qualified log. The next ON
starts a new qualification; an unqualified start does not add a flight or replace
the last log. Unknown ignition pauses the same session until valid readings return.

![Flight session settings](images/gasdeck-setup-flight.png)

| Action, at the end of Flight session | Result |
| --- | --- |
| Reset live peaks > Reset... | Clears live RPM and temperature maxima, without changing the flight count or recorded log. |
| Reset flight count > Reset... | Opens confirmation for this model's counter. Requires valid ignition OFF and an ended session. |

![Peak and count reset controls](images/gasdeck-setup-flight-end.png)

## 9. Preview and final check

Keep **Synthetic preview** Off for real telemetry.
With the model on, check both battery voltages, combined RX current/consumption,
RPM, temperature, live flow and RF readings. Confirm Refuel after filling and check
that the fuel amount matches **Refill amount** when a valid flow reading is available.

## Reference

### Battery methods and sensor type

| Remaining from | Required value | How it is used |
| --- | --- | --- |
| [Smart Fuel](#smart-fuel) | LiPo, direct pack voltage, dedicated current and mAh | Starting charge estimate minus subsequent consumption |
| Voltage estimate | Individual pack voltage in V; matching chemistry/cells | Approximate charge from voltage |
| Consumed mAh | Individual pack consumption in mAh; matching Capacity | Remaining capacity from that pack's consumption |
| Percent sensor | Individual remaining charge in % | Uses the supplied percentage |

**Voltage source** still displays pack voltage and supports flight power tracking.
A source's name does not change its type or units.

Do not halve combined **RxConsumption** or assign it to both batteries.
Individual consumed-mAh remaining charge stays unknown without its own measurement.
GasDeck does not calculate mAh from its current fields or add individual counters.

An ETHOS calculated **Percent** sensor can provide a normalized **%** source.
If it is derived from voltage, it is still a voltage estimate: verify its empty/full
mapping for the battery and do not treat it as measured capacity. GasDeck cannot
identify how a supplied % sensor was calculated. Editing a raw
voltage source's **Range** alone does not turn its value in V into a valid % reading.
See [ETHOS Percent sensors](https://ethos-doc.frsky-rc.com/model-setup/telemetry/#percent-sensor).

For **Consumed mAh**, check the actual charge and meter after an unexpected counter reset. With preview off and ignition confirmed OFF, choose **Accept RX batteries... → Confirm**. With one Smart Fuel pack the menu names the other battery separately. This leaves sensors, fuel and flight count unchanged.

Ordinary RX colors are green above 40%, yellow at 36–40%, orange at 31–35% and red at 30% or less. Smart Fuel start colors can override these above 30%. Missing readings show dashes.

### Other fuel methods and units

| Tank value from | Source/type | Settings used |
| --- | --- | --- |
| Capacity - consumed | Fuel used source — cumulative ml or L | Tank capacity, Refill amount, Volume input units; confirmed starting counter |
| Integrate flow | Flow source — ml/min, L/min or ml/s | Tank capacity, Refill amount, Flow input units, Flow calibration |
| Remaining volume | Remaining source — sensor-reported remaining ml or L | Tank capacity and Volume input units |
| Remaining percent | Remaining source — sensor-reported remaining % | Tank capacity converts % to displayed ml |

**Flow source / Flow input units** also drive the FLOW display in the other methods.
Flow rate, cumulative consumption and remaining volume are different sensor types.
Auto follows the reported unit; select the correct override if a source is mislabeled.
**Flow calibration** affects only integrated flow.

For **Capacity - consumed**, an offline Refuel is registered and waits for the first
valid counter reading as its new starting point. Earlier consumption cannot be
reconstructed. An unexpected counter decrease makes the estimate unknown.

**AES res. vol.** (ml) and **AES res. pect.** (%) can be selected for the corresponding
remaining method only after the tank capacity and refill/reset behavior are configured
on the AES/ETHOS side. Check those readings against an actual full tank before use.
GasDeck's Refuel does not update that external tank configuration or reset its readings.
Use the reset procedure supported by your AES firmware.
See the [FrSky AES II manual](https://www.flyingtech.co.uk/wp-content/uploads/2024/05/Advanced-Engine-Suite-II-Manual.pdf).

Check flowmeter calibration, fuel compatibility, mounting, air bubbles and range.
Tank reserve segments and the remaining amount at/below reserve are red;
normal fuel uses the accent color.

### Layout, image and alert options

RPM and temperature display counts are independent, from 0 to 4 each. More display
slots do not create sensors. RPM calibration belongs in the sensor/AES/ETHOS.
MAX is the observed peak. Temperature warning/critical values are entered in °C,
also when the displayed unit is Fahrenheit.

Background can follow **Radio theme**, be **Black** or use **Custom** colors.

Choose **Background → Custom** and set **Background color**. Pick a color that keeps green, yellow and red readings easy to see. In Deck, limit markers switch between light and dark. Each RX battery has its own horizontal bar.

![Tank at 76% with a reserve line at 20% and separate RPM and cylinder temperature markers](images/gasdeck-custom-markers.png)

The black line on the fuel gauge marks the 20% reserve. The three lines below it mark the RPM red zone and the two cylinder warnings, both set to 150 °C in this example.

A golden accent is the normal palette. The model image can be a BMP from
FrSky Suite's Image manager or an RGB/RGBA 8-bit PNG, with at most 160,000 pixels.
In Image manager, set **Output size** to **480 × 320** or **480 × 272**; the
800 × 480 that may be marked Recommended is too large. See [image and font setup](GasDeck.md#model-image-and-fonts).

WAV files should be PCM, 32 kHz, mono, 16-bit. Repeat interval is 1–600 seconds;
alerts wait for the current sound to finish. Preview plays no alerts.

### RF profiles

| Profile | RSSI warning / critical | VFR early / low |
| --- | --- | --- |
| ACCESS / TD / TW | 35 / 32 dB | 95 / 50% |
| ACCST | 45 / 42 dB | 95 / 50% |
| Custom | Your dB limits | Your % limits |

RSSI scale defaults to 0–100 dB and sets the display range, not a radio alarm.
Unknown RF values are neutral. Choose only sources your receiver actually reports;
antenna count does not establish the number of readings. Keep native radio alerts.

### Flight completion, diagnostics and storage

Valid ignition OFF ends the current session, even while receiver batteries stay
connected. A qualified log is retained once; the next ignition ON starts a new
qualification. Unknown ignition pauses rather than ends it. Use Refuel after
actually filling the tank.

Power loss delay defaults to 10 seconds (3–120, Advanced settings). One missing RX feed does not finish
the session while the other remains valid. Extended RF loss may resemble power loss.
Optional **Auto-open log** opens a qualified log after **Extra log delay** (Advanced settings, default
5 seconds) following ignition OFF. If power loss ends the session instead, it waits
**Power loss delay** plus that extra delay. Ignition ON, returning power after a
power-loss completion or manual view/settings changes cancel it. Refuel does not
open the log automatically.

Only a qualified flight replaces the retained log. Flight time counts qualifying
intervals; RF history includes pauses. **Flight time from** can select an ETHOS timer.
Bench running can qualify; disable logging during bench work when appropriate.

**Flight log > Diagnostics** shows throttle, ignition, airborne/power gates and the blocking
reason. **Configure widget > Flight session > Reset live peaks** clears maxima
without changing the count or recorded log.
**Reset flight count** is per model; finish the session with valid OFF first.
The widget shows ignition status and never switches ignition or throttle.

Settings and count are saved per model; detailed logs and graphs clear on radio restart or model switch.
Back up the SD card and model together, and check sources if you copy a model.

### Home menu and navigation

Short-press to open **Home**. The battery actions depend on the selected methods.

| Menu action | Result |
| --- | --- |
| Flight log / Dashboard | Switches between dashboard and flight log. |
| Refuel... | Confirms the loaded fuel amount for a widget-managed estimate. |
| Accept RX batteries... or Accept RX1 / RX2 battery... | Check a counter or accept a yellow Smart Fuel start for the indicated pack. |
| Configure widget | Opens the setup groups above, including Reset live peaks in Flight session. |
| Configure screens | Opens ETHOS's screen configuration. |

Choose **Flight log**, then use **Diagnostics** at the bottom right. It is available
even with no recorded flight. Turn the wheel right to select the button and
short-press to open; turn left to clear its selection. Touch opens it directly.

![Flight log with RPM, temperatures and two VFR graphs](images/gasdeck-flight-log.png)

In this example the engine used 240 ml in 7 minutes and 17 seconds. **FLOW HOLD x1 @05:38** records one short interruption, 5 minutes and 38 seconds into the flight.

![Diagnostics button in an empty flight log](images/gasdeck-flight-log-empty.png)

![Flight diagnostics and qualification status](images/gasdeck-diagnostics.png)

With Flight log or Diagnostics selected, **RTN** returns to Dashboard. If a menu or
dialog is open, close it with RTN first. Another RTN on Dashboard follows ETHOS's
normal navigation and can deselect the widget. Long-press still opens ETHOS's
Reset flight / Reset telemetry / Reset timers menu.

While either Home menu is open, the background stays still for up to **30 seconds**.
It updates when the menu closes or the limit expires. Telemetry, alerts and flight
logging continue throughout.

### Troubleshooting

| Symptom | Check |
| --- | --- |
| Widget missing | scripts/GasDeck/main.lua, restart ETHOS and review Lua errors in Info |
| Empty RX meter | Selected method/source, chemistry/cells or Capacity, preview Off |
| Fuel unknown after offline Refuel | Confirmation is registered; switch on the model and wait for a valid selected fuel reading |
| FLOW GAP | Check the actual amount on the ground and confirm Refuel. See [data gaps](#refuel-and-data-gaps). |
| No counted flight | Enable log, ignition, throttle endpoints and qualification gates; diagnostics |
| Ignition OFF does not complete the flight | Check that the selected ignition source reports valid OFF; unknown status only pauses |
| No image | Model path; BMP from Suite Image manager or RGB/RGBA 8-bit PNG |
| "Max 160k pixels; try 290x191" | The picture is too large. In Suite Image manager, set Output size to 480 × 320 or 480 × 272, not 800 × 480 |

[Installation](GasDeck.md) | [Home](../README.md)
