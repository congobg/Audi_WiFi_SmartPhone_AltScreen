# First connection after install (wireless CarPlay / Android Auto)

After the Smartphone add-on is installed, connect the phone once from a clean
start. The add-on gives the car a new wireless identity, and an old pairing
left on the phone or in the car gets in the way.

## Before you start

- In the MMI, Wi-Fi is switched on.
- The MMI is not connected to another Wi-Fi network (home router, a phone's
  hotspot). One radio does both jobs, and the phone may drop off.
- On the iPhone, Personal Hotspot and airplane mode are off.
- No other phone is connected to the car over Bluetooth or Wi-Fi. Switch
  Bluetooth and Wi-Fi off on any other phone in the car.

## 1. Forget the phone in the car

In the MMI, delete the phone from the list of paired devices.

## 2. Forget the car on the phone

- **iPhone:** Settings > Bluetooth > (i) next to the car > Forget This Device.
  Also Settings > General > CarPlay > the car > Forget This Car.
- **Android:** Settings > Bluetooth > the car > Forget (or Unpair).
  Also Android Auto settings > Previously connected cars > Forget all cars.
- If you ever joined the car's Wi-Fi by hand, forget that Wi-Fi network on
  the phone too.

Menu names differ a little between phone models and versions.

## 3. Pair again

Pair the phone with the car over Bluetooth, then accept the CarPlay or
Android Auto prompt on the phone.

The car asks the phone to join its Wi-Fi by itself. Do not join the car's
Wi-Fi by hand.

## If it does not connect (5.9)

Open **Addons > Wireless > Wireless status**. It says in one sentence what is in
the way and what to do. **Status - the checks** below it shows every step.

![Three examples of the Wireless status text](../Pictures/Settings_Addons_Wireless_Status.png)

All messages: [SETTINGS_v5.9.md](SETTINGS_v5.9.md#wireless-status).

## When to repeat this

- **If `/mnt/ota/wcp` is ever deleted.** The car's wireless identity is kept
  in `/mnt/ota/wcp/pair`. Without it the car makes a new identity at the next
  start, and the phone's old pairing no longer matches. Repeat steps 1 to 3.
- An update, a reinstall or an uninstall of the add-on keeps `/mnt/ota/wcp`.
  Nothing needs repeating.
