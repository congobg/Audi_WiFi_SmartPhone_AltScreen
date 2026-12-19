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
