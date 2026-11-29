# iPod Firmware Flasher

**Restore a click-wheel iPod from Linux. No iTunes, no macOS, no terminal.**

A GTK4/libadwaita app (packaged as a Flatpak) that takes an iPod classic / video / nano 1G–3G / mini whose storage has been replaced — typically an [iFlash](https://www.iflash.xyz/) SD adapter with a blank card — and brings it back to a booting, syncable iPod. Once it works, the same app **backs it up, restores it, checks the card's health, and shows what's on it**.

It exists because in September 2026 the "official" ways stopped working: Finder on macOS 26/27 says *"software for this iPod is not currently available"*, `idevicerestore` can't talk to these devices at all, and every guide on the internet assumes iTunes. It turns out a click-wheel iPod in **Disk Mode** is just a USB disk, and the "restore" iTunes does is nothing more than a specific partition layout plus a raw firmware image. That, we can do ourselves.

## What it does

1. **Detects the iPod and tells you what state it's in** — Disk Mode (flashable), DFU (black screen, *not* flashable on Linux), recovery, "on USB but no disk yet", or nothing — by reading USB sysfs and asking UDisks2. It updates live and shows the exact button combo to get to the next state.
2. **Gets the firmware** — downloads the last firmware Apple published for your model straight from Apple's CDN (still live as of 2026‑09‑07), verifies the SHA‑1, and pulls the raw `Firmware-N.x.y.z` image out of the `.ipsw`. Or you hand it a file.
3. **Flashes** — unmounts, writes an MBR with the two-partition layout the boot ROM expects (p1 type `0x00` for firmware, p2 FAT32), has the kernel re-read the table, formats p2, writes the image to p1, **reads it back and checks the hash**, syncs, ejects.
4. **Never needs root in a terminal** — every privileged step goes through [UDisks2](https://www.freedesktop.org/wiki/Software/udisks/) over D‑Bus, so the desktop shows one normal password prompt (polkit) and the app never runs as root. That's also what makes it work inside a Flatpak sandbox.
5. **Explains the iPod** — a built-in reference of every screen (red X, folder icon, "Charging, Please Wait", "Do Not Disconnect"…), what it means, and what to press.

Three tabs:

| Tab | For | What it does |
|---|---|---|
| **Flash** | a blank or broken iPod | the six-step wizard above; pick model **and firmware version** (23 verified builds), or any local `.ipsw` / `Firmware-*` image |
| **Maintain** | a working iPod | **Backup** (MBR + raw firmware partition + every file on the music volume + manifest), **Restore** from such a backup onto a blank card, **Health check** (sequential read scan for errors / stalls / disconnects, optional 256 MB write-and-read-back test on the music volume), and a per-model **Rockbox** guide |
| **Library** | a synced iPod | read-only iTunesDB browser: search, playlist filter, export M3U/CSV, and a check for tracks whose files are missing and files the database has forgotten (orphans) |

## Supported models

Anything that boots Apple's classic "iPod OS" from a raw firmware partition. The catalog below lists every build Apple still serves per model.

| Model | Versions available | Newest download → inner image | Status |
|---|---|---|---|
| iPod classic (6th gen, 2008), 120 GB, model A1238, thin body | 2.0.1, 2.0 | `iPod_33.2.0.1.ipsw` → `Firmware-33.9.0.1` (93.5 MB) | **Tested** — the project was built on this one (iFlash Solo, 128 GB SD) |
| iPod classic (7th gen, Late 2009), 160 GB thin, model A1238 | 2.0.4, 2.0.3, 2.0.2 | `iPod_35.2.0.4.ipsw` → `Firmware-35.9.0.4` (93.6 MB) | same layout, untested |
| iPod classic (6th gen, 2007), 80 GB thin / 160 GB thick, model A1238 | 1.1.2, 1.1, 1.0.3, 1.0.1 | `iPod_24.1.1.2.ipsw` → `Firmware-24.9.1.2` (92.9 MB) | same layout, untested |
| iPod (5th gen, video), 30 GB | 1.3, 1.2.1 | `iPod_13.1.3.ipsw` → `Firmware-13.6.3` (13.9 MB) | same layout, untested |
| iPod (5th gen, video), 60 GB | 1.3, 1.2.1 | `iPod_20.1.3.ipsw` → `Firmware-20.6.3` (13.9 MB) | same layout, untested |
| iPod (5.5 gen, Late 2006 video), 30 GB / 80 GB | 1.3, 1.2.1 | `iPod_25.1.3.ipsw` → `Firmware-25.6.3` (13.9 MB) | same layout, untested |
| iPod nano (3rd gen, 'fat nano'), 4 GB / 8 GB | 1.0.1 | `iPod_26.1.0.1.ipsw` → `Firmware-26.9.0.1` (91.9 MB) | same layout, untested |
| iPod nano (2nd gen), 2 GB / 4 GB / 8 GB (variant A) | 1.1.3 | `iPod_19.1.1.3.ipsw` → `Firmware-19.8.1.3` (24.2 MB) | same layout, untested |
| iPod nano (2nd gen), 2 GB / 4 GB / 8 GB (variant B) | 1.1.3 | `iPod_29.1.1.3.ipsw` → `Firmware-29.8.1.3` (24.2 MB) | same layout, untested |
| iPod nano (1st gen), 1 GB / 2 GB / 4 GB (variant A) | 1.3.1 | `iPod_14.1.3.1.ipsw` → `Firmware-14.5.3.1` (22.9 MB) | same layout, untested |
| iPod nano (1st gen), 1 GB / 2 GB / 4 GB (variant B) | 1.3.1 | `iPod_17.1.3.1.ipsw` → `Firmware-17.5.3.1` (22.9 MB) | same layout, untested |
| iPod mini (2nd gen), 4 GB / 6 GB | 1.4.1 | `iPod_7.1.4.1.ipsw` → `Firmware-7.2.6.1` (4.5 MB) | same layout, untested |
| iPod mini (1st gen), 4 GB (variant A) | 1.4.1 | `iPod_3.1.4.1.ipsw` → `Firmware-3.2.6.1` (4.5 MB) | same layout, untested |
| iPod mini (1st gen), 4 GB (variant B) | 1.4.1 | `iPod_6.1.4.1.ipsw` → `Firmware-6.2.6.1` (4.5 MB) | same layout, untested |

All 23 builds were downloaded, SHA-1 hashed and inspected on 2026-09-07/08; the hashes ship in the app and every download is verified against them. Apple now returns 403 for classic 1.0 / 1.0.2 and nano 1G 1.3, so those are absent.

Not supported: iPod touch (that's iOS — use `idevicerestore`), nano 4G and later, shuffle, and the 2001–2004 Mac-formatted (HFS+) iPods.

If you flash one of the "untested" models successfully, please open an issue so the catalog can be marked.

### Custom firmware (RepriseOS, RevisionOS)

Two community projects add features on top of Apple's firmware for the **iPod classic 6G / 6.5G / 7G** only:

| Project | Hardware / storage | Install |
|---|---|---|
| [RepriseOS](https://github.com/RepriseOS/repriseos) | classic 6G / 6.5G / 7G, FAT32 or clean HFS+ | RepriseOS Installer (macOS, Windows, Linux) |
| [RevisionOS](https://github.com/aurelian-th/ipod-things) (builds on RepriseOS and RevolaOS) | classic 6G / 6.5G / 7G, FAT32 only | RevisionOS Installer (macOS, Windows, Linux) |

Both use Apple's `iPod_38.2.0.5.ipsw` (which you supply; this app does not download it). The iPod's currently installed Apple firmware may be older. Stock Apple firmware stays on the device: hold **Menu** at boot to get it.

How this app fits:

* **This app prepares the iPod; the project's installer does the custom install.** The installers flash over DFU using a BootROM exploit. This app cannot do DFU on Linux, and a Flatpak cannot either, so run the installer on the host.
* Typical order: **Back up** (Maintain tab) → **Flash** stock Apple firmware if the card is blank (FAT32, which is what this app creates) → boot once → run the project's installer.
* **Flashing or restoring with this app erases the music volume**, including `/osos-cfw.bin`, `/cfw-loader.bin` (RepriseOS) or `/Revola/` (RevisionOS). Reinstall the custom firmware afterwards. Never copy a RepriseOS companion between iPods; it is personalised per device.
* An iFlash card only replaces the storage; the iPod's NOR flash and identity are unchanged, which is what the installers rely on.
* A step-by-step version is in the app under **Maintain → Custom firmware**.

**Not verified:** I have not run either installer on a real iPod. This section follows the two projects' own documentation. The classic 6G (2007 80 GB / thick 160 GB) also lacks the Mikey accessory chip, so inline remote and microphone support stay absent whatever firmware is installed.

## Install

### Flatpak (recommended, works on Bazzite / Silverblue / any distro)

One paste, no clone (needs `flatpak`, `curl` and `unzip`):

```sh
curl -fsSL https://raw.githubusercontent.com/mscproductions23/ipod-flasher/main/bootstrap.sh | bash
flatpak run com.musicandsoundcollage.IpodFlasher
```

It downloads the source zip, installs the GNOME 50 runtime, builds and installs for your user.

`build-flatpak.sh` uses `flatpak-builder` if your host has it, otherwise the `org.flatpak.Builder` Flatpak — so it works on immutable distros without layering anything.

Permissions the Flatpak asks for and why:

| finish-arg | why |
|---|---|
| `--system-talk-name=org.freedesktop.UDisks2` | partitioning, formatting, mounting, and raw block-device fds via polkit |
| `--filesystem=/run/media`, `--filesystem=/media` | reading/writing the iPod's music volume once UDisks2 has mounted it (backup, restore, library) |
| `--share=network` | downloading firmware from Apple |
| `--socket=wayland`, `--socket=fallback-x11`, `--share=ipc`, `--device=dri` | it's a GTK app |

No `--device=all`, no `--filesystem=host`. USB state is read from `/sys`, which Flatpak already exposes read-only. Files you pick come through the portal.

### From source (no Flatpak)

Needs Python ≥ 3.10, PyGObject, GTK 4, libadwaita ≥ 1.5, and `udisks2` running (it is, on any desktop).

```sh
./run-dev.sh
```

### Try it without an iPod

```sh
./run-dev.sh --simulate /tmp/fake-card.img
```

This creates a 2 GiB sparse image that plays the role of the SD card. Every step — including the MBR write, format, firmware write, and verification — runs against the file, so you can see the whole flow with no hardware and no password prompt.

## Using it

1. **Get the iPod into Disk Mode**: toggle Hold on/off → hold **Menu + Center** until it restarts → immediately hold **Center + Play/Pause** until the *Disk Mode* checkmark appears → plug in USB. The status card turns green and shows `/dev/sdX`, its size and sector size.
2. **Pick the model** and click *Download*, or *Choose file…* for an `.ipsw` / `Firmware-*` you already have.
3. **Review** the target disk and the partition plan. Flip the "I understand this erases everything" switch.
4. **Erase and flash.** Enter your password in the system prompt. Takes 10–30 s on a decent card.
5. Unplug, hold **Menu + Center**, watch the Apple logo. First boot creates `Calendars/ Contacts/ Notes/ Recordings/` dated 2000‑01‑01 on the music volume — that's the sign everything worked.
6. Sync with Finder, iTunes, or on Linux `gtkpod` / Rhythmbox.

### Maintain tab

* **Back up** → pick a folder → the app creates `ipod-backup-<serial>-<date>/` with `mbr.bin`, `firmware.img` (the whole raw firmware partition), `data/` (every file from the music volume, timestamps kept) and `manifest.json` (device identity, sizes, SHA-1 of the firmware partition, library summary). Restoring reuses the flash pipeline: rebuild layout → write firmware partition → format → copy files back.
* **Health check** → *quick* reads the first and last GiB plus 32 samples across the card (~1 min); *full* reads everything. Every 8 MiB read is timed; anything over 2 s is a stall, `EIO` is a read error, `ENODEV` means the iPod dropped off USB — the exact symptom the microSD-in-adapter card produced. The write test writes a 256 MB temporary file to the music volume, forces it out of the page cache, reads it back and compares hashes, then deletes it.
* **Rockbox** → tells you which route your model needs. Short version: classic 6G/7G = flash the *specific* Apple version Rockbox wants (this app can now do that), then `mks5lboot` over DFU on the host; 5G/5.5G/mini/nano 1G = `ipodpatcher` firmware-partition patch.

### Library tab

Mounts the music volume read-only, parses `iPod_Control/iTunes/iTunesDB`, and lists every track. It never writes: the 2007+ classics and nano 3G+ checksum the database with a per-device key (hash58/hash72), and a bad write means "Use iTunes to restore". Exports (M3U with real paths, CSV with all fields) and the missing/orphan check are the useful bits before or after a resync.

## The manual method (what the app automates)

Kept here because it's the thing to fall back on, and because it documents *exactly* what the app writes. These are the real commands from the session that succeeded; adapt `/dev/sdb` and the file names.

```sh
# 0. iPod in Disk Mode, plugged in. Find it:
lsblk                                  # the ~116 GiB "RM 1" device is the iPod

# 1. Firmware. Apple still serves it.
cd ~/Downloads
curl -LO https://secure-appldnld.apple.com/iPod/SBML/osx/bundles/061-5740.20081111.ZaU7Y/iPod_33.2.0.1.ipsw
sha1sum iPod_33.2.0.1.ipsw             # 0d4957f703464b64899d036d9d3ca7bcd6978030
mkdir -p ipod_fw && unzip -o iPod_33.2.0.1.ipsw -d ipod_fw
ls -l ipod_fw                          # Firmware-33.9.0.1  (93,515,776 bytes) + manifest.plist

# 2. Partition. NOTE the sector size fdisk reports; iFlash cards are often 4096.
sudo umount /dev/sdb*                  # ignore "not mounted"
sudo fdisk /dev/sdb
#   o            new empty DOS label (if there is junk)
#   n p 1 <Enter> +128M     firmware partition (image is 94 MB; 64 MB is NOT enough)
#   t 1 0                   type 0x00 "Empty"  (fdisk warns; that's expected)
#   n p 2 <Enter> <Enter>   the rest
#   t 2 c                   W95 FAT32 (LBA)
#   p                       should look like:
#     /dev/sdb1   256   33023    32768  128M  0 Empty
#     /dev/sdb2 33024 30526400 30493377 116.3G c W95 FAT32 (LBA)
#   w

# 3. Format the music volume
sudo mkfs.vfat -F 32 -n IPOD /dev/sdb2

# 4. Write the firmware into the *partition* (no seek= needed; fdisk placed it)
sudo dd if=ipod_fw/Firmware-33.9.0.1 of=/dev/sdb1 bs=4096 status=progress
sync

# 5. Eject, unplug, Menu+Center to reboot
sudo eject /dev/sdb
```

The app's `mbr.py` reproduces the fdisk numbers above byte-for-byte (there's a unit test asserting `p1 start 256, p2 start 33024, end 30526400` for that exact card).

## How an iPod's disk actually works

```
LBA 0        MBR: two entries
             ┌──────────────────────────────────────────────────────────┐
 1 MiB  ───▶ │ p1  type 0x00 "Empty"   raw Firmware-N.x.y.z image       │ 128 MiB+
             ├──────────────────────────────────────────────────────────┤
             │ p2  type 0x0C FAT32 LBA  iPod_Control/, Music, Calendars… │ rest
             └──────────────────────────────────────────────────────────┘
```

* The boot ROM (PortalPlayer/Samsung era, not S5L/iBoot) reads the MBR, finds the partition of type `0x00`, and executes the image at its start. No filesystem, no signature check.
* p2 is a plain FAT32 volume. The firmware creates `iPod_Control/` and the sync folders on first boot. iTunes/Finder later drops `iTunesDB` in there.
* "Restore" in iTunes = write this layout + format p2 + write image. That's all. It just happens over Apple's private DFU protocol when the iPod is in DFU, which is why DFU is useless to us and Disk Mode is everything.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Status says **DFU mode**, lsusb shows `05ac:1223` | You (or a guide) put it in DFU. Nothing on Linux can restore a click-wheel iPod in DFU. | Unplug, Hold on/off, **Menu + Center for 10 s**, then straight into Disk Mode. |
| `idevicerestore` says *Unable to discover device mode* | It only supports iOS devices. Not a permissions problem — sudo/udev rules won't help. | Use Disk Mode + this app / the manual method. |
| **Red X** in a circle | Controller can't read the storage: loose ribbon/card, incompatible card, or no valid partition table (a single FAT32 partition spanning the card does this). | Reseat. Then Disk Mode; if a disk appears, flash. |
| **"Charging, Please Wait"** forever | Blank card, no firmware. | This is the normal starting point. Flash. |
| Folder icon with **!** | Firmware partition missing/invalid. | Flash. |
| iPod appears in lsblk but Flash fails with *busy* | A file manager auto-mounted p2, or another program has the device open. | Close it; the app unmounts, but a re-mount race can happen. Retry. |
| Only 1 partition appears after the MBR write | Kernel couldn't re-read (EBUSY). | Unplug, re-enter Disk Mode, run again — the MBR is already there so it finishes in seconds. |
| Verify FAILED | Bytes read back ≠ bytes written: flaky card/adapter. | Different card. microSD-in-SD-adapter (esp. Nintendo-branded) caused repeated disconnects; a full-size SD seated directly in the iFlash was solid. |
| Finder (macOS) stuck on **Loading…** after flashing | Finder quirk with freshly-initialised iPods. | `killall Finder` (capital F), re-plug. Disk Utility showing *Apple iPod Media* means the disk is fine. |
| Finder: *software for this iPod is not currently available* | Apple's update server declined; Finder no longer offers Option‑click for a local `.ipsw`. | Flash on Linux with this. |
| macOS 27: *URLs with the type "afp:" are not supported* when syncing | Your Music library lives on an AirPort Time Capsule. macOS 27 removed the AFP client; Time Capsules only speak AFP/SMBv1. | Install [TimeCapsuleSMB](https://github.com/jamesyc/TimeCapsuleSMB) on the Time Capsule (modern Samba), mount via `smb://`, then Music → Settings → Files → change the media folder to the SMB mount. |

## Everything we learned (chronological, so the dead ends are documented)

<!-- The bullets below are generated from ipodflasher/reference.py; keep them in sync with
     `python3 -m ipodflasher --print-reference` -->

- A click-wheel iPod's storage needs two MBR partitions: p1 type 0x00 (Empty) holding the raw firmware image, p2 FAT32 (type 0x0C). One big FAT32 partition is NOT a restorable iPod - it produced the red X.
- The firmware partition must be bigger than the image. Old guides say 64 MB; a 6G classic image is ~94 MB. This tool uses a minimum of 128 MiB.
- The image inside iPod_33.2.0.1.ipsw is named Firmware-33.9.0.1 - inner build numbers never match the marketing version. Always look for the Firmware-* member instead of guessing the name.
- iFlash SD adapters commonly report 4096-byte logical sectors. fdisk handles it; if you dd by hand, use bs=4096 and remember that partition offsets are in 4 KiB units, not 512 B.
- idevicerestore (libimobiledevice) only speaks to iOS-era devices (iPhone/iPad/iPod touch). It cannot restore an iPod classic/nano/mini/video, even though lsusb labels the DFU device by name.
- DFU on a click-wheel iPod is therefore a dead end on Linux. Disk Mode is what you want - the iPod becomes a plain USB disk and every step is ordinary partitioning + dd.
- "Unable to discover device mode" from idevicerestore is NOT a permissions problem (sudo and udev rules don't help). It's the wrong tool.
- Nintendo-branded microSD cards in SD adapters caused repeated USB disconnects mid-write. A full-size SD card seated directly in the iFlash was rock solid.
- After flashing, the very first boot creates Calendars/Contacts/Notes/Recordings on the FAT32 volume, dated 2000-01-01 (the iPod's clock epoch). That's the sign it worked.
- Finder on macOS 26/27 may hang on "Loading…" for a freshly flashed iPod. Killing Finder (killall Finder, capital F) and re-plugging clears it. Disk Utility seeing "Apple iPod Media" confirms the disk is fine.
- Finder's "software for this iPod is not currently available" means Apple's update server did not answer for this hardware - it is not a hardware fault, and Finder no longer offers Option/Shift-click for a local .ipsw.
- Rockbox on the iPod classic 6G/7G installs its bootloader over DFU with mks5lboot and requires a specific Apple firmware already on the card (1.1.2 / 2.0.1 / 2.0.4 by year). Flash that exact version first; the DFU step itself has to run on the host, outside any Flatpak.
- Apple's CDN still serves most click-wheel firmware builds (23 verified), but not all: classic 1.0 and 1.0.2 and nano 1G 1.3 now return HTTP 403. If you have those .ipsw files, keep them.
- Reading iTunesDB is safe; writing it is not unless you can compute the per-device hash58/hash72. That is why the Library tab is read-only and syncing is left to Finder/iTunes or libgpod-based tools.
- Syncing from a music library on an AirPort Time Capsule fails on macOS 27 with "URLs with the type afp: are not supported": macOS 27 removed the AFP client and Time Capsules only speak AFP/SMBv1. TimeCapsuleSMB (a Samba 4 build that runs on the Time Capsule) fixes it; afterwards repoint Music's media folder at the smb:// mount.

### The full story, for context

1. iPod classic 120 GB (A1238) got an iFlash Solo and a 128 GB card. Powered on: *Charging, Please Wait*.
2. Finder on macOS 27 Golden Gate: *software for this iPod is not currently available*. Finder no longer has Option‑click‑Restore.
3. Tried `idevicerestore` on a Bazzite (Fedora atomic) box. Got the iPod into DFU (`05ac:1223`), got *Unable to discover device mode*. Tried `sudo`, tried a udev rule — same. Realised `idevicerestore` is for iOS devices only.
4. Left the iPod in DFU; it later booted to a **red X**. The card at that point was a single FAT32 partition — no firmware partition at all. That's the red X.
5. Found the ipodlinux "Restore without iTunes" recipe: Disk Mode → fdisk two partitions → dd firmware. In Disk Mode the iPod showed up as `/dev/sdb`, 116.4 GiB, **4096‑byte sectors**.
6. First attempt used a 64 MB firmware partition. The image is 93.5 MB. Redid it at 128 MB.
7. `dd` the image, `eject`, unplug, reset → **"Do Not Disconnect"** on the Mac, then Finder saw *iPod classic*, hung on Loading… (`killall Finder` fixed it), then showed the sync folders. It synced. Done.
8. Music library was on a Time Capsule → macOS 27 AFP removal → TimeCapsuleSMB → repoint Music's media folder → synced.

## Syncing music on Linux (notes)

* **gtkpod / Rhythmbox / Strawberry** use `libgpod`. For iPod classic 6G+ the database needs a checksum (hash58/hash72) that requires the device's `SysInfoExtended` file: run `ipod-read-sysinfo-extended /dev/sdb2 /run/media/$USER/IPOD` once after the first boot. Older models (5G and earlier, nano 1G/2G, mini) don't need it.
* [Rockbox](https://www.rockbox.org/) is another way out — it uses the same firmware partition (`ipodpatcher` writes its bootloader there) and doesn't care about iTunesDB at all.

## Project layout

```
ipodflasher/
  mbr.py         partition planning + MBR bytes (pure, unit-tested against real fdisk output)
  firmware.py    catalog (14 models, verified URLs/SHA-1), download, .ipsw inspection/extraction
  udisks.py      UDisks2 D-Bus bridge + FakeUDisks simulation backend
  detect.py      USB sysfs + UDisks -> "what state is the iPod in" + what to press next
  flasher.py     the pipeline: unmount → MBR → rescan → format → write → verify → eject
  reference.py   screens / buttons / lessons / Rockbox routes (shown in-app; README bits are generated from it)
  itunesdb.py    read-only iTunesDB parser, consistency check, M3U/CSV export (+ a synthetic writer for tests only)
  maintain.py    backup / restore / health check
  window.py      GTK4 + libadwaita main window: status card + Flash wizard
  maintain_page.py, library_page.py, widgets.py   the other two tabs and shared widgets
  app.py         Adw.Application, --simulate, --print-reference
data/            .desktop, AppStream metainfo, icons
tests/           unit tests (no hardware) + a headless GUI smoke test (Xvfb)
com.musicandsoundcollage.IpodFlasher.json   Flatpak manifest (GNOME 50 runtime)
build-flatpak.sh, run-dev.sh
```

Tests:

```sh
python3 -m unittest discover -s tests -v          # core: MBR, ipsw, full pipeline on an image
xvfb-run -a python3 tests/smoke_gui.py            # boots the real window against FakeUDisks
```

## Contributing

* Confirmations for the untested models are the most valuable thing you can send — include `lsblk`, the fdisk-style partition plan the app printed, and which firmware.
* Mac-formatted (HFS+) iPods, nano 4G+, and Rockbox bootloader installation are out of scope unless someone wants to own them.
* Keep everything privileged behind `udisks.Backend` so the simulation and tests keep working.

## Credits

* [ipodlinux.org — Restore without iTunes](http://www.ipodlinux.org/Restore_without_iTunes.html) for the partition layout and the `dd`-into-partition insight.
* [VinDuv's gist](https://gist.github.com/VinDuv/7aaf08e41b8b6f09ab1d2b7466731569) for the macOS-side manual restore write-up.
* [Rockbox ipodpatcher](https://www.rockbox.org/) for proving the firmware partition is just bytes.
* [The Apple Wiki](https://www.theapplewiki.com/) and Apple's own CDN for the firmware catalog.
* [iFlash](https://www.iflash.xyz/) for the storage adapters that make any of this worth doing.
* [TimeCapsuleSMB](https://github.com/jamesyc/TimeCapsuleSMB) for rescuing the music library on the other end.
* UDisks2 + polkit for letting a sandboxed app write raw sectors without ever being root.

## License

Copyright (C) 2026 MSC Productions (musicandsoundcollage.com).

**GNU General Public License v3.0 or later** — see [LICENSE](LICENSE). This lets the app include and build on other GPL projects (wInd3x, Rockbox's tools, RepriseOS/RevisionOS) so it can restore and flash iPods without a Mac or iTunes.

Release 1.1.0 and earlier were published under the MIT license; those copies stay MIT. Changes from here on are GPL-3.0-or-later.
