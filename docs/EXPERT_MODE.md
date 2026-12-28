# Cluster editor (Expert mode): edit the virtual cockpit areas on the MMI

> **New in 5.9.** Tested on a 3638 and a 5089 (A3). The page is in English only for now.

![Expert mode, CarPlay in the wide view](../Pictures/Expert_Mode.png)

The phone draws its own turn card and arrival time on the cluster map, inside an *area* that the car gives it. Expert mode shows the virtual cockpit on the MMI, and you move that area right in the car. It does the same as the [VC area tuner](VC_AREA_TOOL.md) on your computer, without a computer and without a config file to type.

It is in **Addons → Cluster → Cluster editor (Expert mode)**. Use it only while parked.

## The page

**Top row: what you look at.** It changes no setting of the car.

| Button | Choices |
|---|---|
| Phone | CarPlay, *AAuto WiFi* or *AAuto USB* (Android Auto) |
| View | Wide, Small, Sport |
| Card | the turn card position: Left, Centre, Right |
| Route | on, off |
| Our guidance | on, off: with it on, the car's own turn box shows and the phone's card is hidden |
| App, or *Then line* | CarPlay: the navigation app. Android Auto: the second line of the turn card |

**The picture** shows the dials, the area as a frame, the turn card, the arrival time and the car icon.

**The numbers** on the right are the values of this area. An area has left, top, width and height. Only Android Auto in the wide view with the card at the right has margins instead.

**The buttons**

| Button | Does |
|---|---|
| **Centre area** | puts the area in the middle, left and right. The size stays |
| **Centre car** | moves one edge so that the car icon stands in the middle |
| **Undo** | one step back |
| **Car's values** | back to the values of the pack. Counts after *Save* |
| **Create file** / **Save** | writes all changes, from every view and for both phones. CarPlay and Android Auto have a file each; one *Save* writes both. The file before is kept as `.bak` |
| **Copy from SD** | takes a file from the SD card |
| **Copy to SD** | puts your file on the SD card, in the folder `flags` |

**The line below** says whether it fits: green is good, orange names the problem.

![Expert mode, sport view: the card is cut by the display's edge](../Pictures/Expert_Mode_Sport.png)

*Here the turn card is cut by the display's edge in the sport view.*

## Controls

| Control | Does |
|---|---|
| Turn the knob | choose |
| Press the knob | change a number, or press the button |
| Push the knob, or use the touchpad | move the frame |
| Left function key | steps of 10 or 1 |
| Right function key | next view |
| BACK | leave. It asks once if something is not saved |

## Step by step

1. Set **Phone**, **View** and **Card** as you use them in the car.
2. Move the frame or change the numbers until the line is green.
3. Check the other views too.
4. Choose **Create file** or **Save**. Once at the end is enough, also when you changed CarPlay and Android Auto.
5. Restart the MMI. This is recommended after saving and after *Copy from SD*.

![Expert mode, Android Auto over Wi-Fi](../Pictures/Expert_Mode_Android_Auto.png)

## Good to know

- **Small and Sport share one area.** A change counts for both.
- With CarPlay and a card at the left or right, the area is made from the wide area until you change it here. Areas you did not change are not written to the file.
- **Android Auto has three areas:** wide view with the card at the right, wide view with the card in the centre, and Small / Sport. A change counts only for its own area. *Left* shows as *Centre*.
- **An older `aa_cluster720.cfg` with `safe_…` lines** had one area for every view, and *Right* did not work. The page takes such a file apart when it opens it. Choose *Save* once to keep that.
- An SD card with your file in `flags` brings your values along at the next install too.

## Share your results

Found values that fit your car better than ours? Please share them, good ones can become the built-in values:

1. Choose **Copy to SD**.
2. Take the files from the folder `flags`: `cp_cluster.cfg` (CarPlay) and `aa_cluster720.cfg` (Android Auto).
3. Open an [issue](https://github.com/congobg/Audi_WiFi_SmartPhone_AltScreen/issues) with the files, your car, your train and a photo of the cockpit.

Every key is described in [cluster_cfg.md](cluster_cfg.md).
