# Settings (5.9)

> This page describes the menu of **5.9**. For 5.8.2 and older see [SETTINGS.md](SETTINGS.md).

All options of the mod are in one menu, **Addons**, with a page for each part. Nothing needs a PC: every row works from the MMI.

## Before you start: cars with a charge-only USB port

![Left: a USB socket marked CHARGE ONLY. Right: a socket with two data USB ports](../Pictures/USB.png)

If the car's USB socket is **charge only** (left in the picture), two things must be done:

1. **Code the car** - the adaptations below, in control unit `5F`.
2. **Set *MFi source* to *Software*** on the [Wireless](#wireless) page.

## MMI mandatory coding

**GPS maps on dashboard for Cars with Color FIS (not virtual cockpit)**

- `5F` → Adaptation → `dashboard display configuration` → `navigation_map_transmission_mode` → `MOST_Streaming`
- `5F` → Adaptation → `dashboard display configuration` → `navigation_map_compression_mode` → `H264`
- `5F` → Adaptation → `dashboard display configuration` → `navigation_map_Resolution` → `resolution_1`
- `5F` → Adaptation → `dashboard display configuration` → `crossroad_detail_map_transmission_mode` → `MOST_Streaming`
- `5F` → Adaptation → `dashboard display configuration` → `crossroad_detail_map_compression_mode` → `H264`

###### H264 or RLE is accepted

**Audi Smartphone Interface**

- `5F` → Adaptation → `vehicle configuration` → `Apple DIO` → `enable CarPlay`
- `5F` → Adaptation → `vehicle configuration` → `Google GAL` → `enable Android Auto`
- `5F` → Adaptation → `interface for external media, activation` → `Connection 1` → `activated`
## Before you start: all cars
MMI must have all needed FSC/FEC/SWAP codes in order to work
Apple DIO and Google GAL are 60800 and 60900.
Cars w/o usb never ever have these from factory so they must be added.

***THIS MOD WILL NO ADD THEM***

## Where to find it

Two places open the same menu, with the same rows and values:

- **MENU → Settings → MMI settings → Addons** (right after *Measurement units*)
- **Connection manager → Options → Addons**

![MMI settings with the Addons row](../Pictures/Settings_Addons.png)

| Page | What is on it |
|---|---|
| [Cluster](#cluster) | the map, route guidance and the turn card on the instrument cluster |
| [Wireless](#wireless) | wireless CarPlay and Android Auto, and why a phone does not connect |
| [AirPlay](#airplay) | the iPhone's screen on the MMI (experimental) |
| [YouTube](#youtube) | YouTube's TV app on the MMI (experimental) |
| [Controls](#controls) | touchpad, cursor, handwriting, console keys |
| [Sound](#sound) | surround sound, only in packs that have it |
| [Modules](#modules) | switch whole parts of the mod on or off |
| [Logging](#logging) | logs for a bug report |
| [About](#about) | version, contact and credits |

![The Addons menu](../Pictures/Settings_Addons_Logging.png)

Notes for all pages:

- A page or row is shown only when its part is in your pack and switched on. If something from this list is missing on your unit, its part is not there.
- The focused row shows a short help text below it.
- The texts are in 26 languages. English is shown for any other language.
- **At once** means the change acts immediately. **Restart** means it needs an MMI restart or ignition off and on.
- A fresh install has everything at its default. An update from 5.8.2 keeps your settings: they are taken over at the first start.

---

## Cluster

![Cluster page](../Pictures/Settings_Addons_Cluster.png)

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Cluster map** | Built-in / Smartphone | The map on the instrument cluster: the car's own navigation, or the phone's map from CarPlay / Android Auto. | at once |
| **Route guidance on cluster** | on / off | The next turn of the phone's navigation on the cluster and the head-up display (arrow, distance, street), drawn in the car's own style. While it is on, the phone's own turn card is hidden. Default: on. | at once |
| **Turn card position** | Left / Centre / Right | Where the phone's own turn card and arrival time sit on the cluster map. Only with *Cluster map: Smartphone* and *Route guidance on cluster* off. Default: Right. See below. | at once (about 2 seconds) |
| **Turn preview** | Next / Straight / When near | How a turn that is still far away is shown. *Next* (default): always the next turn. *Straight*: a straight arrow until the turn is near. *When near*: nothing until the turn is near. | at once |
| **Preview timing** | Early / Medium / Late | When a turn counts as *near*. *Early* (default): 1500 m in town, 3000 m on the motorway. *Medium*: 750 / 2000 m. *Late*: 350 / 1600 m. | at once |
| **Load cluster test files** | – | Takes your own `cp_cluster.cfg` (CarPlay) and `aa_cluster720.cfg` (Android Auto) from an SD card or USB stick, from the folder `flags` or the main folder. | Android Auto: at once (`wide_…` keys). CarPlay: at the next connection |
| **Remove cluster test files** | – | Deletes both files. The built-in card and map positions are back. | the same |

### Turn card position

The row works for CarPlay and, new in 5.9, for Android Auto.

| Value | CarPlay | Android Auto |
|---|---|---|
| **Right** | card and arrival time on the right | card and arrival time on the right |
| **Centre** | card at the top, in the middle | card and arrival time grouped near the middle |
| **Left** | card and arrival time on the left | shown as Centre: Android Auto has no left position |

- With the card at a side, the car icon stays in the middle of the map while a route is running (new in 5.9).
- In the cluster's small and sport views Android Auto always uses the middle position.
- CarPlay with *Centre*: Apple Maps and Google Maps show no arrival time there. That is the apps' own layout.

The exact place can be tuned for your car. Make the files with the **[VC area tuner](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/)**, then use *Load cluster test files*. The row **[Cluster editor (Expert mode)](EXPERT_MODE.md)** on this page does it all on the MMI. See [VC_AREA_TOOL.md](VC_AREA_TOOL.md) and [cluster_cfg.md](cluster_cfg.md).

---

## Wireless

![Wireless page](../Pictures/Settings_Addons_Wireless.png)

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Wireless mode** | Android Auto / CarPlay / Both | Which phone projection runs over Wi-Fi. *Both* is the default. The same switches are on the [Modules](#modules) page. Shown when both wireless parts are in the pack. | restart |
| **Wireless CarPlay** | Default phone only / Default phone first / All phones | Which paired iPhone gets wireless CarPlay. *Only*: just the default phone of the car's Bluetooth menu. *First*: the default phone goes first, the others can follow. *All phones* is the default. | at the next connection |
| **Phone plugged into USB** | Move to USB / Stay on Wi-Fi | What happens when you plug the phone in during a wireless session. *Move to USB* (default): the session moves to the cable. *Stay on Wi-Fi*: it goes on over Wi-Fi until you pick the USB phone in the list. | at once |
| **CarPlay off on the iPhone** | Keep the choice / Forget the phone | What happens when CarPlay is switched off for this car on the saved iPhone. *Keep* (default): it stays the chosen phone. *Forget*: it is removed from the saved choice. | at once |
| **Data connection note** | Default / Off / Off for phones | The car's own note "Data service is not available ...". *Default*: as the car does it. *Off*: never. *Off for phones* (default): not while only CarPlay / Android Auto phones are on the car's Wi-Fi. | at once |
| **MFi source** | Hardware / Software | How CarPlay is authenticated: with the unit's own Apple chip (*Hardware*, default) or with the software identity (*Software*). Check that CarPlay still connects after a change. | restart |
| **Wireless status** | text | Why a phone does not connect, and what to do about it. OK looks again. | – |
| **Status - the checks** | page | Every step of the connection on its own row. | – |

### Wireless status

![Three examples of the Wireless status text, put together in one picture](../Pictures/Settings_Addons_Wireless_Status.png)

*Three possible messages in one picture. The MMI shows the one that applies.*

| When it says | Do this |
|---|---|
| The iPhone is on Bluetooth but not on the car's Wi-Fi | Switch Wi-Fi on on the iPhone. Airplane mode and Personal Hotspot must be off. |
| CarPlay is switched off for this car on the iPhone | iPhone: Settings → General → CarPlay → this car. Or Forget This Car and pair again. |
| The phone is on Bluetooth but not picked for wireless | Pick it once in the phone list. After that it starts by itself. |
| The car's Wi-Fi is off (or in client mode) | Switch it on in the Connection manager. |
| A phone joins the car's Wi-Fi and drops off again every few seconds | Check whether the MMI itself is connected to another Wi-Fi network. Then switch the Wi-Fi off and on in the Connection manager. |
| A phone on USB comes first; wireless waits | Unplug the phone, or use CarPlay / Android Auto over the cable. |
| Android Auto has the wireless connection | CarPlay comes when Android Auto has ended. |
| Wi-Fi is off on the Android phone | Switch it on. |
| The Android phone does not see the car's Wi-Fi | Switch Location and Wi-Fi on. If you saved the car's network by hand, forget it on the phone. |
| The Android phone has a wrong password saved | Forget the car's Wi-Fi network on the phone. |
| Android Auto asks something on the phone | Unlock the phone and answer. |
| Nothing in the way | Nothing blocks the connection. |

### Status - the checks

This page shows the whole connection step by step. It is refreshed every 2 seconds while it is open, and OK on a row looks again at once.

| Row | Shows |
|---|---|
| **Car Wi-Fi** | on or off, the network name and the channel |
| **Phone on Bluetooth** | which phone is there, and whether it is for CarPlay or Android Auto |
| **Picked for wireless** | the saved phone, or that you still have to pick one |
| **Phone on the car's Wi-Fi** | since when it has been there and its address |
| **Session** | CarPlay or Android Auto, and for how long |
| **Car on a Wi-Fi network** | whether the MMI itself is connected to another network |
| **USB** | what is on the cable |
| **What to do** | the advice from *Wireless status* |

If you ask for help with a connection problem, a photo of this page says a lot. It shows phone names and the car's Wi-Fi name, so cover them if you post it.

---

## AirPlay

Shown when the AirPlay part is in the pack. How to use it: [AIRPLAY_YOUTUBE.md](AIRPLAY_YOUTUBE.md).

| Row | Values | What it does | Applies |
|---|---|---|---|
| **AirPlay on** | on / off | Switches the receiver on. It is on again by itself after a restart. | at once |
| **Show the picture** | – | Back to the phone's picture after you left it. Any other MMI screen, for example MENU, leaves it. | at once |
| **Picture size** | Whole phone / Video | *Whole phone* (default): the complete phone screen. *Video*: larger, for 16:9 films; in other apps the left and right edge of the phone's screen is cut off. Only on units with an 800 pixel wide screen (A3 family, Q2, MHS2). | at once |

---

## YouTube

Needs a lot of internet data. Shown when the YouTube part is in the pack. How to use it: [AIRPLAY_YOUTUBE.md](AIRPLAY_YOUTUBE.md).

| Row | Values | What it does | Applies |
|---|---|---|---|
| **YouTube on** | on / off | Starts YouTube. Off ends it and its sound. | at once |
| **Menus** | Full screen / 16:9 | *Full screen* (default): YouTube's menus use the whole width of the screen. *16:9*: they keep their shape, with a bar left and right. Videos always keep their shape. | at the next start of YouTube |

---

## Controls

![Controls page](../Pictures/Settings_Addons_Controls.png)

How the MMI touchpad and the console keys control the phone screen, in CarPlay and Android Auto.

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Touchpad mode** | D-pad / Cursor | *D-pad* (default): one finger moves the focus, left and right like the knob, up and down between rows. *Cursor*: a ring follows the finger, a knob press clicks under it, and two fingers drag. The ring fades after about 4 seconds. | at the next connection |
| **Cursor speed** | Very slow / Slow / Normal / Fast | How far the ring moves for the same finger travel. Default: Normal. | at once |
| **Double tap to click** | on / off | A quick double tap on the pad clicks at the ring, like the knob press. Default: off. | at once |
| **Handwriting on the keyboard** | on / off | While CarPlay's keyboard is open, letters written on the touchpad are typed. Turn the knob to switch to the ring for the keys, and back. Default: off. | at once |
| **Console keys** | page | See below. | – |

The touchpad rows are hidden on a unit where the touch cursor is not available. The pad works as the D-pad there.

Known behavior: swiping back to delete removes only the last letter. The keyboard's delete key (turn the knob, then pick the key) removes more.

### Console keys

| Row | Values | What it does |
|---|---|---|
| **MENU key**, **NAV key**, **MEDIA key**, **TEL key**, **RADIO key** | Off / CarPlay Home / Maps / Now Playing / Phone | What a **short press** opens on the phone while it is connected. *Off* (default) keeps the car's function. |
| **Hold key for car function** | on / off | On (default): a long press still gives the car's function. Off: the phone screen opens at once on the press. |

- From another car screen, the MMI first switches to the phone screen.
- MENU is changed only while the phone's screen is showing. On any car screen it is the car's menu.
- With Android Auto, *CarPlay Home* opens Android Auto's home. Maps, Now Playing and Phone open its navigation, media and phone.
- Unplugging the phone brings the car's functions back at once.

---

## Sound

Only in packs with the surround part.

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Surround sound** | on / off | CarPlay music in 5.1 over the car's sound system (B&O / Bose). | at the next phone connection |
| **Surround upmix** | Off / Normal / Intense | How much of the stereo music goes to the centre and rear speakers. | at the next phone connection |

---

## Modules

New in 5.9. Here you can switch off whole parts that your car does not need. That saves processor time, mostly on the NVIDIA units. The car's own CarPlay, Android Auto and Wi-Fi are not touched.

Every change on this page applies after an **MMI restart**. A part that is off keeps its row here, so you can switch it on again.

| Row | Off means |
|---|---|
| **Wireless CarPlay (wcp)** | no wireless CarPlay. CarPlay by cable stays. |
| **Wireless Android Auto (aaw)** | no wireless Android Auto. The biggest saving in a car that only sees iPhones. |
| **Phone map on the cluster (altscreen)** | no phone map on the instrument cluster |
| **Route guidance and keys (rgi)** | no route guidance on the cluster, no console keys and no touch cursor |
| **AirPlay (airplay)** | no AirPlay, and no entry in the main menu |
| **YouTube (youtube)** | no YouTube, and no entry in the main menu |

---

## Logging

![Logging page](../Pictures/Settings_Addons_Loggin_Settings.png)

Checkboxes for the log files, **Copy without private data** and **Copy logs to SD card**. It is described step by step in [LOGGING_v5.9.md](LOGGING_v5.9.md).

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Copy without private data** | on / off | The copy replaces private data with `[REDACTED: … \| privacy]`: phone names, the car's Wi-Fi name and passphrase, addresses and device IDs, phone numbers, locations, now-playing and call data. Files that are not text are left out. Default: off. | at the next copy |
| **Copy logs to SD card** | – | Copies the logs to `Smartphone_logs/<date>/` on the SD card or USB stick. | at once |

---

## About

The version of the installed pack, a note that this mod is free software, where to get it, contact and credits. The lines are read-only.

---

## Advanced: where the settings are kept

You do not need this to use the settings. It is useful for checking a value over telnet / SSH.

New in 5.9: most settings are in **one file**, `/mnt/ota/app/menu_factory.cfg`, one `key=value` per line. Before, each setting was a small file of its own. The old files still work: at the next start their value is moved into the cfg and the file is removed.

| Row | Key and values in `menu_factory.cfg` (default first) |
|---|---|
| Turn card position | `card_pos` = `right`, `centre`, `left` |
| Turn preview | `rgi_arrow` = `next`, `straight`, `when_near` |
| Preview timing | `rgi_timing` = `early`, `medium`, `late` |
| Wireless CarPlay | `carplay_pref` = `all`, `default_first`, `default_only` |
| Phone plugged into USB | `keep_wifi` = `usb`, `wifi` |
| CarPlay off on the iPhone | `cp_off_forget` = `keep`, `forget` |
| Data connection note | `hotspot_note` = `off_for_phones`, `off`, `default` |
| AirPlay: Picture size | `airplay_picture` = `phone`, `video` |
| YouTube: Menus | `youtube_menu` = `wide`, `normal` |
| Touchpad mode | `touchpad_mode` = `dpad`, `cursor` |
| Cursor speed | `cursor_speed` = `normal`, `very_slow`, `slow`, `fast` |
| Double tap to click | `cursor_tap` = `off`, `on` |
| Handwriting on the keyboard | `cursor_write` = `off`, `on` |
| Console keys | `key_menu`, `key_nav`, `key_media`, `key_tel`, `key_radio` = `off`, `home`, `maps`, `now_playing`, `phone` |
| Hold key for car function | `key_hold` = `on`, `off` |
| Copy without private data | `copy_private` = `off`, `on` |

A missing key or an unknown value means the default. A damaged file means everything at its default.

These stay files in `/mnt/ota/app`, because they are read before the MMI's menu is up:

| Row | File |
|---|---|
| Wireless mode, Modules | `wcp_off`, `aaw_off`, `altscreen_off`, `rgi_off`, `airplay_off`, `youtube_off`: the part is off while its file exists |
| MFi source | `mfi_local` = Software |
| Logging checkboxes | `debug_java`, `debug_hook`, `debug_video`, `debug_wificp`, `debug_aaw` |

*Cluster map* and *Route guidance on cluster* are kept by the MMI itself, not in a file.

To hide the Addons menu, create `/mnt/ota/app/menu_factory_off` and restart.

To turn the whole mod off without uninstalling it, create `/mnt/ota/app/.sf_disable` and restart. Delete the file to turn it on again.
