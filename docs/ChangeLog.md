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
| **[3347 (A4/A5/Q5/Q7)](Experimental/3347.zip?raw=true)** | MHI2_US_AUG22_K3347 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |
| **[5087 (A4/A5/Q5/Q7)](Experimental/5087.zip?raw=true)** | MHI2Q_US_AUG22_P5087 | Harman/QualComm (`mhi2q`) | Not tested in car, only build tests |
| **[5107 (A3)]((Experimental/5107.zip?raw=true))** | MHI2_US_AU37x_P5107 | Harman/nVidia (`mhi2`) | Not tested in car, only build tests |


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
