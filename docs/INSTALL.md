# Installation

## Before you start

- Use the pack that matches the **train** (the software version) of your head unit. The update checks the train and refuses a pack that does not match. Do not force a pack onto another train.
- You need an **SD card** (FAT32) and your car with the ignition on. Keep the car on a charger or the engine running during the update.
- This is an addon: it keeps the stock software and links itself over it at every start. Only three files on the unit's flash are changed (see the [README](../README.md#design-rule)). The mod can be removed completely with `uninstall`.
- After the first install, **every phone must forget the car in its Bluetooth list and pair again**, because phones cache the car's Bluetooth records and the CarPlay / Android Auto records are new.

### Which pack

Download it from the [5.9 release](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/tag/5.9). The MHS2 packs (`2035.zip`, `1622.zip`) are not part of 5.9; use [2035](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/releases/download/5.8.2/2035.zip) and [1622](../Experimental/1622.zip?raw=true) from 5.8.2.

| Pack | Unit (train) |
|---|---|
| `3638.zip` | MHI2Q_ER_AUG22_P3638, MHI2Q_ER_AUG22_K3868 |
| `5092.zip` | MHI2Q_ER_AUG22_P5092, MHI2Q_ER_AUG22_K5092 |
| `3346.zip` | MHI2_ER_AUG22_K3346, MHI2_ER_AUG22_P3346 |
| `5089.zip` | MHI2_ER_AU37x_K5089, MHI2_ER_AU37x_P5089<br>MHI2_ER_AU37x_P5153, MHI2_ER_AU37x_K5153, MHI2_ER_AU37x_P5169, MHI2_ER_AU37x_K5169 |
| `4203.zip` | MHI2_ER_AU37x_K4203, MHI2_ER_AU37x_P4203 |
| `5088.zip` | MHI2_ER_AU276_P5088 |
| `2035.zip` (5.8.2) | MHS2_ER_AU_P2035 |

Experimental. `3347.zip` has been tested by at least one user, the others have had build tests only:

| Pack | Unit (train) |
|---|---|
| `3347.zip` | MHI2_US_AUG22_K3347, MHI2_US_AUG22_P3347<br>MHI2_US_AUG22_K3345, MHI2_US_AUG22_P3345 |
| `5087.zip` | MHI2Q_US_AUG22_P5087 |
| `5107.zip` | MHI2_US_AU37x_P5107 |
| `1622.zip` (5.8.2) | MHS2_CN_AU_K1622 |

The trains 5153, 5169 and 3345 are new in 5.9 and need that pack; an older card does not list them. For US units use 5.9 too: its update description is fixed for the US region.

Is your car a US import that runs an **ER** train, and the unit refuses the card with a *variant conflict* (USA / ROW EUROPE)? See [US cars converted to EU firmware](CONVERTED_US_CARS.md).

[photo: where to read the train / software version on the unit]

---

## 1. Prepare the SD card

Unzip the pack for your train **to the root of the SD card**. The card must look like this:

```
SD card (root)
  metainfo2.txt                           the update description (names the supported trains)
  scripts/
    prescript.sh                          runs before: removes an older install
    postscript.sh                         runs after
    final/
      finalScript.sh                      runs Smartphone.sh install
      Smartphone.sh                       the installer and control script
      hashes.txt
  Smartphone/
    Main/0/default/
      Smartphone.tar.gz                   the pack: all the mod's files
```

Do not rename or move any of these files. Do not put the files inside another folder.

Optional: a folder `flags/` next to `Smartphone.sh` (for example `scripts/final/flags/`) with empty files named after control files switches those options on at install (see [SETTINGS.md](SETTINGS.md), "Advanced"). Your own `cp_cluster.cfg` or `aa_cluster720.cfg` from the [VC area tuner](VC_AREA_TOOL.md) can go into the same folder.

An update keeps your settings. The install does not touch them.

---

## 2. Install from the HMI (software update)

1. Insert the SD card into the unit.
   [photo: SD slot]
2. Open the **SW Update** menu of the head unit.

   ![SW Update menu](../Pictures/SWDL_Update.png)

3. In **Media selection**, choose the slot with your card (**SD card 1** or **SD card 2**).

   ![Media selection](../Pictures/SWDL_Source.png)

4. The unit reads the card and shows **Smartphone Addon** in the title. Choose **Standard**.

   ![Standard or User-defined](../Pictures/SWDL_Std.png)

5. In the list of components, **Smartphone** must show **[Y]**. All the other components show [N/A], which is normal for an addon.

   ![Component selection](../Pictures/SWDL_Selection.png)

6. Scroll to the bottom of the list and choose **Start update**.

   ![Start update](../Pictures/SWDL_Start_1.png)

7. The unit warns that the update must not be cancelled. Choose **Start update** again and wait. Do not switch the ignition off and do not remove the card.

   ![Confirm the update](../Pictures/SWDL_Start_2.png)

8. When the installation has finished, the **Device summary** is shown. Choose **Resume**.

   ![Device summary: Resume](../Pictures/SWDL_Resume.png)

9. The unit asks for a version compare with a diagnostic tester (**Start version compare**). Choose **Cancel version compare**. As the unit says, this stores an entry in the fault memory and restarts the system. The restart is what finishes the install. The fault entry can be cleared with a diagnostic tool.

   ![Start version compare](../Pictures/SWDL_SVM.png)

10. After the restart, remove the SD card.

The **first start after an install takes about 2 minutes** while the mod unpacks its files. During this time the CarPlay screen and the virtual cockpit can stay black. Judge the result only after that boot has finished.

Then go on with [After the install](#after-the-install).

---

## 3. Install by hand (telnet)

Use this when the HMI update does not run or you want to see every step. You need a telnet session on the head unit (the main unit, where `/mnt/ota` is) and the SD card in its slot.

The commands are the same ones the update runs. They copy the files from the SD card to the places shown in the table.

| From the SD card | To the unit | What it is |
|---|---|---|
| `Smartphone/Main/0/default/Smartphone.tar.gz` | `/mnt/ota/app/Smartphone.tar.gz` | the pack |
| `scripts/final/Smartphone.sh` | run from the card; `install` copies it to `/mnt/ota/app/Smartphone.sh` | the installer |

**Step 1. Find the SD card** (the first of these that exists and has the files):

```sh
ls /fs/sda0
ls /fs/sda1
ls /fs/sdb0
ls /fs/usb0
```

The commands below use `/fs/sda0`. Replace it with your card.

**Step 2. Remove an older install** (skip on a first install):

This is what the update does before it copies the new files: it puts the stock boot hook back and deletes the old pack.

```sh
ksh /fs/sda0/scripts/final/Smartphone.sh uninstall
rm -f /mnt/ota/app/Smartphone.tar.gz /mnt/ota/app/Smartphone.tar.gz.checksum /mnt/ota/app/Smartphone.tar.gz.fileinfo
```

**Step 3. Copy the pack:**

```sh
cp /fs/sda0/Smartphone/Main/0/default/Smartphone.tar.gz /mnt/ota/app/Smartphone.tar.gz
ls -l /mnt/ota/app/Smartphone.tar.gz
```

Check that the size is the same as on the card.

**Step 4. Run the installer:**

```sh
ksh /fs/sda0/scripts/final/Smartphone.sh install
```

It unpacks the pack, copies itself to `/mnt/ota/app/Smartphone.sh`, puts the boot hook into `servicemgrmibhigh`, sets the firewall and USB rule, installs the Wi-Fi driver, and (where the pack has the touch cursor) applies the display manager fix on QC units or sets the cursor switch on NVIDIA units. It prints what it does. Read the output for lines that start with a warning.

**Step 5. Restart.** Reboot the unit. The first boot takes about 2 minutes.

```sh
reboot
```

Then go on with [After the install](#after-the-install).

### Control commands

After the install, the script is at `/mnt/ota/app/Smartphone.sh`. Run it with `sh`:

```sh
sh /mnt/ota/app/Smartphone.sh check         # state of the mod (read only)
sh /mnt/ota/app/Smartphone.sh flags         # copy settings files from a "flags" folder on the SD card
sh /mnt/ota/app/Smartphone.sh start         # link and start (done at every boot)
sh /mnt/ota/app/Smartphone.sh stop          # stop and unlink
sh /mnt/ota/app/Smartphone.sh uninstall     # stock boot hook and drivers back
sh /mnt/ota/app/Smartphone.sh purge         # remove the prepared tree
```

---

## After the install

1. After the first boot has finished, run the check:

   ```sh
   cat /tmp/.sf_features
   sh /mnt/ota/app/Smartphone.sh check
   ```

   `/tmp/.sf_features` lists the active parts (for example `v3 altscreen rgi wcp aaw`). `check` should show the links, the processes and the control files without failures.

2. Open the settings:
   - **5.9:** **MENU → Settings → MMI settings → Addons** (see [SETTINGS_v5.9.md](SETTINGS_v5.9.md))
   - 5.8.2 and older: **MENU → Settings → MMI settings → System maintenance → Smartphone** (see [SETTINGS.md](SETTINGS.md))

   ![MMI settings with the Addons row](../Pictures/Settings_Addons.png)

3. On every phone, **forget the car** in the Bluetooth list and pair it again.

4. Connect a phone. Wireless CarPlay and Android Auto start over Bluetooth and then run over the car's Wi-Fi.

Step by step: [FIRST_CONNECTION.md](FIRST_CONNECTION.md).

If a phone does not connect, look at **Addons → Wireless → Wireless status** (5.9). It says what is in the way.

If something does not work, see [LOGGING_v5.9.md](LOGGING_v5.9.md) (5.8.2: [LOGGING.md](LOGGING.md)) and open a bug report.

---

## Turn the mod off or remove it

| What | How |
|---|---|
| Off for one boot, nothing removed | create `/mnt/ota/app/.sf_disable` and restart; delete the file to switch it on again |
| Off without telnet | put a file named `sf_disable` on an SD card or USB stick and start the unit with it inserted, on next boot mod will not start |
| On without telnet (after it was disabled) | put a file named `sf_enable` on an SD card or USB stick and start the unit with it inserted, on next boot mod will start |
| Remove the mod | `sh /mnt/ota/app/Smartphone.sh uninstall`, then reboot. Add `purge` to remove the prepared files as well. Or use the [SD_UNINSTALL](../Release/SD_UNINSTALL.zip?raw=true) |

`uninstall` puts back the stock boot hook, the firewall files, the USB rule, the Wi-Fi driver and the display manager library. A firmware update also removes the mod's changes.
