# Settings

> This page describes **5.8.2 and older**. For 5.9 see [SETTINGS_v5.9.md](SETTINGS_v5.9.md).

All options of the mod are in one place, the **Smartphone** settings page. Nothing needs a PC: every row works from the MMI.

## Where to find it

Two places open the same page, with the same rows and values:

- **MENU → Settings → MMI settings → System maintenance → Smartphone**
- **Connection manager → Options → Smartphone**

![Settings: MMI settings, System maintenance, Smartphone](../Pictures/SETTINGS_SmartPhone.png)

Notes that apply to the whole page:

- Rows are shown only for the parts that are installed and on. If a row from this list is missing on your unit, its part is not there (for example the Touchpad rows appear only when the touch cursor is available on your head unit).
- The page reads the stored values every time it opens. Each change is logged (see [LOGGING.md](LOGGING.md)).
- Texts are available in 26 languages, and English is shown for any language that has no text.
- Changes marked **at once** act immediately. Changes marked **restart** need an MMI restart or ignition off and on.
- **Defaults** are shown where they are fixed. A fresh install has everything at its default.

---

## Cluster and route guidance

![Cluster map, Route guidance, Turn card position, Wireless mode, MFi source](../Pictures/SETTINGS_SmartPhone_1.png)

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Cluster map** | Built-in / Smartphone | The map on the instrument cluster (virtual cockpit): the car's own navigation, or the phone's map from CarPlay / Android Auto. | at once |
| **Route guidance on cluster** | on / off | The phone navigation's next turn on the virtual cockpit and the head-up display (arrow, distance, street). Off removes the arrows from the next maneuver on. | at once |
| **Turn card position** | Left / Centre / Right | Where Apple's turn card sits on the CarPlay cluster map. Applies when the route guidance part of the mod is off, so Apple's own card is shown. | at the next CarPlay connection |
| **Turn preview** | Next / Straight arrow when far / Hidden until near | How the turn is shown while it is still far away. *Next*: always the next turn. *Straight*: a straight arrow while the turn is far. *Hidden until near*: the box and the HUD stay closed until the turn is near. Default: Next. | at once |
| **Preview timing** | Early / Medium / Late | When a turn counts as *near*. Early: 1500 m in town, 3000 m on the motorway. Medium: 750 / 2000 m. Late: 350 / 1600 m. Default: Early. | at once |

![Wireless CarPlay, CarPlay off on the iPhone, Phone plugged into USB, Turn preview, Preview timing](../Pictures/SETTINGS_SmartPhone_2.png)

---

## Wireless connection

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Wireless mode** | Android Auto / CarPlay / Both | Which wireless projections are offered. *Both* is the default. With *Android Auto* only, the CarPlay rows below disappear. With *CarPlay* only, wireless Android Auto is off. Shown when both wireless parts are installed. | restart |
| **MFi source** | Hardware / Software | Wireless CarPlay authenticates with the unit's own Apple chip (*Hardware*, the default) or with the built-in software identity (*Software*). Check that CarPlay still connects after changing it. | restart |
| **Wireless CarPlay** | Default phone only / Default phone first / All phones | Which iPhone gets wireless CarPlay. *Only*: just the default phone (set in the car's Bluetooth menu). *First*: the default phone has priority and the others can follow. *All phones*: every paired iPhone (the default). | at the next connection |
| **CarPlay off on the iPhone** | Keep the choice / Forget the phone | What happens when you switch CarPlay off for this car on the iPhone. *Keep*: the saved phone stays selected. *Forget*: the phone is removed from the saved choice. Default: Keep. | at once |
| **Phone plugged into USB** | Move to USB / Stay on Wi-Fi | What a phone does when you plug it in during a wireless session. *Move to USB*: the session moves to the cable (the default). *Stay on Wi-Fi*: the wireless session goes on, and you can pick the USB phone from the list to move to it. | at once |
| **Data connection note** | Default / Off / Off for phones | The stock note "Data service is not available ..." that comes when a device is on the car's Wi-Fi and the data connection has an error. *Default*: the stock note. *Off*: no note for any device. *Off for phones* (the default): no note while only CarPlay / Android Auto phones are on the Wi-Fi. | at once |

When *Stay on Wi-Fi* is chosen and a USB iPhone is plugged in that the MMI has not seen before, the MMI asks which one to use.

---

## Touchpad

![Touchpad mode, Cursor speed, Double tap to click, Handwriting on the keyboard, Console keys](../Pictures/SETTINGS_SmartPhone_3.png)

How the MMI touchpad controls the phone screen. Works in CarPlay and Android Auto.

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Touchpad mode** | D-pad / Cursor | *D-pad* (the default): one finger moves the focus, left and right like the knob, up and down between rows. *Cursor*: a ring on the phone screen follows one finger, a knob press clicks under it, and two fingers drag (lists, map). The ring fades after about 4 seconds and is hidden by a knob turn, BACK or a console key. | at the next CarPlay / Android Auto connection |
| **Cursor speed** | Very slow / Slow / Normal / Fast | How fast the ring follows the finger. Default: Normal. | at once |
| **Double tap to click** | on / off | A quick double tap on the pad clicks at the ring, like the knob press. Default: off. | at once |
| **Handwriting on the keyboard** | on / off | While the phone's keyboard is up, the touchpad writes letters, and the strokes are drawn as ink on the screen. A knob flick shows the ring so you can pick a key; the next flick goes back to writing. Default: off. | at once |

The Touchpad rows are hidden on a unit where the touch cursor is not available. If *Cursor* is saved but the cursor is not available, the pad works as the D-pad.

Known behavior: swiping back to delete removes only the last letter. The keyboard's delete key (a knob flick, then the key) removes more.

---

## Console keys

A sub-page of the Smartphone settings: what the five console keys do while a phone is connected.

| Row | Values | What it does |
|---|---|---|
| **MENU**, **NAV**, **MEDIA**, **TEL**, **RADIO** | Off / CarPlay Home / Maps / Now Playing / Phone | The target of a **short press** while CarPlay is connected. *Off* (the default) keeps the car function. |
| **Hold key for car function** | on / off | On (the default): a long press still gives the car function. Off: the mapped action fires on the press. |

How it behaves:

- The key opens its target on the phone. From another car screen, the MMI first switches to the phone screen.
- MENU is remapped only on the CarPlay / Android Auto screen. On any car screen it is the car's menu.
- With Android Auto, NAV, MEDIA and TEL open Android Auto's navigation, media and phone, and the *CarPlay Home* target opens Android Auto's home.
- Unplugging the phone brings the car functions back at once.

---

## Logging

![Smartphone page, Logging entry](../Pictures/SETTINGS_SmartPhone_Logging.png)

A sub-page with checkboxes for the log files, **Copy without private data** and a **Copy logs to SD card** button. It is described step by step in [LOGGING.md](LOGGING.md).

| Row | Values | What it does | Applies |
|---|---|---|---|
| **Copy without private data** | on / off | When ticked, the copy replaces private data with `[REDACTED: … \| privacy]` on the way to the card: phone names, the car's Wi-Fi name and passphrase, MAC / IP addresses, serial numbers and device IDs, phone numbers, locations and destinations, now-playing and call data. Files that are not text are left out. Default: off. | at the next copy |
| **Copy logs to SD card** | – | Copies the logs to `Smartphone_logs/<date>/` on the SD card or USB stick. | at once |

---

## About

The last row of the Smartphone page opens **About**: the version of the installed pack, a note that this mod is free software, where to get it, contact and credits. The lines are read-only.

---

## Advanced: the files behind the settings

Each setting is stored as a small file in `/mnt/ota/app` on the unit (or in the HMI's own storage). You do not need these to use the settings. They are useful for checking a value over SSH:

| Row | Value → file |
|---|---|
| Cluster map | stored in the HMI storage (no file) |
| Route guidance on cluster | stored in the HMI storage (no file) |
| Wireless mode | Android Auto → `wcp_off`; CarPlay → `aaw_off`; Both → no file |
| MFi source | Software → `mfi_local` |
| Wireless CarPlay | Default phone only → `wcp_primary_only`; Default phone first → `wcp_primary_preferred`; All phones → no file |
| CarPlay off on the iPhone | Forget the phone → `wcp_cpoff_forget` |
| Phone plugged into USB | Stay on Wi-Fi → `wcp_keep_wifi` |
| Turn preview | Straight arrow when far → `rgi_box_near`; Hidden until near → `rgi_far_hidden` |
| Preview timing | Medium → `rgi_preview_medium`; Late → `rgi_preview_late` |
| Touchpad mode | Cursor → `touchpad_cursor` |
| Cursor speed | `cursor_speed_vslow`, `cursor_speed_slow`, `cursor_speed_fast` (none = Normal) |
| Double tap to click | `cursor_doubletap` |
| Handwriting on the keyboard | `cursor_handwriting` |
| Console keys | `key_<key>_<action>`, where `<key>` is `menu`, `nav`, `media`, `tel` or `radio` and `<action>` is `home`, `maps`, `nowplaying` or `phone`; no file = Off |
| Hold key for car function | off → `key_hold_off` |
| Data connection note | Default → `hotspot_note`; Off → `hotspot_note_off`; Off for phones → no file |
| Copy without private data | on → `copy_logs_private` |

To switch the Smartphone entry under Settings off (Connection manager → Options → Smartphone stays), create `/mnt/ota/app/menu_settings_off` and restart.

To turn the whole mod off without uninstalling it, create `/mnt/ota/app/.sf_disable` and restart. Delete the file to turn it on again.
