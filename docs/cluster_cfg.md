# Cluster tuning: cp_cluster.cfg and aa_cluster720.cfg

Two optional text files in `/mnt/ota/app` say where the phone may put its turn card and arrival time (ETA) on the virtual
cockpit (VC). You need no rebuild and no reinstall.

| File | For | Section |
|---|---|---|
| `cp_cluster.cfg` | CarPlay | 1 - 9 |
| `aa_cluster720.cfg` | Android Auto, over Wi-Fi and (new in 5.9) over USB | 10 |

**The easy way:** the [VC area tuner](https://congobg.github.io/Audi_WiFi_SmartPhone_AltScreen/Tools/VC_area/) ([how to use it](VC_AREA_TOOL.md)) shows the cockpit on your computer, lets you drag the area and writes the
lines for you. This page is the full reference.

Lines marked **5.9** need that version.

`cp_cluster.cfg` sets:
- where the iPhone may put its own items (Apple's turn card, the ETA) in each VC view, the **safe areas**;
- the animation when the View button switches the view;
- which **scene** the iPhone draws on the cluster (the scene URLs).

Without a file the car's values from the pack are used, else the built-in values below.

**The car's file.** The pack also carries the car model's values: `/mnt/ota/wcp/cp_cluster.car.cfg`, the
same format. **One file is read, never both:**
1. `/mnt/ota/app/cp_cluster.cfg` when it is there - yours, whole (the car's file is not read then);
2. else the car's file from the pack;
3. else the built-in values.

The values that come with the packs:

| Car | Trains | Values |
|---|---|---|
| A3 (NVIDIA) | 5089, 5107, 4203, 1622 | `wide = 328 90 780 290` - the ETA row 30 px higher (car 19.12) |
| A4 / A5 / Q5 / Q7 (NVIDIA) | 3346, 3347 | none yet (the built-in ones) |
| A4 / A5 / Q5 / Q7 (QC) | 3638, 5092, 5087 | `wide = 328 60 780 300`, `small = 510 60 420 300` - the ETA row 30 px higher in both views (car 22.12, 3638) |
| Q2 (NVIDIA) | 5088 | none yet |
| not known (NVIDIA) | 2035 (MHS2, the car not known) | none |

To tune a car: copy its file to `/mnt/ota/app/cp_cluster.cfg` and edit the copy (`cp /mnt/ota/wcp/cp_cluster.car.cfg
/mnt/ota/app/cp_cluster.cfg`), reconnect; `rm /mnt/ota/app/cp_cluster.cfg` = back to the car's values. Values that
work well for a car can ship with the next build: send them in an issue. Which file was read:
`grep "cluster cfg: /" /tmp/libcpproxy.log` -> `(the car's values, from the pack)` or `(yours - the car's ... not read)`.

---

## 1. Format

```
# a comment
key = value        # a comment after the value is fine too
```

- One `key = value` per line; the spaces around `=` may be left out. `#` starts a comment anywhere in a line.
- Keys are lower case.
- A key that is not in the file keeps its built-in value. If a key is in the file twice, the last line wins.
- An unknown key or a bad value is skipped and logged (`not a known key, ignored`, `... ignored`). For a bad value the
  built-in one is used.
- Windows line ends are fine. A line is read up to ~400 characters.

## 2. The keys - all of them

| Key | Value | Built-in QC (3638, 5092) | Built-in NVIDIA (3346, A3, MHS2, Q2) | Used for |
|---|---|---|---|---|
| `wide` | `x y w h` | `328 60 780 330` | `328 90 780 320` | the safe area in the **wide view** (the full map) |
| `small` | `x y w h` | `510 60 420 330` | `510 90 420 320` | the safe area in the **small view** (sport / classic) |
| `card_right` | `x y w h` | made from `wide`: `608 60 500 300` with the A4's `wide` | made from `wide`: `608 90 500 290` on the A3 | **5.9**: the area while a route runs and the phone's card is at the **right**, so that the car icon stays in the middle. Wide view only, with Route guidance on cluster off |
| `card_left` | `x y w h` | the same: `328 60 500 300` | the same: `328 90 500 290` | **5.9**: the same with the card at the **left** |
| `view_anim_ms` | 0 - 5000 | `250` | `250` | how long (ms) the iPhone animates the move when the View button switches the view |
| `fps` | 1 - 60 | not set: `30` (the main display's maxFPS, cloned) | same | the cluster's frame rate the iPhone is offered (`maxFPS` in `/info`); NVIDIA: vidcp's stream rate too. For tests above 30 |
| `url_left` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=leftAligned&showSpeedLimit=no` | same | the scene for Turn card position **Left** |
| `url_centre` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=topAligned&showSpeedLimit=no` | same | **Centre** |
| `url_right` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=rightAligned&showSpeedLimit=no` | same | **Right**, and when no position was ever chosen |
| `url_rgi` | URL | `maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no` | same | the scene with **Route guidance on cluster on** (map only - the car's own box shows the turn; no ETA) |
| `url_initial` | URL | `maps:/car/instrumentcluster` | same | the first scene the iPhone is given when it connects, with Route guidance on cluster off (the position's URL follows when the cluster picture starts) |

Note that the key is spelled `url_centre`, not `url_center`.

## 3. Safe areas: `wide`, `small`

The cluster picture the iPhone draws is **1440 x 450** pixels on QC and **1440 x 454** on NVIDIA. `x y` is the
top-left corner of the area, `w h` its size, all in those pixels. The map always fills the whole picture. The safe area
is only where the iPhone places its own items: the turn card, the ETA and, for Apple Maps, the car's position.

- **Wide view** (the full map): the built-in 780 px (x 328 - 1108) is LuKa's calibration. It keeps the card clear of
  the VC's small gauges at both edges (x < 328 and x > 1112).
- **Small view** (sport / classic): the VC shows only the middle of the picture, so the area stays in the middle
  (x 510 - 930).
- **Checks:** four whole numbers; x and y at least 0; w and h at least 100; x + w at most 1440; y + h at most 450 (QC)
  or 454 (NVIDIA). Anything else is refused and the built-in value is used. The log then says
  `... does not fit the 1440x... picture (at least 100 x 100) - the default ...`.
- **`wide` not in the file:** x 328, w 780, with y and h taken from `small` (from the file's `small` if it has one).
- **With `cp_views_off`:** there is only one area, and it is `small`; `wide` is not used.
- **How the phone lays the card out** (LuKa's decompile of iOS 26.6 / 27; it covers third-party apps such as
  Google Maps and Waze - Apple Maps has its own layout code, not decompiled):
  - a safe area about 500 px wide or more gets the side layouts: Left / Right put the card in a column at that edge
    of the safe area;
  - a narrower area gets the card in the middle;
  - an area under ~500 px wide **and** under ~290 px high may get no card and no ETA at all (logged
    `... is narrow and low - the phone may show no turn card / ETA`);
  - the ETA needs a height over ~200 px.
- **The ETA row sits at the bottom of the safe area** (the turn card at its top with Centre). To lift the ETA, make
  the area lower (`h` smaller, `y` kept): the ETA moves up by the same amount, the map's car by half (the iPhone
  centres it in the area). Keep `h` at 200 or more (the ETA needs it), and the small view at 290 or more (it is only
  420 px wide). Asked 19.12 (A3, wide view: the ETA on the VC's bottom bar) - example 9.7.
- **Keep the two centres apart:** don't give `wide` and `small` exactly the same centre x (x + w / 2). LuKa saw a
  third-party card stay squeezed at one side after a switch when two areas shared a centre. The built-in centres are
  718 (wide) and 720 (small).

### 5.9: the car in the middle

The iPhone centres the car icon in the part of the area that its card leaves free. With a card at the right the car stood
left of the middle. From 5.9 the wide view therefore has an area of its own for each side (`card_right`, `card_left`). It is
used while a route is running, and it changes live when the route starts or ends.

- You need these keys only to change the place. Without them the areas are made from `wide`.
- To switch the new areas off: `touch /mnt/ota/app/cp_card_area_off`, then reconnect the iPhone.

## 4. `view_anim_ms`

The `animationDurationMillis` sent with each `updateViewArea` (the View button switching wide <-> small): 0 = jump,
5000 at most. Built-in 250.

## 5. Scene URLs: `url_left`, `url_centre`, `url_right`, `url_rgi`, `url_initial`

Each URL must be one word: no spaces, no `#`, under 256 characters. The menu row Turn card position picks
`url_left` / `url_centre` / `url_right`. Route guidance on cluster on uses `url_rgi`.

What the iPhone reads in a cluster URL. This is from LuKa's decompile of iOS 26.6 and 27
(`mib2q-carplay-rgi/docs/cluster-and-rgi/THIRD_PARTY_NAV_APPS.md`); **only the built-in URLs are car-tested here**.

| Part | Values | Meaning |
|---|---|---|
| path | `maps:/car/instrumentcluster` | map + turn card + ETA |
| | `maps:/car/instrumentcluster/map` | map only |
| | `maps:/car/instrumentcluster/instructioncard` | card only - the iPhone makes no map window for it, so not useful here |
| `showETA` | `yes` / `no` / `user` | the ETA platter (`user`: the iPhone's own setting); missing = no |
| `showSpeedLimit` | `yes` / `no` | Apple's speed-limit sign on the cluster - **never tried on a car**; missing = no |
| `showCompass` | `yes` / `no` | a compass - never tried on a car; missing = no |
| `maneuverLayout` | `topAligned` / `leftAligned` / `rightAligned` | the card's place: centre-top / left column / right column; anything else (e.g. `no`) = the iPhone picks |

- The key names inside the URL are case-sensitive (`showETA`, not `showeta`). Unknown keys are ignored. An unknown
  path makes the iPhone refuse the whole URL (what the cluster then shows was not tried).
- With the root path (map + cards) Apple Maps drew its card and ETA even with `showETA=no` (LuKa, 19.09). To hide the
  card, use the `/map` path, as `url_rgi` does.
- `url_rgi` has `maneuverLayout=topAligned` (LuKa's map-only URL). With `no` the iPhone picks the layout
  from the safe area's width and in the wide view (780 px) kept a side column free with no card in it: car 19.12 (A3,
  Waze, RGI on) the map's car sat left of the middle, the small view was centred. `topAligned` takes no width - centred
  in both views (tried first with `url_rgi` in this file: "this centered it"). The URL before: example 9.5.
- **Centre with Apple Maps: no ETA** (car 22.12.2026, A4 QC; Left / Right show it). The phone takes the Centre URL (`scene: showUI rgi=0 card=centre ... status=0`) with `showETA=yes`,
  as Left / Right - Apple Maps' own centre layout leaves the ETA out. Waze showed it in Centre (A3, 19.12).

## 6. When it takes effect

| What | Read |
|---|---|
| `wide`, `small`, `card_right`, `card_left`, `fps` | when the iPhone connects (its `/info` request) - each USB plug-in, each wireless session (NVIDIA: vidcp takes `fps` when dio_manager starts - also once per connection) |
| URLs, `view_anim_ms` | at each start of the cluster picture (each connection) |

So after changing the file: **reconnect the iPhone** (USB: unplug and plug in; wireless: Bluetooth off / on on the
iPhone; or reboot the MMI). The file is not read again in the middle of a session.

## 7. Putting it on the unit

This works the same for `cp_cluster.cfg` and `aa_cluster720.cfg`.

- **From the menu (5.9):** put the file on an SD card or USB stick (main folder or folder `flags`) and choose **Addons -> Cluster ->
  Load cluster test files**. **Remove cluster test files** deletes both files again.
- **From the shell:**
  ```
  echo "wide = 200 90 1040 320" > /mnt/ota/app/cp_cluster.cfg
  echo "view_anim_ms = 400" >> /mnt/ota/app/cp_cluster.cfg
  cat /mnt/ota/app/cp_cluster.cfg
  ```
- **From an SD card:** put `cp_cluster.cfg` (or `cp_cluster.cfg.txt`, handy on Windows) into a folder `flags` on the
  card. `Smartphone.sh install` copies it, and so does `sh /mnt/ota/app/Smartphone.sh flags` without a reinstall
  (prints `set   cp_cluster.cfg (n lines) - CarPlay cluster tuning ...`). Windows line ends are removed on the way.
- **Remove:** `rm /mnt/ota/app/cp_cluster.cfg`, then reconnect - back to the car's values.
- `sh /mnt/ota/app/Smartphone.sh check` lists it with the other control files that are set.

## 8. Checking what was used

With `touch /mnt/ota/app/debug_hook` (a DEBUG_LOG=1 build), in `/tmp/libcpproxy.log`:

| Command | Shows |
|---|---|
| `grep "cluster cfg" /tmp/libcpproxy.log` | what was read from the file, one line per key (`cluster cfg:   wide = 200 90 1040 320`) and the skipped ones; logged when the file changed |
| `grep "fps" /tmp/libcpproxy.log` | `cluster cfg:   fps = 60`, `CopyServerInfo: cluster maxFPS 60 (cluster cfg fps)`, NVIDIA `presenter_start: vidcp stream rate 60 fps`; NVIDIA `grep StreamConfigure /tmp/vidcp.log` -> `@ 60.00fps`. The rate the phone really sends: `grep "presenter: sent" /tmp/libcpproxy.log` twice, 10 s apart |
| `grep "view areas" /tmp/libcpproxy.log` | what the iPhone got, e.g. `CopyServerInfo: view areas wide (328,90 780x320), small (510,90 420x320); the phone starts in the wide one` (NVIDIA, built-in values, 18.12) |
| `grep "cp_cluster.cfg" /tmp/libcpproxy.log` | an area refused (`does not fit`) or `narrow and low` |
| `grep "updateViewArea" /tmp/libcpproxy.log` | each View-button switch sent to the iPhone (`... status=0` = taken) |
| `cat /tmp/cp_view` | the VC's view the HMI reported (`wide` / `small`) |

## 9. Examples

### 9.1 The built-in values, written out (QC)
```
# CarPlay cluster - QC (3638, 5092): picture 1440 x 450
wide  = 328 60 780 330
small = 510 60 420 330
view_anim_ms = 250
url_left    = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=leftAligned&showSpeedLimit=no
url_centre  = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=topAligned&showSpeedLimit=no
url_right   = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=rightAligned&showSpeedLimit=no
url_rgi     = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no
url_initial = maps:/car/instrumentcluster
```

### 9.2 The built-in values, written out (NVIDIA)
```
# CarPlay cluster - NVIDIA (3346, 5089, 4203, 2035, 5088): picture 1440 x 454
wide  = 328 90 780 320
small = 510 90 420 320
view_anim_ms = 250
url_left    = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=leftAligned&showSpeedLimit=no
url_centre  = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=topAligned&showSpeedLimit=no
url_right   = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=rightAligned&showSpeedLimit=no
url_rgi     = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no
url_initial = maps:/car/instrumentcluster
```

### 9.3 The card even further out in the wide view
```
wide = 200 60 1040 330      # QC
# wide = 200 90 1040 320    # NVIDIA
```
Look out for the card ending up under a VC gauge at the edge; step back towards 328 / 780 if it does.

### 9.4 Apple's speed-limit sign (not tried on a car)
To get it in every card position, all three URLs need it:
```
url_left   = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=leftAligned&showSpeedLimit=yes
url_centre = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=topAligned&showSpeedLimit=yes
url_right  = maps:/car/instrumentcluster?showETA=yes&maneuverLayout=rightAligned&showSpeedLimit=yes
```

### 9.5 Route guidance on cluster on: the URL before 5.8.2
LuKa's map-only URL (`topAligned`) is built in. The old one, if ever wanted back (in the wide view it
leaves the map's car left of the middle while RGI is on):
```
url_rgi = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=no&showSpeedLimit=no
```
On an older build the fix is the other way round: `url_rgi = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no`.

### 9.6 A slower switch between the views
```
view_anim_ms = 600
```

### 9.7 The ETA row higher (RGI off)
The A3's car file has the NVIDIA line below (car-tested 19.12); the QC A4's car file has
the two QC lines (car 22.12, 3638). The ETA sits at the safe area's bottom: NVIDIA's wide view ends at y 410 of 454 (44 px free; the VC's bottom bar is
about 55 px), QC's at 390 of 450. 30 px higher:
```
wide = 328 90 780 290       # NVIDIA (3346, A3, MHS2, Q2)
# wide = 328 60 780 300     # QC (3638, 5092, 5087)
# small = 510 60 420 300    # QC sport / classic view (car 22.12: in sport the ETA sat low too)
# small = 510 90 420 290    # NVIDIA sport / classic view, if needed there too (not lower)
```
Reconnect the phone (the areas are read at its connection). `grep "view areas" /tmp/libcpproxy.log` shows what it got.

### 9.8 A frame rate above 30 (test)
Keep the car's safe areas - copy its file first (one file is read, never both), then add the rate:
```
cp /mnt/ota/wcp/cp_cluster.car.cfg /mnt/ota/app/cp_cluster.cfg
echo "fps = 60" >> /mnt/ota/app/cp_cluster.cfg
```
Reconnect the iPhone. Android Auto (wireless): the same with `aa_cluster720.car.cfg` -> `/mnt/ota/app/aa_cluster720.cfg`,
`fps = 60`, reconnect. Back to 30: delete the `fps` line.

## 10. Android Auto: aa_cluster720.cfg

Android Auto does not read `cp_cluster.cfg`. Its own file is `/mnt/ota/app/aa_cluster720.cfg`: lines `key = number`, `#` starts a
comment.

**Which file is read.** One, never both: yours when it is there (whole), else the car's `/mnt/ota/wcp/aa_cluster720.car.cfg` from the
pack, else the built-in values. Only the A3 has a value of its own there (`safe_h = 270`). Your file counts for Wi-Fi and, from 5.9,
for USB; the car's file only for Wi-Fi.

**The numbers** are pixels of the 1280 x 392 picture that Android Auto draws over Wi-Fi. Over USB the picture is 1440 x 440 and the
unit scales them.

### 10.1 The wide area (5.9)

In the VC's wide view with **Turn card position = Right** (the default) the area is nearly as wide as the picture. Google Maps hangs
its card and the ETA at the right end of it. These keys are read **live**: save the file and look about 2 seconds later.

| Key | Built-in Wi-Fi | Built-in USB | What it moves |
|---|---|---|---|
| `wide_side` | 90 | 200 | the margin at both sides. Higher moves the card to the left |
| `wide_left` | 376 | 510 | the left margin **while the phone's own card shows**. Higher moves the car icon to the right |
| `wide_top` | 0 | 0 | the margin at the top |
| `wide_bottom` | 50 | 50 | the margin at the bottom. Higher lifts the card, the ETA and the car together |

Values that leave less than 300 px across or 100 px up and down are ignored.

### 10.2 The areas for Centre and for the small views (5.9)

Two areas of their own, as CarPlay's `wide` and `small`. Read **live** too. They do not change *Right*.

| Key | What it is |
|---|---|
| `centre_x`, `centre_y`, `centre_w`, `centre_h` | wide view with **Turn card position = Centre** (or Left): left edge, top edge, width, height |
| `small_x`, `small_y`, `small_w`, `small_h` | the small and sport views, whatever the card position is |

Every key works alone; the ones you leave out keep the built-in value. Without `_x` the area is centred. Width and height must be 60 or
more, and the area must fit in the picture; other values are ignored.

Built-in over Wi-Fi: 311 x 262 at the top edge 75 on NVIDIA units (270 high on the A3), 311 x 311 centred on the QC units.

### 10.3 One fixed area (the old way)

Read when the phone connects.

| Key | What it is |
|---|---|
| `safe_w`, `safe_h` | width and height of an area of your own |
| `safe_y` | its top edge, NVIDIA units only; -1 = centred |
| `safe_x` | its left edge |

**Better use 10.2.** One of `safe_w`, `safe_h`, `safe_y` in your file fixes one area for every view and position, and the menu row
*Turn card position* stops working for Android Auto. Up to 5.8.2 they were the only way.

### 10.4 Other keys

| Key | What it is |
|---|---|
| `density`, `margin_w`, `margin_h` | size and crop of the picture asked of the phone (built-in 142, 0, 328). Wi-Fi only |
| `fps` | `30` or `60`, the frame rate asked of the phone. Wi-Fi only. For tests |
| `stable_top`, `stable_bottom`, `stable_left`, `stable_right` | a second set of margins (5.9), live. No use has been found for them yet |
| `hold_ms` | 0 = off (built-in). Keeps the last picture for that many ms when the layout changes (5.9), live. For tests |

### 10.5 Examples

The card further from the right dial, over Wi-Fi:
```
echo "wide_side = 120" > /mnt/ota/app/aa_cluster720.cfg
```

A larger area in the small and sport views only:
```
echo "small_w = 400" > /mnt/ota/app/aa_cluster720.cfg
```

The ETA higher:
```
echo "wide_bottom = 80" > /mnt/ota/app/aa_cluster720.cfg
```

Back to the car's values:
```
rm /mnt/ota/app/aa_cluster720.cfg
```

### 10.6 Good to know

- **Left** is shown as Centre: Android Auto has no left position.
- In the small and sport views the `small_...` area is used. The View button switches it live (5.9).
- Android Auto's logo can appear for a moment when the layout changes. It is part of the phone's own picture.
- 5.9 talks Android Auto 4.3 to the phone. That is what hides the phone's card while the car's own route guidance is on. To go back:
  `touch /mnt/ota/app/aa43_off`, then connect the phone again.
- Checking (with `debug_hook`): `grep "cluster safe box" /tmp/libaaproxy.log`.

- **Other AA switches:**
  - `aa_cluster.daynight`: the AA cluster follows the MMI's day / night (read at connect);
  - `aa_cluster_720_off`: 1080p over Wi-Fi too (the phone then refuses the cluster);
  - `aa_kf_off`: no automatic keyframe requests.

## 11. Related files

| File | Effect |
|---|---|
| `/mnt/ota/app/cp_views_off` | only one view area (the `small` one), no `updateViewArea`. Use it if the cluster stays black at connect |
| `/mnt/ota/app/cp_kf_off` | no automatic keyframe requests on the CarPlay cluster |
| `/mnt/ota/app/cp_card_area_off` | 5.9: no `card_right` / `card_left` areas, always `wide` |
| `/mnt/ota/app/aa43_off` | 5.9: Android Auto as in 5.8.2 |
| `/tmp/cp_view` | written by the HMI (AltScreen.jar) on each View-button press: `wide` / `small`; no file = small. The 3346 writes it only after the first press after a boot |
| Addons -> Cluster -> Turn card position | picks `url_left` / `url_centre` / `url_right` |
| Addons -> Cluster -> Route guidance on cluster | on: `url_rgi` |
