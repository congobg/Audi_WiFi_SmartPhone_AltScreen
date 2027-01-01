# US cars converted to EU firmware ("variant conflict")

For cars imported from the US whose MMI now runs European (ER) firmware, but whose unit is still coded as USA.

## Is this your case?

- The red menu shows an **ER** train, for example `MHI2Q_ER_AUG22_P5092`.
- The install card is refused before anything is installed:

  > Variant conflict! Main unit variant: **USA**. Metainfo variant: **ROW EUROPE**

If your train has **US** in its name (for example `MHI2Q_US_AUG22_P5087`), use the US pack from 5.9 instead. This page is not for you.

## Before you start

- The pack must match your train exactly. This edit changes the region check only. **Never edit `SupportedTrains`** to force a pack onto another train.
- Tested on one car so far: Audi A4 B9 2017, Virtual Cockpit, `MHI2Q_ER_AUG22_P5092` (MU 1329), pack 5.9. Other trains and packs are not tested.
- You do this at your own risk.

## The edit

1. Unzip the pack for your train to the root of a FAT32 SD card.
2. Open `metainfo2.txt` in a plain text editor (not Word).
3. Find the **second** `[common]` section, the one with `vendor = "Audi-MIB.bg"`. Do not touch the first one or any `[Signature]` section.
4. Change the region and add the two US variants. For an MHI2Q pack:

   Before:

   ```
   region = "RoW"
   region2 = "Europe"
   variant = "FMQ-*-*-EU-AU-*"
   variant2 = "QC2-*-*-EU-AU-*"
   ```

   After:

   ```
   region = "RoW"
   region2 = "USA"
   variant = "FMQ-*-*-EU-AU-*"
   variant2 = "QC2-*-*-EU-AU-*"
   variant3 = "FMQ-*-*-US-AU-*"
   variant4 = "QC2-*-*-US-AU-*"
   ```

   Keep `region = "RoW"` as it is. In issue #12 a user changed every region to USA, and the unit reported a wrong signature.
5. Save, eject the card properly and install as described in [INSTALL.md](INSTALL.md).

The title should now read **Smartphone Addon** with the choice **Standard**. If the unit still shows a conflict or a signature error, choose **Cancel** and open an issue with a photo. Do not try other values.

## Make the uninstall card too

`SD_UNINSTALL.zip` has the same region lines, so it may be refused as well. In its second `[common]` section:

- change `region2 = "Europe"` to `region2 = "USA"`
- add `variant4 = "QC2-*-*-US-AU-*"` below `variant3`

The edited uninstall card has **not been tested in a car yet**. Keep it apart from the install card.

## Updates

A new version of the pack needs the same edit again, unless its `metainfo2.txt` already lists USA.
