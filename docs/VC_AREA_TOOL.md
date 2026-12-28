# VC area tuner: place the phone's card and arrival time on the virtual cockpit

![The VC area tuner](../Pictures/VC_area_tool.png)

The phone draws its own turn card and arrival time on the cluster map. Where they land depends on an *area* the car gives to the phone. The packs carry good values for each car, but a dial, the bottom bar or your own taste may ask for others.

The tuner shows the virtual cockpit on your computer. You drag the area, see where the card, the arrival time and the car icon go, and get the finished lines for the config file.

- **[Open the VC area tuner](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/)** in your browser. Without internet: download the whole folder [Tools/VC_area](../Tools/VC_area) and open its `index.html`.
- It needs no installation and sends nothing anywhere. Your values stay in your browser.
- It is for **5.9**. In 5.8.2 the `wide_…` and `card_…` keys do not exist yet.

## Before you start

The area matters only when the phone draws its own card. Set in **Addons → Cluster**:

- **Cluster map** = Smartphone
- **Route guidance on cluster** = off

With route guidance on, the car's own turn box shows the turn and the phone's card is hidden.

## Tune it

1. Choose your **Unit**, the **Phone** (Android Auto Wi-Fi, Android Auto USB or CarPlay) and, for CarPlay, the **Navigation app**.
2. Set **VC view** and **Turn card position** as you use them in the car, with **Route on the phone** = On and **Our route guidance** = Off.
3. Drag the edges of the **blue area**, or type the numbers under *Values*.
4. Read the line under the picture. Green is good: *Card clear*, *Arrival time clear*, *Car in the middle*. Red says what is wrong, for example *Card behind a dial* or *Car 40 px left of the middle*.
5. **Centre the car** moves the edge so that the car icon stands in the middle.
6. Check the other views (**Small**, **Sport**) too. Each has its own area.

| Switch | Shows |
|---|---|
| **All areas** | the areas of the other views and positions as thin lines |
| **Default outline** | the built-in area as a dashed line |
| **Display edge** | the part of the display hidden behind the housing |

**Undo** takes one step back, **Defaults** goes back to the values of the pack. The table at the bottom lists every area of your unit with its default.

## Put it on the unit

The tool writes the lines for one of two files:

| Phone | File on the unit |
|---|---|
| CarPlay | `/mnt/ota/app/cp_cluster.cfg` |
| Android Auto, Wi-Fi and USB | `/mnt/ota/app/aa_cluster720.cfg` |

### From the menu, with an SD card or USB stick

1. Copy the text from the **Config file** box into a text file with the name from the table: `cp_cluster.cfg` or `aa_cluster720.cfg`. A hidden `.txt` at the end does not matter.
2. Put the file on an SD card or USB stick, in the main folder or in a folder `flags`. Both files can be on it.
3. Put it in the car and choose **Addons → Cluster → Load cluster test files**. The row then says *Loaded:* and the file names.

If it says *No cp_cluster.cfg or aa_cluster720.cfg on an SD card or USB stick*, check the name of the file. A file without any `key = value` line is not taken.

<!-- picture of the two rows in Addons > Cluster: add it here when it is ready -->
### With telnet / SSH

Press **Copy command** and paste the lines into the shell of the unit. That is all.

The install card takes the files too: put them in a folder `flags` on it. `sh /mnt/ota/app/Smartphone.sh flags` copies them from there without a new install.

### On the MMI itself

**Addons → Cluster → Cluster editor (Expert mode)**: move the area in the car, without a computer. See [EXPERT_MODE.md](EXPERT_MODE.md).

## When it takes effect

| Phone | Key | When |
|---|---|---|
| CarPlay | all | when the iPhone connects again |
| Android Auto | `wide_…`, `centre_…`, `small_…` | after about 2 seconds, while the phone stays connected |
| Android Auto | `safe_…` (older files) | when the phone connects again |

## Back to the car's values

Choose **Addons → Cluster → Remove cluster test files**. It removes both files. Android Auto changes at once, unless your file had `safe_…` keys. CarPlay, and Android Auto with those keys, need a new connection.

Or in the shell:

```sh
rm /mnt/ota/app/cp_cluster.cfg
rm /mnt/ota/app/aa_cluster720.cfg
```

## Good to know

- **Your file replaces the car's file completely.** The tool takes this into account.
- **Android Auto has three areas of its own:** `wide_…` for the wide view with the card at the right, `centre_…` for the wide view with the card in the centre, `small_…` for Small and Sport. `centre_…` and `small_…` need 5.9; older versions skip them.
- **Older files with `safe_…` lines** fixed one area for all positions and views, and *Turn card position* stopped working. Paste such a file in, and the tool takes it apart into the new lines.
- **Android Auto has one file for Wi-Fi and USB**, but the best values differ: the built-in ones are 90 / 376 over Wi-Fi and 200 / 510 over USB (`wide_side` / `wide_left`). Your file counts for both.
- The areas follow the same rules as the unit. The place of the card inside the area is measured from real cockpit frames, so allow a few pixels. Small views, very low areas and areas under 500 px are estimates.
- CarPlay with *Centre*: Apple Maps and Google Maps show no arrival time there.

## Share your values

Found values that fit your car better? Press **Copy all** under *Settings to build in* and open an [issue](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/issues) with them, your car, your train and a photo of the cockpit. Good values can become the built-in ones.

Every key is described in [cluster_cfg.md](cluster_cfg.md).
