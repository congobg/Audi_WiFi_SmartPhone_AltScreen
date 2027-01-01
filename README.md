[![Release](https://img.shields.io/github/v/release/congobg/Audi_WiFi_SmartPhone_AltScreen?label=release&color=blue&cacheSeconds=3600)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/congobg/Audi_WiFi_SmartPhone_AltScreen/total?label=downloads&color=brightgreen)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases)
![Audi](https://img.shields.io/badge/Audi-Q2%20%7C%20A3%20%7C%20A4%20%7C%20A5%20%7C%20Q5%20%7C%20Q7-BB0A30?logo=audi&logoColor=white)
![Head unit](https://img.shields.io/badge/head%20unit-MHI2%20%7C%20MHI2Q%20%7C%20MHS2-blue)
![CarPlay](https://img.shields.io/badge/Apple-CarPlay-black?logo=apple&logoColor=white)
![Android Auto](https://img.shields.io/badge/Android-Auto-3DDC84?logo=androidauto&logoColor=white)
[![Telegram](https://img.shields.io/badge/Telegram-dr__dashboard-26A5E4?logo=telegram&logoColor=white)](https://t.me/dr_dashboard)
[![PayPal](https://img.shields.io/badge/PayPal-Donate-00457C?logo=paypal&logoColor=white)](https://www.paypal.com/donate?hosted_button_id=C4FQMGSD4WMNY)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-congobgk-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/congobgk)

# Audi_WiFi_SmartPhone_AltScreen

### ⚠️ Warning
**If you have installed any other mod on this head unit and you are not sure it was fully uninstalled, do not install this one.**
Mods that touch the same files (boot hooks, `lsd.sh`, the display manager, the Wi-Fi driver) can conflict and leave the unit in a bad state.
Remove the other mod completely first, or leave this one alone.

**Project smartphone screens (CarPlay / Android Auto) over Wi‑Fi onto the Audi virtual cockpit — an "altscreen" with touch input and handwriting recognition.**

MHI2Q (QualComm) MHI2 (nVidia) MHS2 (nVidia) QNX 6.5. Released: [v5.9](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/tag/5.9), 28.12.2026

A hook pack for the stock **MHI2Q** (QualComm), **MHI2** (nVidia) and **MHS2** (nVidia) head units in Audi vehicles that extends the factory CarPlay / Android Auto stack with wireless projection, a second display rendered on the virtual cockpit, route guidance on the VC and HUD, MMI touchpad control of the phone screen, and handwriting on the phone keyboard.

Nothing is written to flash at boot. Files live in `/mnt/ota`, and `Smartphone.sh` links them over the stock paths at every start (`ln -sP`, RAM only). A reboot with the mod switched off is a stock head unit again.

## Intended use and support
 
This repository is for **enthusiasts** and for people who want to bring the infotainment of an older car up to date. It is shared in that spirit.
 
It is **not** meant for resellers or for anyone selling installations or the files. Resellers get **no support**, and bug reports from them are closed immediately once identified.

### ⚠️ Before installing: start from stock software

If other AltScreen, Wi-Fi or similar modules were installed on your unit before, **please reinstall the original MMI software first** and only then install this mod.

Leftovers from earlier mods cause many of the problems people report. Unfortunately I don't have the time to track down every one of them.

All my testing is done on **completely stock software**:
- no patches on the MMI
- FEC activated with BB06, so the RCC isn't patched either

Starting from a clean, stock install is the best way to make sure the mod works as expected. It also lets me reproduce and fix any real bugs you report.

Thank you for understanding! 🙏

## 📖 Documentation

- **[Installation](docs/INSTALL.md)**: which pack fits your unit, the SD card layout, and the install from the HMI or by hand over telnet.
- **[Settings](docs/SETTINGS_v5.9.md)**: every page of the Addons menu, with values and what each one does. For 5.8.2 and older: [Settings](docs/SETTINGS.md).
- **[Connect for the first time](docs/FIRST_CONNECTION.md)**: basic instructions what to do after you installed this mod.
- **[AirPlay and YouTube](docs/AIRPLAY_YOUTUBE.md)**: how to use them, controls and limits.
- **[VC area tuner](docs/VC_AREA_TOOL.md)**: move the phone's turn card and arrival time on the virtual cockpit, on your computer.
- **[Cluster editor (Expert mode)](docs/EXPERT_MODE.md)**: the same on the MMI itself.
- **[Cluster config files](docs/cluster_cfg.md)**: every key of `cp_cluster.cfg` and `aa_cluster720.cfg`.
- **[Logging](docs/LOGGING_v5.9.md)**: how to collect logs and send them with a bug report. For 5.8.2 and older: [Logging](docs/LOGGING.md).
- **[Changelog](docs/ChangeLog.md)**: history of the most significant changes.

## 📦 Source
 
The source code is not published. The reason is simple: too many resellers take community work and give nothing back to the community. I hope you understand. At later stage i could open it to people that are interested to support and have proven record. 
 
The published packs have **no limitations** in their functions: everything described here works as released, with no licence checks, time limits or locked features.
 
Don't take my word for the packs being clean. They are yours to inspect, and today AI-assisted analysis is good enough to check them for callbacks or backdoors. I encourage you to do it.
 
---

## 🆕 New in 5.9

**[Download 5.9](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/tag/5.9)**, released 28.12.2026. The MHS2 packs (2035 and 1622) are not part of this release; 5.8.2 is the latest for them.

- **One Addons menu** with a page for each part, under Settings and in the Connection manager
- **Wireless status**: the MMI says why a phone does not connect, and what to do
- **AirPlay** (experimental): the iPhone's screen on the MMI. It might have issues during calls
- **YouTube** (experimental): its own app on the MMI, no phone needed. It needs internet, a lot of it
- **Android Auto on the virtual cockpit**: turn card position, no double turn card, lane guidance, tuning over USB too
- **CarPlay on the virtual cockpit**: the car icon stays in the middle with the turn card at a side
- **VC area tuner**: place the turn card and arrival time for your car
- **Cluster editor (Expert mode)**: edit the virtual cockpit areas on the MMI itself, then share the results
- **Modules**: switch off the parts you do not need
- Many fixes for connection, sound and calls, among them the missing sound with iOS 18
- **More head units**: A3 8V trains 5153 and 5169 (pack 5089), and US train 3345 (pack 3347)
- **US install cards** fixed for the US region

Problems with AirPlay and YouTube: feel free to report them, but they go to the backlog for next year.

**Not in this release:** the MHS2 packs, the Color FIS fixes for MHS2, a build for AU57x (A6 / A7), and a build for the TT. I have no TT cluster to test with, so **TT testers are needed**.

Everything in the [Changelog](docs/ChangeLog.md).

![Addons in the MMI settings](Pictures/Settings_Addons.png)

![Addons, Cluster page](Pictures/Settings_Addons_Cluster.png)

![Addons, Wireless page](Pictures/Settings_Addons_Wireless.png)

![Three examples of the Wireless status text, put together in one picture](Pictures/Settings_Addons_Wireless_Status.png)

### VC area tuner

![VC area tuner](Pictures/VC_area_tool.png)

Choose your unit, phone and navigation app, drag the blue area and save the lines on an SD card. In the car, **Addons → Cluster → Load cluster test files** takes them.

**[Open the VC area tuner](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/)** · [How to use it](docs/VC_AREA_TOOL.md)

### Cluster editor (Expert mode)

![Expert mode on the MMI](Pictures/Expert_Mode.png)

The same without a computer, in **Addons → Cluster → Cluster editor (Expert mode)**: move the area on the MMI, see where the turn card, the arrival time and the car icon go, and save. **Copy to SD** puts your values on a card, so you can [share them](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/issues). [How it works](docs/EXPERT_MODE.md)

### AirPlay

![Main menu with AirPlay](Pictures/AirPlay_Main_Menu.png)

![Picking the car under Screen Mirroring on the iPhone](Pictures/AirPlay_Start.gif)

Pick the car under Screen Mirroring, and the iPhone's screen is on the MMI. For use while parked: [how to use it](docs/AIRPLAY_YOUTUBE.md).

## Screenshots

### Smartphone settings in 5.8.2 — Connection manager → Options

![CarPlay available](Pictures/CP_AVAILABLE.png)

CarPlay available

![Android Auto available](Pictures/AA_AVAILABLE.png)

Android Auto available

![Both available](Pictures/BOTH_AVAILABLE.png)

Both available

### Companion settings

![WLAN on](Pictures/WLAN_ON.png)

WLAN on

![Set default phone](Pictures/SET_DEFAULT.png)

Set default phone

### Smartphone entry under Settings in 5.8.2 (MENU → right function key)

![Settings entry 1](Pictures/ScreenShot_20140901_000631_ETC_DESKTOP_WITH_HISTORY_MAI_prOn.png)

Settings list — the Smartphone row

![Settings entry 2](Pictures/ScreenShot_20140901_000739_ETC_DESKTOP_WITH_HISTORY_MAI_prOn.png)

Opened from Settings

## Support for Color FIS
Added support for A4/A5/Q5 color fis

![Color FIS](Pictures/Color_FIS.jpg)
---

## Main functions

| Feature | What the user gets |
| --- | --- |
| **Wireless CarPlay** | The iPhone starts CarPlay over Bluetooth, then runs it over the car's Wi‑Fi — with the unit's Apple MFi chip or a software MFi identity (Apple can block that anytime). |
| **Wireless Android Auto** | The Android phone starts Android Auto over Bluetooth, then runs it over the car's Wi‑Fi. |
| **Cluster map (AltScreen)** | The phone's map projected onto the virtual cockpit — CarPlay and Android Auto, USB and wireless. |
| **AA cluster at 720p over Wi‑Fi** | Android Auto map on the VC also over Wi‑Fi (1280×720). |
| **Route guidance (RGI) on VC & HUD** | The phone navigation's next turn on the virtual cockpit and the head‑up display — arrow box, distance, street name. |
| **VC extras** | Cover art, phone tab (incoming / outgoing calls, contacts), vehicle data to the iPhone, low‑fuel offer held back while CarPlay is guiding. |
| **Settings menu** | 5.9: **Addons**, under Settings → MMI settings and under Connection manager → Options, a page for each part. 5.8.2: one Smartphone page in the same two places. 26 languages. |
| **Turn card position** | Where the phone's own turn card and arrival time sit on the cluster: Left / Centre / Right with CarPlay, Right / Centre with Android Auto (5.9). |
| **Wireless status** (5.9) | The MMI says why a phone does not connect wirelessly, and what to do. |
| **AirPlay** (5.9, experimental) | The iPhone's screen on the MMI. For use while parked. |
| **YouTube** (5.9, experimental) | YouTube's TV app on the MMI, over Wi‑Fi or the car's SIM. Uses a lot of data. For use while parked. |
| **Modules** (5.9) | Whole parts of the mod can be switched off. |
| **Wi‑Fi / USB icons** | Each phone row in the Connection manager shows how it is connected. |
| **No "phone left in car" reminder** for wireless phones | Reminder kept only for USB phones. |
| **Keep Wi‑Fi when plugged in** | Choice: move to USB, or stay on Wi‑Fi. |
| **Phone choice** | Saved default phone starts by itself; others are listed and start when picked. |
| **Guards** | CarPlay restored after the rear camera, audio restored after an outage. |

## Additional functions

### ✍️ Handwriting on the MMI touchpad

Menu row (off by default). While CarPlay's keyboard is open, the MMI touchpad becomes a handwriting pad — the MMI's own recognizer. The strokes are drawn as **ink** on the phone screen (white, dark rim, in a square in the middle). A letter's ink fades when it is typed; a scribble fades after \~2 s. A **knob flick** shows the cursor ring for direct key selection (knob press / double tap types the key under it); the next flick returns to handwriting. Available for CarPlay; Android Auto handwriting on the backlog.

### 👆 Touch cursor over CarPlay and Android Auto

![CarPlay](Pictures/eink_Shadowq.gif)![AAuto](Pictures/aauto_touch.gif)

Touchpad mode **Cursor**: a ring on the phone screen follows one finger on the MMI touchpad (LuKa's look and speeds). The knob press clicks under it, two fingers drag (lists, map). The ring fades after \~4 s; knob turn / BACK / console keys hide it. Speed: **Very slow / Slow / Normal / Fast**.

- **CarPlay**: the ring is composited onto the projection; clicks are sent as touchscreen events.
- **Android Auto**: a session started in Cursor mode offers AA a touchscreen (1024×480) alongside the touchpad; the ring is drawn by a dedicated ring program (`cursor_ring`) in its own process and the knob press taps AA where the ring is.
- **D-pad** mode (default): one finger on the pad moves the CarPlay/AA focus (left/right like the knob, up/down between rows).
- **Double tap to click** (optional): a quick double tap on the pad clicks at the ring.

### 🕹️ Console keys

A short press of MENU / NAV / MEDIA / TEL / RADIO opens a chosen CarPlay/AA destination (Off / CarPlay Home / Maps / Now Playing / Phone). "Hold key for car function" keeps the stock function on a long press. MENU is remapped only on the CarPlay/AA screen.

### ↪️ Turn preview

"Always the next turn" / "Straight arrow while the turn is far" / "Box closed until near"; when "near" starts (Early / Medium / Late).

### 📐 VC area tuner (5.9)

A page for your computer that shows the virtual cockpit with the phone's turn card, arrival time and car icon. Drag the area and get the lines for `cp_cluster.cfg` (CarPlay) or `aa_cluster720.cfg` (Android Auto). Load them from an SD card in **Addons → Cluster**. [Open the tuner](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/) · [How to use it](docs/VC_AREA_TOOL.md)

### 💾 Logging page & Copy logs to SD

A Logging page exposes debug markers as checkboxes. "Copy logs to SD card" copies every log, `sloginfo`, system logs and cores to `<card>/Smartphone_logs/<date>/`. It also brings the saved logs of the last drives.

---

## ✅ Supported head units (trains)

The links load the 5.9 packs, except where a row says 5.8.2. Checksums are on the [release page](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/tag/5.9).

| Pack | Train | Platform | Status |
| --- | --- | --- | --- |
| **[3638 (A4/A5/Q5/Q7)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/3638.zip)** | MHI2Q_ER_AUG22_P3638 | Harman/QualComm (`mhi2q`) | Main QC test car; wireless CarPlay/AA, cluster map, RGI, menu, Handwrite recognition, RVC teardown fix, Satellite map overlay fix — confirmed in car |
| **[5092 (A4/A5/Q5/Q7)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/5092.zip)** | MHI2Q_ER_AUG22_P5092 | Harman/QualComm (`mhi2q`) |  Full feature set confirmed in car |
| **[3346 (A4/A5/Q5/Q7)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/3346.zip)** | MHI2_ER_AUG22_K3346 | Harman/nVidia (`mhi2`) | Full feature set confirmed in car |
| **[5088 (Q2)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/5088.zip)** | MHI2_ER_AU276_P5088 | Harman/nVidia (`mhi2`) | Q2; full feature set in car |
| **[5089 (A3)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/5089.zip)** | MHI2_ER_AU37x_P5089<br>MHI2_ER_AU37x_?5153<br>MHI2_ER_AU37x_?5169 | Harman/nVidia (`mhi2`) | A3 8V; full feature set in car on the 5089. The 5153 and 5169 have the same unit software, not tested in car yet |
| **[4203 (A3)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/4203.zip)** | MHI2_ER_AU37x_P4203 | Harman/nVidia (`mhi2`) | Older A3 8V build, same Java layer |
| **[2035 MHS2 (A4/A5/Q5), 5.8.2](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.8.2/2035.zip)** | MHS2_ER_AU_P2035 | Delphi/nVidia | Wireless CarPlay, wireless Android Auto, console keys. No cluster map yet (see Roadmap). WiFi is not as stable as MHI2. Maybe if external antenna is added same way as on MH2p the situation will improve. **SD install** added, [manual install here](Release/Manual_Install/2035.zip?raw=true). |

## 🚧 Experimental support head units (trains)
| Pack | Train | Platform | Status |
| --- | --- | --- | --- |
| **[3347 (A4/A5/Q5/Q7)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/3347.zip)** | MHI2_US_AUG22_K3347<br>MHI2_US_AUG22_?3345 | Harman/nVidia (`mhi2`) | 3347: tested by at least one user. 3345: not tested in car yet |
| **[5087 (A4/A5/Q5/Q7)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/5087.zip)** | MHI2Q_US_AUG22_P5087 | Harman/QualComm (`mhi2q`) | Not tested in car, only build tests |
| **[5107 (A3)](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.9/5107.zip)** | MHI2_US_AU37x_P5107 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |
| **[1622 (MHS2 CN), 5.8.2](Experimental/1622.zip?raw=true)** | MHS2_CN_AU_K1622 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |

**Uninstaller** -> [Here](Release/SD_UNINSTALL.zip?raw=true)

**Remove over diag**
After that the only leftover is the `lsd.sh` (HMI start), `servicemgrmibhigh` (service manager) and `libdm_modMain.so` (display manager)
Using the uninstall SD will remove them too.

![Diag removal](Pictures/format_ota_flow_70.gif)

## 🔮 Roadmap

- **AltScreen over MOST to the semi virtual cockpit (MHS2 P2035)** — the MHS2 has a semi VC fed over the MOST bus rather than a full virtual cockpit, so the cluster map has to be carried to the instrument cluster over MOST. Planned, not started.
- **MHS2 Color FIS** fixes
- **AU57x** (A6 / A7) build
- **AirPlay and YouTube**: reported problems, for example calls during AirPlay (next year)
- **Other systems support** - MIB3 is next
- **HWR** support for Andorid Auto
- **TT** build: I have no TT cluster to test with, so **testers are needed**
- Hide apple keyboard while HRW is used
- Stability fixes as issues are discovered. Daily use on MHI2Q 3638.
- Adapt Luka Spatial audio once i get amp so i can veriry my merge is working. I dont recommend parts of both projects at the same time.

## 📊 Testing

The mod ships with a full host and car test. As of 16.12.2026:

| Test list | Items | Car status (18.12.2026 19:32) |
| --- | --- | --- |
| 5092 / 3638: console keys and touch cursor (parts 1–4) | **25** | ✅ 14.12 |
| 5092: handwriting, double tap, ring, Android Auto ring, `cursortest write` (parts 10–12, #99–#106) | **42** | ✅ 15.12 (some rows not reported one by one) |
| 3638: everything the 5092 got (part 13, #99–#109) | **34** | ✅ 15.12 |
| Any train: identification, Cursor mode without the part, `patchdm` at install (parts 15–17, #112 / #113 / #115) | **9** | 🧪 open |
| 3346: ring window, ring daemon, touchpad ring, Android Auto keys and touch (parts 6–9) | **86** | ✅ 14.–15.12 (still open: the AA bottom tap and X6) |
| A3 (5089 / 4203): ring, double tap, handwriting (14a–14c) | **19** | ✅ 17.12 |
| A3: console keys, Android Auto touchpad, the `cursor_ring` switch (14d, 14e, 14g) | **13** | ✅ 18.12 |
| Smartphone in the Settings list (#117–#119) | **12** | 🟡 6 OK (S1, S2, S5, S6, S9, S11), 6 not reported |
| VC wide view safe area, `cp_cluster.cfg` (#123) | **8** | ✅ 18.12 on an NVIDIA train; QC still open |
| Q2 P5088 (#122) | **9** | 🧪 open |
| Late card off switch and uninstall card (#124) | **8** | ✅ 18.12 |
| Install refuses next to another mod (#125) | **7** | ✅ 18.12 |
| Ring layer: black CarPlay without a VC (#126) | **6** | ✅ 18.12 (A3 5089); R6 on the 3346 / Q2 still open |
| ETC right key, Logging checkboxes, `sf_enable` (#127–#130) | **10** | ✅ 18.12 |
| **Car test lists, total** | **288** | **25 with no car result yet** |
| Coverage table in the reference (38 features × 3638 / 5092 / 3346 / A3 5089) | **152 cells** | ✅ 100 · 🧪 43 · — 9 (per train: 3638 24 / 12, 5092 24 / 14, 3346 29 / 4, A3 23 / 13) |
| Old full regression list (`claude/test_list.md`) | **98 items, 56 checklist entries** | Last updated 06.12 (v5.4, before the merge); 4 entries ticked; its licence items are obsolete since 5.7 #52 |
| `AltScreen.sh check` on the 5092 (14.11.2026 full pack) | **102 OK, 0 warn, 0 fail** | No newer full count; the script is `Smartphone.sh check` since 5.7 |

Along the way I discovered many edge cases (cold starts with the cable in, switching between USB and Wi‑Fi, phones plugged in during a wireless session, firmware differences between trains, and more) and addressed them as they appeared. Testing was done on real cars, but it is possible that I have missed something. If you find a problem, please **open a bug report** in the Issues tab with your head unit and train, the phone model and OS version, what you did, and the logs (5.9: **Addons → Logging → Copy logs to SD card**; 5.8.2: **Smartphone → Logging → Copy logs to SD card**).

---

## 📜 Design rule

The stock receivers do the real work. CarPlay video and audio go through the stock AirPlay receiver in `dio_manager`; Android Auto goes through stock `gal`. The mod only adds what the wireless variant needs around them.

**Nothing is written to flash at boot.** Files live in `/mnt/ota`; `Smartphone.sh` links them over stock paths at every start. `.sf_disable` on `/mnt/ota/app` (or on an SD/USB at boot) turns the mod off.
 
**The only files changed on the unit's flash**, all at install time:
 
| File | Change |
|---|---|
| `libdm_modMain.so` (display manager) | `patchdm`: two instructions in the GL blend, so the touch-cursor ring is composited. Needed for the touch cursor on QC units. A stock copy is kept and `restoredm` undoes it. Patch is harmless. |
| `lsd.sh` (HMI start) | Waits for `Smartphone.sh start` to finish, so the HMI sees our jars. |
| `servicemgrmibhigh` (service manager) | Replaced by a hook that runs `Smartphone.sh start` first, then the stock program. This is where the mod installs itself. |
 
`.sf_disable` does not undo the `patchdm` change. `restoredm`, `uninstall` or a firmware update does.

## 🛠️ Author

**<Congo>**

Wireless CarPlay and Android Auto for the Audi MHI2Q and MHI2 head units, and the work around them:

- Wireless CarPlay and Android Auto over the car's Wi-Fi access point
- Virtual MFi: software MFi identity, so wireless CarPlay works without the Apple chip
- AltScreen: phone map projected onto the virtual cockpit, with hardware crop and scale
- Handwriting input on the CarPlay keyboard, with on-screen ink and knob-flick key selection
- Custom Addons menu under Settings and Connection manager, with its own connection diagnosis
- AirPlay receiver and a YouTube app on the MMI
- VC area tuner for the phone map on the virtual cockpit
- Boot and Wi-Fi tuning (nothing written to flash at boot, 20 MHz channel, keep Wi-Fi when plugged in)
- Maneuver renderer rebuilt in C from the original binary
- Friendly installer (SD card install, uninstall, one-switch disable)
- 80+ stability and compatibility fixes across the five trains

## 🙏 Credits
 
- **LuKa** ([`mib2q-carplay-rgi`](https://github.com/luka-dev/mib2q-carplay-rgi)) — the CarPlay patch (`com.luka.carplay`) this project builds on and is compared against: the hook and Java fixes (U2a / U2b / U2c), the touch cursor (`CursorPad`, `PadGestures`), the D-pad (`TouchpadController`), the display-manager blend fix (`patchdm`), the turn-preview core.
- **hxsseeb** ([`mib2q-carplay-rgi#109`](https://github.com/luka-dev/mib2q-carplay-rgi/pull/109)): the console-key hook (`RgiButtonAccess` and `ButtonListener` wrapper) that console-key mapping builds on.
- **chefranov** ([`mhi2-au37x-carplay`](https://github.com/chefranov/mhi2-au37x-carplay)) — the HARMAN/NVIDIA AU37x (A3 8V) CarPlay build used as the reference for the A3 / NVIDIA train: the cover-art pipeline (`coverart_hook.jar`), the instrument-cluster `Picture_Upload_Download` coding finding.
- **sq5** — the Android Auto next-turn bridge (`com.sq5.aa.luka`) that feeds Android Auto route guidance into the same Java state as CarPlay RGI (`RGI.jar`).
- **MockMFi** ([`MockMFi-main`](https://github.com/AltusRossouw/MockMFI)) — the software MFi library (`libmfi`) used for the software MFi identity.
- **QNX Software Systems** — QNX 6.5 SDP toolchain used to build for the head units.
- Apple CarPlay, Android Auto, Audi, MMI, Virtual Cockpit and other names are trademarks of their respective owners. This project is not affiliated with or endorsed by them.


## 🤝 Support & contributing

Anyone who wants to help with testing or code is welcome. Please get in touch!

### Testing
Testing is simple:
1. Install the mod, make the proper settings ([5.9](docs/SETTINGS_v5.9.md), [older](docs/SETTINGS.md))
2. Test it in the car
3. Collect the logs ([5.9](docs/LOGGING_v5.9.md), [older](docs/LOGGING.md))
4. Describe any issues in detail and add photos where you can
5. Note your **MMI software version** and your **phone** (vendor, model and OS version)

Reports with all of this information are much easier to reproduce and fix.

### Code
If you'd like to help with development, contact me. I can give access to the source code to a closed group of contributors.

📬 Contact: Telegram [@dr_dashboard](https://t.me/dr_dashboard)

If this project saved you time or made your car better, you can support the work:
 
<a href="https://buymeacoffee.com/congobgk">
  <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="217">
</a>

## ⚖️ License

See `LICENSE` for third-party credits (notably **LuKa**'s CarPlay patch, the touch cursor, D-pad — adopted and referenced per feature).

## Status

Public release: v5.9 (28.12.2026). MHS2 units: v5.8.2.
