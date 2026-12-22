# cp_cluster.cfg - CarPlay cluster tuning (v5.7 #123)

`/mnt/ota/app/cp_cluster.cfg` is an optional text file. It tunes the CarPlay map on the virtual cockpit (VC) without a
rebuild:
- where the iPhone may put its own items (Apple's turn card, the ETA) in each VC view, the **safe areas**;
- the animation when the View button switches the view;
- which **scene** the iPhone draws on the cluster (the scene URLs).

Without the file everything uses the built-in values below. **CarPlay only**: Android Auto does not read this file
(section 10).

**The car's file (5.8 #5).** The pack also carries the car model's values: `/mnt/ota/wcp/cp_cluster.car.cfg`, the
same format. **One file is read, never both:**
1. `/mnt/ota/app/cp_cluster.cfg` when it is there - yours, whole (the car's file is not read then);
2. else the car's file from the pack;
3. else the built-in values.

The car's files are in the repository: `mhi2\cluster\<car>.cfg` (NVIDIA) and `mhi2q\cluster\<car>.cfg` (QC); the train's
`CLUSTER=` in `train.cfg` picks one:

| Car file | Trains | Values |
|---|---|---|
| `A3.cfg` (NVIDIA) | 5089, 5107, 4203, 1622 | `wide = 328 90 780 290` - the ETA row 30 px higher (car 19.12) |
| `A4.cfg` (NVIDIA) | 3346, 3347 | none yet (the built-in ones) |
| `A4.cfg` (QC) | 3638, 5092, 5087 | `wide = 328 60 780 300` (5.8 #25), `small = 510 60 420 300` (5.8 #26) - the ETA row 30 px higher in both views (car 22.12, 3638) |
| `Q2.cfg` (NVIDIA) | 5088 | none yet |
| `default.cfg` (NVIDIA) | 2035 (MHS2, the car not known) | none |

To tune a car: copy its file to `/mnt/ota/app/cp_cluster.cfg` and edit the copy (`cp /mnt/ota/wcp/cp_cluster.car.cfg
/mnt/ota/app/cp_cluster.cfg`), reconnect; `rm /mnt/ota/app/cp_cluster.cfg` = back to the car's values. Values that
work for a car go into its file in the repository and ship with the next build. Which file was read:
`grep "cluster cfg: /" /tmp/libcpproxy.log` -> `(the car's values, from the pack)` or `(yours - the car's ... not read)`.

Read by libcpproxy in `dio_manager` (the CarPlay receiver): `cluster_scene.c` (`cfg_load`) and `hook_server_info.c`
(`cfg_area`). From 5.7 #123 (`5b2ace9`, tag `v5.7-123`), on every train with AltScreen: QC 3638, 5092; NVIDIA 3346,
5089, 4203, 2035, 5088. Car-tested 18.12.2026 on an NVIDIA unit with the built-in values ("it works very good").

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
| `view_anim_ms` | 0 - 5000 | `250` | `250` | how long (ms) the iPhone animates the move when the View button switches the view |
| `fps` | 1 - 60 | not set: `30` (the main display's maxFPS, cloned) | same | 5.8 #11: the cluster's frame rate the iPhone is offered (`maxFPS` in `/info`); NVIDIA: vidcp's stream rate too. For tests above 30 |
| `url_left` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=leftAligned&showSpeedLimit=no` | same | the scene for Turn card position **Left** |
| `url_centre` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=topAligned&showSpeedLimit=no` | same | **Centre** |
| `url_right` | URL | `maps:/car/instrumentcluster?showETA=yes&maneuverLayout=rightAligned&showSpeedLimit=no` | same | **Right**, and when no position was ever chosen |
| `url_rgi` | URL | `maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no` (5.8 #4; before: `maneuverLayout=no`) | same | the scene with **Route guidance on cluster on** (map only - the car's own box shows the turn; no ETA) |
| `url_initial` | URL | `maps:/car/instrumentcluster` | same | the first scene the iPhone is given when it connects, with Route guidance on cluster off (the position's URL follows when the cluster picture starts) |

Note that the key is spelled `url_centre`, not `url_center`.

## 3. Safe areas: `wide`, `small`

The cluster picture the iPhone draws is **1440 x 450** pixels on QC and **1440 x 454** on NVIDIA. `x y` is the
top-left corner of the area, `w h` its size, all in those pixels. The map always fills the whole picture. The safe area
is only where the iPhone places its own items: the turn card, the ETA and, for Apple Maps, the car's position.

- **Wide view** (the full map): the built-in 780 px (x 328 - 1108) is LuKa's calibration. It keeps the card clear of
  the VC's small gauges at both edges (x < 328 and x > 1112).
- **Small view** (sport / classic): the VC shows only the middle of the picture, so the area stays in the middle
  (x 510 - 930, as before #123).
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
- `url_rgi` has `maneuverLayout=topAligned` from 5.8 #4 (LuKa's map-only URL). With `no` the iPhone picks the layout
  from the safe area's width and in the wide view (780 px) kept a side column free with no card in it: car 19.12 (A3,
  Waze, RGI on) the map's car sat left of the middle, the small view was centred. `topAligned` takes no width - centred
  in both views (tried first with `url_rgi` in this file: "this centered it"). The URL before: example 9.5.
- **Centre with Apple Maps: no ETA** (car 22.12.2026, A4 QC; Left / Right show it; seen before 5.8 #25 / #26, so not
  the safe areas). The phone takes the Centre URL (`scene: showUI rgi=0 card=centre ... status=0`) with `showETA=yes`,
  as Left / Right - Apple Maps' own centre layout leaves the ETA out. Waze showed it in Centre (A3, 19.12).

## 6. When it takes effect

| What | Read |
|---|---|
| `wide`, `small`, `fps` | when the iPhone connects (its `/info` request) - each USB plug-in, each wireless session (NVIDIA: vidcp takes `fps` when dio_manager starts - also once per connection) |
| URLs, `view_anim_ms` | at each start of the cluster picture (each connection) |

So after changing the file: **reconnect the iPhone** (USB: unplug and plug in; wireless: Bluetooth off / on on the
iPhone; or reboot the MMI). Nothing is read in the middle of a session, except the View button's switch.

## 7. Putting it on the unit

- **From the shell:**
  ```
  echo "wide = 200 90 1040 320" > /mnt/ota/app/cp_cluster.cfg
  echo "view_anim_ms = 400" >> /mnt/ota/app/cp_cluster.cfg
  cat /mnt/ota/app/cp_cluster.cfg
  ```
- **From an SD card:** put `cp_cluster.cfg` (or `cp_cluster.cfg.txt`, handy on Windows) into a folder `flags` on the
  card. `Smartphone.sh install` copies it, and so does `sh /mnt/ota/app/Smartphone.sh flags` without a reinstall
  (prints `set   cp_cluster.cfg (n lines) - CarPlay cluster tuning ...`). Windows line ends are removed on the way.
- **Remove:** `rm /mnt/ota/app/cp_cluster.cfg`, then reconnect - back to the car's values (from 5.8 #5; before: the
  built-in values).
- `sh /mnt/ota/app/Smartphone.sh check` lists it with the other control files that are set.

## 8. Checking what was used

With `touch /mnt/ota/app/debug_hook` (a DEBUG_LOG=1 build), in `/tmp/libcpproxy.log`:

| Command | Shows |
|---|---|
| `grep "cluster cfg" /tmp/libcpproxy.log` | what was read from the file, one line per key (`cluster cfg:   wide = 200 90 1040 320`) and the skipped ones; logged when the file changed |
| `grep "fps" /tmp/libcpproxy.log` | 5.8 #11: `cluster cfg:   fps = 60`, `CopyServerInfo: cluster maxFPS 60 (cluster cfg fps)`, NVIDIA `presenter_start: vidcp stream rate 60 fps`; NVIDIA `grep StreamConfigure /tmp/vidcp.log` -> `@ 60.00fps`. The rate the phone really sends: `grep "presenter: sent" /tmp/libcpproxy.log` twice, 10 s apart |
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

### 9.5 Route guidance on cluster on: the URL before 5.8 #4
LuKa's map-only URL (`topAligned`) is built in from 5.8 #4. The old one, if ever wanted back (in the wide view it
leaves the map's car left of the middle while RGI is on):
```
url_rgi = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=no&showSpeedLimit=no
```
On a build before 5.8 #4 the fix is the other way round: `url_rgi = maps:/car/instrumentcluster/map?showETA=no&maneuverLayout=topAligned&showSpeedLimit=no`.

### 9.6 A slower switch between the views
```
view_anim_ms = 600
```

### 9.7 The ETA row higher (RGI off)
From 5.8 #5 the A3's car file has the NVIDIA line below (car-tested 19.12); from 5.8 #25 / #26 the QC A4's car file has
the two QC lines (car 22.12, 3638). The ETA sits at the safe area's bottom: NVIDIA's wide view ends at y 410 of 454 (44 px free; the VC's bottom bar is
about 55 px), QC's at 390 of 450. 30 px higher:
```
wide = 328 90 780 290       # NVIDIA (3346, A3, MHS2, Q2)
# wide = 328 60 780 300     # QC (3638, 5092, 5087)
# small = 510 60 420 300    # QC sport / classic view (car 22.12: in sport the ETA sat low too)
# small = 510 90 420 290    # NVIDIA sport / classic view, if needed there too (not lower)
```
Reconnect the phone (the areas are read at its connection). `grep "view areas" /tmp/libcpproxy.log` shows what it got.

### 9.8 A frame rate above 30 (test, 5.8 #11)
Keep the car's safe areas - copy its file first (one file is read, never both), then add the rate:
```
cp /mnt/ota/wcp/cp_cluster.car.cfg /mnt/ota/app/cp_cluster.cfg
echo "fps = 60" >> /mnt/ota/app/cp_cluster.cfg
```
Reconnect the iPhone. Android Auto (wireless): the same with `aa_cluster720.car.cfg` -> `/mnt/ota/app/aa_cluster720.cfg`,
`fps = 60`, reconnect. Back to 30: delete the `fps` line.

## 10. Android Auto

`cp_cluster.cfg` is read only by the CarPlay side; Android Auto's cluster runs in `gal` (libaaproxy) and does not read
it. What Android Auto has:

- **`/mnt/ota/app/aa_cluster720.cfg`.** It is read only for **wireless** Android Auto, where the cluster is offered at
  1280 x 720; a USB session (1080p) uses the built-in values.
  - **The car's file (5.8 #6), as CarPlay's:** the pack carries `/mnt/ota/wcp/aa_cluster720.car.cfg` (repository:
    `mhi2\cluster\<car>.aa.cfg`, `mhi2q\cluster\<car>.aa.cfg`, the same `CLUSTER=` as CarPlay). One file is read,
    never both: `aa_cluster720.cfg` when it is there (whole), else the car's, else the built-in values. No car has AA
    values yet, except (5.8 #7) A3: `safe_h = 270` (car 19.12 "looks ok"; 200 = the ETA ~60 px higher, 100 = mid-screen).
    Found on the A3 (Google Maps, Wi-Fi): `safe_w = 1000` moves the turn card to the right of the box; `safe_w = 100`
    keeps it centred but too narrow for its text. To tune: `cp /mnt/ota/wcp/aa_cluster720.car.cfg
    /mnt/ota/app/aa_cluster720.cfg`, edit, reconnect wireless AA. Log: NVIDIA `grep "wireless session"
    /tmp/libaaproxy.log` ends `(aa_cluster720.cfg)` or `(the car's aa_cluster720.car.cfg)`; QC
    `grep "720p cluster" /tmp/libaaproxy.log` -> `720p cluster: the values of <file>`.
  - Format: lines `key = number`.
  - Keys: `density`, `margin_w`, `margin_h`, `safe_w`, `safe_h`, and on NVIDIA (5.8 #2) `safe_y` - the safe box's top
    edge in the 1280 x (720 - margin_h) picture, -1 = centred.
  - `fps` (5.8 #11): `30` or `60` - Android Auto knows only these two (anything else ignored, logged); the cluster's
    frame rate asked of the phone; NVIDIA: vidaa's stream rate too. Not set: 30 as before. Log: NVIDIA `wireless
    session: cluster at 60 fps (...)` and `cluster advertises: ... fps=1` (1 = 60, 2 = 30); QC `720p cluster: fps = 60 (...)`.
  - Built-in values: density 142 (0 = the main display's), margin_w 0, margin_h 328 (the phone's picture cropped to
    1280 x 392), and a safe box of 311 x 311 (NVIDIA from 5.8 #2: 311 x 262 at y 75).
  - Log: `grep "720p cluster" /tmp/libaaproxy.log` (QC) or `grep "wireless session" /tmp/libaaproxy.log` (NVIDIA).
- **The safe box (5.8 #2).** Google Maps puts its turn card at the box's top and its ETA at the box's bottom.
  - NVIDIA (3346, A3, MHS2, Q2): centred across; its **top at 85** in the 1440 x 440 picture (USB) / **75** at 720p, its
    height **295 / 262** - the bottom 60 / 55 px stay free for the VC's own bottom bar (altitude, street, compass).
    Before 5.8 #2 it was 350 x 350 / 311 x 311, centred and pushed 40 / 35 px down: its bottom 5 / 6 px above the
    picture's end, the ETA under the VC's bar (car 18.12). Over Wi-Fi `safe_y` / `safe_h` move it (the bottom =
    `safe_y + safe_h`); over USB the built-in values only.
  - QC (3638, 5092): 350 x 350 / 311 x 311 centred (45 / 40 px free at the bottom); only its size can be set.
  - Log (`debug_hook`, NVIDIA): `grep "cluster safe box" /tmp/libaaproxy.log` -> `... picture 1280x392, top 75 bottom 55
    left 484 right 484`.
- **No turn card position, no View-button switch.** The AA cluster protocol has no `maneuverLayout`: Google Maps lays
  out its cluster itself. A new safe box in the middle of a session would need a UiConfig update. Upstream found
  that changing the AA cluster's theme that way drops the AA session about 2 s later, so a per-view box could only be
  fixed when the phone connects.
- **Other AA switches:**
  - `aa_cluster.daynight`: the AA cluster follows the MMI's day / night (read at connect);
  - `aa_cluster_720_off`: 1080p over Wi-Fi too (the phone then refuses the cluster);
  - `aa_kf_off`: no automatic keyframe requests.

## 11. Related files

| File | Effect |
|---|---|
| `/mnt/ota/app/cp_views_off` | one view area as before #123 (the `small` area), no `updateViewArea`. Use it if the cluster stays black at connect |
| `/mnt/ota/app/cp_kf_off` | no automatic keyframe requests on the CarPlay cluster |
| `/tmp/cp_view` | written by the HMI (AltScreen.jar) on each View-button press: `wide` / `small`; no file = small. The 3346 writes it only after the first press after a boot |
| Smartphone menu -> Turn card position | picks `url_left` / `url_centre` / `url_right` |
| Smartphone menu -> Route guidance on cluster | on: `url_rgi` |

More: `claude/test_cluster_views.md` (car test part 20), `claude/issue_log_v57.md` (#123), `docs\FIXES.md` 5.7 #123.
