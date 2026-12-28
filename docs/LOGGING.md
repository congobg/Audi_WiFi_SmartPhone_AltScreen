# Logging: how to collect logs for a bug report

> This page describes **5.8.2 and older**. For 5.9 see [LOGGING_v5.9.md](LOGGING_v5.9.md).

If something does not work, the logs are what make it possible to find the cause. A report without logs usually cannot be solved. Collecting them takes a few minutes and needs only an SD card (or a USB stick).

## 1. Open the Smartphone settings

On the head unit: **MENU → Settings → MMI settings → System maintenance → Smartphone**.

(The same page is also under **Connection manager → Options → Smartphone**.)

![Settings: MMI settings, System maintenance, Smartphone](../Pictures/SETTINGS_SmartPhone.png)

## 2. Open Logging

Scroll to the bottom of the Smartphone page and open **Logging**.

![Smartphone page with the Logging entry](../Pictures/SETTINGS_SmartPhone_Logging.png)

## 3. Switch the logs on

On the Logging page, tick the logs you need. If you are not sure, tick all of them:

| Checkbox | What it records |
|---|---|
| HMI log (Java) | menu, console keys, touch cursor, handwriting, route guidance, cover art, phone tab |
| Hook and renderer log | the cluster map, route guidance renderer and the CarPlay / Android Auto hooks |
| Cluster video log | the decoder that draws the phone map on the virtual cockpit |
| Wireless CarPlay log | pairing, Bluetooth, Wi-Fi, session start and end |
| Wireless Android Auto log | Android Auto Bluetooth channel, Wi-Fi and the virtual phone |

The logs start within a few seconds. No restart is needed.

If the problem happens **while the unit is starting** (for example the phone does not connect after the ignition is switched on), tick the logs, then restart the MMI or switch the ignition off and on, and reproduce the problem after that. The tick marks are kept over a restart.

## 4. Reproduce the problem

Do whatever caused the problem and note roughly **what you did and what time it was**. Keep it to one problem per log set, and do not restart the unit afterwards.

> The logs are kept in the unit's RAM, so **they are lost at the next restart or ignition off**. Copy them first.

## 5. Copy the logs to the SD card

Put an SD card (or a USB stick) in the unit, then on the Logging page choose **Copy logs to SD card**.

![Logging page with the Copy logs to SD card entry](../Pictures/SETTINGS_SmartPhone_Logging_On_Copy.png)

The logs are copied to the folder `Smartphone_logs/<date>/` on the card. A read-only card is remounted read-write for the copy.

### Copy without private data

Just above *Copy logs to SD card* there is a checkbox **Copy without private data** (unticked by default). Tick it **before** you copy if you do not want your private data in the logs you send:

- Private data is replaced with `[REDACTED: … | privacy]` while the logs are copied, so it is never written to the card. What is replaced:
  - the names of your paired phones, the car's Wi-Fi name and its passphrase;
  - MAC and IP addresses, serial numbers, IMEI / UDID / VIN and other device IDs, phone numbers;
  - locations, routes and destinations, now-playing titles, call lists and contacts, handwriting.
- Times, process IDs, versions, event names and the menu settings are kept, so the logs stay useful for finding the problem.
- Files that are not text (core dumps, images, binary traces) are left out; compressed reports are unpacked and filtered.
- `index.txt` in the folder lists what was done to each file (filtered, left out, unpacked) and how many phone names and Wi-Fi values were filtered - only the counts, never the words.

The filter makes the copy take longer. Unticked, the logs are copied as they are.

## 6. Send them back

Take the card out, copy the `Smartphone_logs` folder to your computer, zip it, and attach it to a **bug report** in the Issues tab together with:

- your head unit and train (for example 5092, 3638, 3346, 5089, 4203, 2035) and the car;
- the phone model and its OS version, and whether it is CarPlay or Android Auto, wireless or USB;
- what you did, what you expected, what happened, and roughly when;
- the version of the pack you installed.

Switch the logs off again afterwards (untick them) to keep the unit quiet.

## Notes

- Without **Copy without private data** the logs contain the names and Bluetooth / Wi-Fi addresses of your phones, the car's Wi-Fi details and more. Tick it (section 5) if you share them, or look through the files first.
- Some logs are always written (boot, crash watch, wrappers), so a copy is useful even if you ticked nothing, but it will be much less detailed.
- A pack built for release has the detailed native logging compiled out. In that case the Java logs and the always-on logs are still copied. If you are asked for a debug build, install it only for the test.
