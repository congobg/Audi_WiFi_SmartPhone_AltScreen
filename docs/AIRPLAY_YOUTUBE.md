# AirPlay and YouTube on the MMI (5.9)

Two parts, new in 5.9.

> **🧪 Both are experimental.**
> YouTube needs internet, and a lot of it. AirPlay might have issues during calls. Feel free to report problems, but fixes for these two go to the backlog for next year.

> **⚠️ For use while parked.**
> The mod does **not** switch the picture off when the car moves. Do not watch or operate AirPlay or YouTube while driving. In many countries a video the driver can see is illegal. You are responsible for how you use it.

Both have their own entry in the main menu and their own page under **Addons** (see [SETTINGS_v5.9.md](SETTINGS_v5.9.md)). A part you do not want can be switched off under **Addons → Modules**.

---

## AirPlay: the iPhone's screen on the MMI

![Main menu with AirPlay](../Pictures/AirPlay_Main_Menu.png)

### Use it

1. Switch **Addons → AirPlay → AirPlay on** on. It stays on after a restart.
2. Connect the iPhone to the car's Wi-Fi. With wireless CarPlay it already is.
3. On the iPhone open **Control Centre → Screen Mirroring** and choose the car. It is listed with the car's Bluetooth name.
4. To end it: **Stop Mirroring** on the iPhone.

![Picking the car under Screen Mirroring on the iPhone](../Pictures/AirPlay_Start.gif)

### Good to know

- CarPlay stays connected in the background and comes back when you stop.
- The car's own volume bar shows over the picture.
- MENU, BACK and the other keys leave the picture. The **AirPlay** entry in the main menu brings it back.
- The main menu entry says how it stands: *on*, *picture*, *sound only* or *connect again*.
- No picture, or only sound? Stop mirroring on the iPhone and choose the car again under **Screen Mirroring**. The AirPlay button inside an app sends only the sound.
- On 800 pixel wide screens (A3 family, Q2, MHS2) **Picture size: Video** makes 16:9 films larger.
- The track and its cover show on the instrument cluster.

### Known limits

- A phone call while the iPhone mirrors its screen can stay on the iPhone instead of the car. Stop mirroring for the call. This is known and on the backlog for next year.

---

## YouTube: its own app on the MMI

![Main menu with YouTube](../Pictures/YouTube_Main_Menu.png)

This is YouTube's own TV page, shown by Google's Cobalt engine. No phone is needed.

### What it needs

- **Internet on the MMI, and a lot of it**, over a Wi-Fi network or the car's own SIM. Video uses up a mobile data plan quickly. Without it the main menu says *YouTube: no internet*, and it starts by itself when the connection is there.
- **An account is optional.** Search and many clips work without one, but some clips do not play. To sign in, scan the code on the screen with your phone, or open `yt.be/activate` and type the short code.

![Sign-in page, the codes covered](../Pictures/YouTube_Sign_In.png)

*The codes are covered in this picture. Never post yours: a code that still works can link someone else's account to your car.*

### Controls

![Search results](../Pictures/YouTube_Search.png)

| Control | Does |
|---|---|
| Turn the knob | left and right in a row; back and forward in time while a clip plays |
| Push the knob up, down, left, right | move in that direction |
| Press the knob | OK |
| The two function keys next to the knob | up and down |
| Touchpad, mode *Cursor* | moves the ring; knob press or double tap clicks |
| Touchpad, mode *D-pad* | four directions |
| BACK | one step back |
| BACK, held | ends YouTube |
| `<<` `>>` on the steering wheel | previous / next clip; held: back / forward in time |

### Good to know

- Another MMI screen leaves the picture, and the sound goes on. The **YouTube** entry brings it back.
- The title of the clip shows in the MMI's bottom line and on the instrument cluster.
- A clip pauses for a call and goes on after it.
- CarPlay or Android Auto music and YouTube share one sound channel. The last one you start gets it.
- Clips are shown at up to 480p, which fits the MMI's screen.
- *YouTube: engine missing* means the engine did not fit or was not in the pack. It needs about 37 MB of free space in `/mnt/ota`.

### Known limits

- Protected clips (films with copy protection) do not play.
- YouTube can take much processor time. If the MMI gets slow, hold BACK to end it.
- After an Android Auto navigation announcement the MMI can go to the radio. Pick YouTube again.
- YouTube is a trademark of Google. This is not a Google product, and Google can block it at any time.

---

## Both together

AirPlay and YouTube do not run at the same time. Starting one ends the other.

## Tested on

| Part | Trains |
|---|---|
| AirPlay | 3638, 5092, 3346, 5089 |
| YouTube | 3638, 3346, 5089 |

If something does not work, tick the logs first and send them with your report: [LOGGING_v5.9.md](LOGGING_v5.9.md).
