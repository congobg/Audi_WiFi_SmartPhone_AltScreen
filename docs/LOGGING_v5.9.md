# Logging: how to collect logs for a bug report

If something does not work, the logs are what make it possible to find the cause. A report without logs usually cannot be solved. Collecting them takes a few minutes and needs only an SD card (or a USB stick).

> This page describes **5.9**. For 5.8.2 and older see [LOGGING.md](LOGGING.md).

## 1. Open the Addons menu

On the head unit: **MENU → Settings → MMI settings → Addons**.

(The same menu is also under **Connection manager → Options → Addons**.)

![MMI settings with the Addons row](../Pictures/Settings_Addons.png)

## 2. Open Logging

Scroll down on the Addons page and open **Logging**.

![Addons menu with the Logging row](../Pictures/Settings_Addons_Logging.png)

## 3. Switch the logs on

On the Logging page, tick all boxes:

| Checkbox | What it records |
|---|---|
| HMI log (Java) | menu, console keys, touch cursor, handwriting, route guidance, cover art, phone tab |
| Hook and renderer log | the cluster map, route guidance renderer and the CarPlay / Android Auto hooks |
| Cluster video log | the decoder that draws the phone map on the virtual cockpit |
| Wireless CarPlay log | pairing, Bluetooth, Wi-Fi, session start and end |
| Wireless Android Auto log | Android Auto Bluetooth channel, Wi-Fi and the virtual phone |

![Logging page](../Pictures/Settings_Addons_Loggin_Settings.png)

Then **restart the MMI**, so that the logs also have the start.

## 4. Reproduce the problem

Do whatever caused the problem and note roughly **what you did and what time it was**. Keep it to one problem per log set. Copy the logs right after it, before you restart the unit.

> New in 5.9: when the ignition goes off, the logs of the drive are saved on the unit, and the next copy brings the last drives along in the folder `saved/`. So a problem from the last drive is not lost, unless the unit lost its power suddenly.

## 5. Copy the logs to the SD card

Put an SD card (or a USB stick) in the unit, then on the Logging page choose **Copy logs to SD card**.

The logs are copied to the folder `Smartphone_logs/<date>/` on the card. A read-only card is remounted read-write for the copy. The row shows how many files were copied.

New in 5.9, the folder also has:

- `diag.txt`: the state of the mod, the settings and the connections at the time of the copy
- `pidin.txt`: the running programs
- `saved/`: the logs of the last drives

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

- your head unit and train (for example 5092, 3638, 3346, 5089, 4203, 5088, 2035) and the car;
- the phone model and its OS version, and whether it is CarPlay or Android Auto, wireless or USB;
- for a connection problem: a photo of **Addons → Wireless → Status - the checks**;
- what you did, what you expected, what happened, and roughly when;
- the version of the pack you installed (**Addons → About**).

Switch the logs off again afterwards (untick them) to keep the unit quiet.

## Notes

- **Copy without private data** may still miss something. The car's position can remain in `system_logs/…/pps.txt`. Delete that file before you post the logs in public.
- No saved drives wanted? `touch /mnt/ota/app/savelogs_off`.
- Without **Copy without private data** the logs contain the names and Bluetooth / Wi-Fi addresses of your phones, the car's Wi-Fi details and more. Tick it (section 5) if you share them, or look through the files first.
- Some logs are always written (boot, crash watch, wrappers), so a copy is useful even if you ticked nothing, but it will be much less detailed.
- A pack built for release has the detailed native logging compiled out. In that case the Java logs and the always-on logs are still copied. If you are asked for a debug build, install it only for the test.
