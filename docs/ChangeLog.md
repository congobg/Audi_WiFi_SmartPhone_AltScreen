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
