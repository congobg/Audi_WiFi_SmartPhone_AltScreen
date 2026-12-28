## Changes – 28.12.2026 (5.9)

What changed against 5.8.2. [Download 5.9](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/tag/5.9)

### More head units
| Train | Car | Pack | Status |
| --- | --- | --- | --- |
| MHI2_ER_AU37x_?5153 | A3 8V | `5089.zip` | Same unit software as the 5089. Not tested in a car yet |
| MHI2_ER_AU37x_?5169 | A3 8V | `5089.zip` | Same unit software as the 5089. Not tested in a car yet |
| MHI2_US_AUG22_?3345 | A4 / A5 / Q5 / Q7 (US) | `3347.zip` | Experimental, not tested in a car yet |

The `?` stands for any letter, for example P or K.

- **US install cards fixed** (`3347.zip`, `5087.zip`, `5107.zip`): the update description now has the right region entries for US units.

### New: one Addons menu
- All options are now in **MENU → Settings → MMI settings → Addons**, with a page for each part. The same menu is under Connection manager → Options → Addons. It replaces the long Smartphone settings page. See [SETTINGS_v5.9.md](SETTINGS_v5.9.md).
- **Modules** page: switch off whole parts your car does not need, for example wireless Android Auto in a car with iPhones only.
- Most settings are in one file now, `/mnt/ota/app/menu_factory.cfg`. Your settings from 5.8.2 are taken over at the first start.

### New: Wireless status, why a phone does not connect
- One row says what blocks the wireless connection and what to do: Wi-Fi off on the phone, CarPlay switched off for this car, a wrong saved password, a phone on USB that comes first, and more.
- **Status - the checks** shows every step of the connection, refreshed every 2 seconds.

### New: AirPlay and YouTube (experimental)
- **AirPlay**: the iPhone's screen on the MMI, with CarPlay still connected in the background.
- **YouTube**: its own app on the MMI, over Wi-Fi or the car's SIM, without a phone. Knob, touchpad and steering wheel keys work.
- Title and cover show on the instrument cluster.
- YouTube needs internet, and a lot of it. Watch your data plan if the car uses a SIM or a phone's hotspot.
- AirPlay might have issues during calls. Reports are welcome, but fixes go to the backlog for next year.
- The picture is **not** switched off while the car moves. Use both only while parked. See [AIRPLAY_YOUTUBE.md](AIRPLAY_YOUTUBE.md).

### New: VC area tuner
- A page for your computer that shows the virtual cockpit. Drag the area for the phone's turn card and arrival time, and get the finished config lines: [open it](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/). See [VC_AREA_TOOL.md](VC_AREA_TOOL.md).
- New rows in **Addons → Cluster**: **Load cluster test files** takes the files from an SD card or USB stick, **Remove cluster test files** goes back to the built-in values. No shell needed.

### New: Cluster editor (Expert mode)
- New row **Addons → Cluster → Cluster editor (Expert mode)**: edit the virtual cockpit areas on the MMI itself, with a picture of the cockpit, *Centre car*, *Undo* and *Save*.
- **Copy to SD** puts your values on a card. Please share them, good ones can become the built-in values.
- One *Save* writes the files of both phones. The page is in English only for now.
- Tested on a 3638 and a 5089. See [EXPERT_MODE.md](EXPERT_MODE.md).

### Virtual cockpit: CarPlay
- With the turn card at the left or right, the car icon stays in the middle while a route is running (Apple Maps, Google Maps, Waze). New keys `card_right` and `card_left`.
- A phone map that stops coming no longer stays frozen on the cluster: the car's own map comes back.
- Fixes for a broken map after a long time on the cluster.
- 3346 / 3347: the car's navigation could stay at "Initialising navigation system". Fixed.
- Satellite map: the black area around the route box is gone (3638 first).

### Virtual cockpit: Android Auto
- **Turn card position** works for Android Auto too: *Right* (default) or *Centre*, live. The car icon stays in the middle.
- With **Route guidance on cluster** on, the phone's own turn card is hidden, as with CarPlay. The mod talks Android Auto 4.3 to the phone for this. Back to the old way: `touch /mnt/ota/app/aa43_off`.
- An area of its own for the wide view and for the small and sport views, switched live with the View button. You can set both yourself, as with CarPlay: `centre_x`, `_y`, `_w`, `_h` and `small_x`, `_y`, `_w`, `_h` in `aa_cluster720.cfg`, live.
- Lane guidance is passed on to the cluster.
- `aa_cluster720.cfg` has new live keys (`wide_side`, `wide_left`, `wide_top`, `wide_bottom`) and now counts for Android Auto over USB as well. See [cluster_cfg.md](cluster_cfg.md).

### Wireless connection
- The Wi-Fi connection comes back faster after a drop, and the wireless services are restarted if they stop.
- An iPhone that only charges on USB while *Stay on Wi-Fi* is set no longer holds wireless CarPlay back.
- Android Auto comes back sooner after the cable is unplugged.
- The Bluetooth password question that could pop up while the phone book was loading is gone.

### CarPlay sound, calls and start
- CarPlay could connect without sound after a short stop, or not start when reverse gear was in at the start. Both are fixed.
- iPhones with iOS 18: music, Siri and calls could stay on the phone with wireless CarPlay. Fixed, tested with iOS 18.6 and 27.2.
- Wireless CarPlay calls without sound in the car: fixed.
- Better handling of held and second calls. The cover art comes back after a call.

### NVIDIA units
- Phone lists, route guidance and cover art could get lost with the iPhone on USB. Fixed.
- 3346 / 3347: with the iPhone on USB at the start, CarPlay used the D-pad instead of the touch ring. Fixed.

### Controls
- Console keys and the touch cursor work in Android Auto without an iPhone having been connected first.
- The parking sensor picture no longer brings a black strip over CarPlay.

### Logs
- The logs of the last drives are saved when the ignition goes off. **Copy logs to SD card** brings them along in `saved/`.
- The copy also has `diag.txt` and `pidin.txt`. See [LOGGING_v5.9.md](LOGGING_v5.9.md).

### Known limits
- CarPlay, *Centre*: Apple Maps and Google Maps show no arrival time. Waze sometimes leaves it out too.
- Android Auto's logo appears for a moment when the cluster layout changes.
- A phone call during AirPlay screen mirroring can stay on the iPhone. This is on the backlog for next year.
- After an Android Auto announcement during YouTube the MMI can go to the radio.

### Not in this release
- Packs for the MHS2 units (`2035.zip`, `1622.zip`). 5.8.2 is the latest for them
- Fixes for the Color FIS on MHS2 units
- A build for AU57x (A6 / A7)
- A build for the TT. I have no TT cluster to test with, so **testers are needed**: [Telegram @dr_dashboard](https://t.me/dr_dashboard)

### How far it is tested
- US pack `3347.zip`: tested by at least one user.
- AirPlay: 3638, 5092, 3346, 5089. YouTube: 3638, 3346, 5089. Android Auto 4.3 and the Cluster editor: 3638, 5089.
- Several of the newest fixes have passed bench tests only and still need their test in a car.


## Changes – 22.12.2026 (5.8.2)

### Wireless CarPlay calls: the other side hears you
- After a Siri or navigation prompt at the start of a wireless CarPlay session, calls could be one-way: you heard the caller, but the caller did not hear you. The microphone now always goes where the iPhone asks for it. All head units.

### A3: no black box on the virtual cockpit map
- With CarPlay on the VC map and no route guided, a black rectangle could cover the top-left corner of the map. The cluster now uses the same map view as the stock system.
- An Audi navigation route while CarPlay is connected keeps its tile background on the VC.

### ETA position on the virtual cockpit (CarPlay)
- A4 / A5 / Q5 / Q7 with a QC unit (3638, 5092, 5087): the ETA row now sits above the VC's bottom bar, in the wide view and in the sport / classic view (`wide = 328 60 780 300`, `small = 510 60 420 300`, shipped with the pack).
- The values for each car and how to tune them yourself: [cluster_cfg.md](cluster_cfg.md).
- Known limit: with **Turn card position → Centre**, Apple Maps shows no ETA (Left and Right do). That is Apple Maps' own centre layout; Waze showed the ETA in Centre.

### Color FIS (A4 / A5 / Q5 with the MOST colour driver information display)
- On cars with the colour FIS in place of the virtual cockpit, the CarPlay map now shows on the FIS (A4 3638 for now; Android Auto not tested yet).
- The picture is sized for the FIS by itself (800 × 298) when the car is coded for the colour FIS.
- **Cluster map** Built-in / Smartphone switches both ways, and after a phone route the FIS goes back to the map, not the compass.
- **Route guidance on cluster** turns itself off when the car is coded for the colour FIS (and on again when it is coded for a virtual cockpit). You can still change it in the menu.
- Calls from the FIS: after a hang-up or the end of a call, the FIS leaves its call screen.

### Smartphone → About
- A new page at the end of the Smartphone settings: the version of the installed pack, a note that this mod is free software, where to get it, contact and credits.

### Experimental: MHS2 CN 1622
| Pack | Train | Platform | Status |
| --- | --- | --- | --- |
| **[1622 (MHS2 CN)](../Experimental/1622.zip?raw=true)** | MHS2_CN_AU_K1622 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |


## Changes – 20.12.2026

### Privacy option for "Copy logs to SD card"
- New checkbox **Copy without private data** in Smartphone → Logging, just above "Copy logs to SD card" (unticked by default).
- When ticked, private data is replaced with `[REDACTED: … | privacy]` as the logs are copied, so it is never written to the card:
  - names of paired phones, the car's Wi-Fi name and passphrase
  - MAC / IP addresses, serial numbers and other device IDs, phone numbers
  - locations, routes and destinations, now-playing info, call and contact data
- Files that are not text (core dumps, images, binary traces) are left out; compressed reports are unpacked and filtered.
- `index.txt` on the card lists what was done to each file.
- Times, process IDs, versions and menu settings are kept, so the logs stay useful for troubleshooting.

### Wireless CarPlay: sound stays on CarPlay when the iPhone is plugged into USB
- With **Phone plugged into USB → Stay on Wi-Fi**, plugging the iPhone in during wireless CarPlay no longer moves the sound to the iPhone's USB audio ("Dock Connector").
- Wireless CarPlay and its music keep playing; picking the USB iPhone in the MMI still switches to USB CarPlay as before.
- Known limit: an iPhone already plugged in when wireless CarPlay starts is not covered yet.

### US firmware support
#### Experimental support head units (trains)
| Pack | Train | Platform | Status |
| --- | --- | --- | --- |
| **[3347 (A4/A5/Q5/Q7)](../Experimental/3347.zip?raw=true)** | MHI2_US_AUG22_K3347 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |
| **[5087 (A4/A5/Q5/Q7)](../Experimental/5087.zip?raw=true)** | MHI2Q_US_AUG22_P5087 | Harman/QualComm (`mhi2q`) | Not tested in car, only build tests |
| **[5107 (A3)](../Experimental/5107.zip?raw=true)** | MHI2_US_AU37x_P5107 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |


## Changelog: 5.8 #2 – #10 (18–19.12.2026)

### MHS2 (2035) install card
- you can install with SD card now, no need of telnet or UART to unit
### Data connection note
- New menu row: Smartphone → **Data connection note**
  - **Default:** the stock note
  - **Off:** no note for any device
  - **Off for phones:** no note while only CarPlay / Android Auto phones are on the Wi-Fi (the behaviour before)
- All 26 languages; takes effect at once.

### Cluster safe area (CarPlay and Android Auto)
- CarPlay, route guidance on the cluster on: the map is centred in the wide view, no ETA.
- Per-car values shipped with the pack: `cp_cluster.car.cfg` (CarPlay) and `aa_cluster720.car.cfg` (wireless Android Auto). Order: your file in `/mnt/ota/app`, then the car's file, then the built-in values.
- A3:
  - CarPlay: `wide = 328 90 780 290` (the ETA row 30 px higher)
  - Android Auto over Wi-Fi: `safe_h = 270` (the ETA just above the VC's bottom bar)
- Android Auto (NVIDIA): a shorter cluster safe box, so the ETA is no longer under the VC's bottom bar; new `safe_y` key for the box's top.
