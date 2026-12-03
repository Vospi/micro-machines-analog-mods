# Micro Machines — Analog & Smooth Angle Mods

IPS patches for several **Sega Genesis / Mega Drive** Micro Machines games.
They add smooth 10-bit analog steering and, in the Military Smooth Shots
variants, make the player-1 fired projectile follow the car's driving angle
instead of the original 32-direction muzzle table.

The car sprite still uses the original 32-direction frames. The patches change
the movement/steering angle, not the artwork.

> **1P or 2P?**
> Use the **2P** patch for two-player races. For the single-player campaign,
> use the **1P** patch: with the 2P patch, an XE-1AP on the second port can
> take over one computer opponent. Keep both patched ROMs if you play both
> modes, or unplug the second XE-1AP (or set that port to a standard pad) when
> playing alone.

## Patches

| Game | Original ROM | Patch | Output |
|---|---|---|---|
| Micro Machines (Europe, 1993) | 512 KB | [`micro-machines-1993-smooth-angle.ips`](patches/micro-machines-1993-smooth-angle.ips) | 1 MB |
| Micro Machines (Europe, 1993) | 512 KB | [`micro-machines-1993-smooth-angle-2p.ips`](patches/micro-machines-1993-smooth-angle-2p.ips) | 1 MB |
| Micro Machines - Military (Europe) (J-Cart) | 1 MB | [`micro-machines-military-smooth-angle.ips`](patches/micro-machines-military-smooth-angle.ips) | 1 MB |
| Micro Machines - Military (Europe) (J-Cart) | 1 MB | [`micro-machines-military-smooth-angle-2p.ips`](patches/micro-machines-military-smooth-angle-2p.ips) | 1 MB |
| Micro Machines - Military (Europe) (J-Cart) | 1 MB | [`micro-machines-military-smooth-angle-smooth-shots.ips`](patches/micro-machines-military-smooth-angle-smooth-shots.ips) | 1 MB |
| Micro Machines - Military (Europe) (J-Cart) | 1 MB | [`micro-machines-military-smooth-angle-smooth-shots-2p.ips`](patches/micro-machines-military-smooth-angle-smooth-shots-2p.ips) | 1 MB |
| Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart) | 1 MB | [`micro-machines-tt96-rev1-smooth-angle.ips`](patches/micro-machines-tt96-rev1-smooth-angle.ips) | 1 MB |
| Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart) | 1 MB | [`micro-machines-tt96-rev1-smooth-angle-2p.ips`](patches/micro-machines-tt96-rev1-smooth-angle-2p.ips) | 1 MB |
| Micro Machines 2 - Turbo Tournament (Europe) (J-Cart) | 1 MB | [`micro-machines-2-jcart-smooth-angle.ips`](patches/micro-machines-2-jcart-smooth-angle.ips) | 2 MB |
| Micro Machines 2 - Turbo Tournament (Europe) (J-Cart) | 1 MB | [`micro-machines-2-jcart-smooth-angle-2p.ips`](patches/micro-machines-2-jcart-smooth-angle-2p.ips) | 2 MB |

Use only the exact ROM revisions listed above. The patches check the original
file size and are intended for the CRC32/SHA-256 values in
[`docs/VERIFICATION.md`](docs/VERIFICATION.md). A different dump or revision
will not produce the expected result.

## What the mods do

### Smooth Angle

The games store the car's driving direction as a 10-bit angle (1024 steps per
full turn, about 0.35 degrees per step). The original digital controls move
this angle in large steps, while the sprite is drawn from a 32-frame table.

The Smooth Angle hook reads an **XE-1AP analog controller** during VBlank and
adds a small delta to the controlled car's 10-bit angle every frame. The result
is smooth movement and steering while the original 32-direction sprite is
preserved.

- In single-player, the mod applies to the player car.
- The **Smooth Angle 2P** variants add a second analog channel. Both players
  can use an XE-1AP; the P1-only patches remain available if you do not need
  2P analog steering. The 1993 variant was verified with two XE-1AP devices
  on a genuine live 2P race: controller port 1 drives the first car,
  controller port 2 drives the second car, and the channels are independent.
- A standard 3-button pad still works with the single-player patches. Without
  an XE-1AP the game uses its original digital controls; the analog smoothing
  is simply not active.
- Gas, brake, weapons and menus are unchanged.

### Smooth Shots (Military variants)

In the normal game the visible shell uses a 32-direction muzzle table, so it
can fly in a direction that does not match the car's actual 10-bit angle.

The **Smooth Angle + Smooth Shots** variants also hook the weapon routine and
recompute the muzzle vector `D702/D706` from the shooter's 10-bit angle
`D08A`, using the game's own sine table (`0x043B64`) and 10-bit velocity
routine (`0x04AAF6`). The visible player shell table at `0xEDA0` receives
`EDA6 = D08A` on its first frame. The shell now follows the car's angle instead
of the old 32-step muzzle direction.

The shell hook is player-1 only: it handles the first player shell table
(`0xEDA0`). The 2P steering variant adds the second steering channel, but
player 2's projectile behavior has not been tested and should be considered
unchanged. The Battle Arena's scripted missile hazards are a separate
projectile system and are not changed for any player.

## Requirements

- A legally obtained original ROM for the matching game/revision.
- An IPS patcher. [Flips](https://github.com/Alcaro/Flips) is recommended
  because it is cross-platform and has a command line. Lunar IPS also works.
- For analog steering: an XE-1AP controller, or an emulator/core that exposes
  an **MD XE-1AP** device. In RetroArch with Genesis Plus GX:
  `Quick Menu -> Controls -> Port 1 Controls -> Device Type = MD XE-1AP`, then
  bind the analog stick. For a 2P variant, set **Port 2 Controls** to
  **MD XE-1AP** as well. The standard pad remains usable with the
  single-player patches.
- The games themselves are not included. See [Legal](#legal).

## How to apply a patch

### Flips (command line)

```sh
flips --apply patches/micro-machines-military-smooth-angle.ips \
      "Micro Machines - Military (Europe) (J-Cart).md" \
      "Micro Machines - Military (Europe) (J-Cart) [Smooth Angle].md"
```

### Flips (GUI)

1. Open the original ROM.
2. Choose **Apply Patch** and select the `.ips` file.
3. Save the patched ROM under a new name.

### Lunar IPS (Windows)

1. Start Lunar IPS and choose **Apply IPS Patch**.
2. Select the `.ips` file, then the original ROM.
3. Lunar IPS writes the patched ROM next to the original.

### RetroArch

The tested method is to patch the ROM with Flips first and load the patched
file. Some frontends can auto-apply an `.ips` placed next to a ROM with the
same base name; support varies, so patching first is the reliable option.

## Verify your ROM and patch

The repository includes a dependency-free verification script:

```sh
python tools/verify_patches.py --roms /path/to/original/roms
```

It checks each original file's size, CRC32 and SHA-256, applies the IPS patch
in memory, and verifies the patched SHA-256. It never writes a ROM to disk.
Expected filenames and hashes are listed in
[`docs/VERIFICATION.md`](docs/VERIFICATION.md).

## Technical notes

The hooks are written in 68000 assembly and live in unused space in the ROM.
The sources are in [`source/`](source/); build notes are in
[`docs/BUILDING.md`](docs/BUILDING.md).

| Game | Input hook | Hook code | Notes |
|---|---|---|---|
| Micro Machines 1993 | `0x001ED6`, `0x00627C` | `0x080000`, `0x080100`, `0x080200` (1P); `0x080300` added in 2P | Separate 1993 input routine; 2P reads both controller ports |
| Military | `0x007421` | `0x0E3DE4` | later engine |
| TT96 Rev 1 | `0x007963` | `0x0FFB20` | later engine |
| MM2 J-Cart | `0x0041AD` | `0x100000` | later engine, `D87A/D88A` angle pair |
| Military Smooth Shots | `0x007421`, `0x049728` | `0x0E3DE4`, `0x0E4000`, `0x0E4200` | weapon and shell hooks added |

All games in this repository are Sega Genesis / Mega Drive (16-bit console)
titles. "Later engine" above means the shared engine used by Military, TT96
and MM2; the 1993 game uses a separate engine and a different input/object
layout.

The later-engine hook reads the controller through the game's original input routine
first, then samples the XE-1AP. If the XE-1AP is not present, it returns to the
original digital input path. The 1993 hook uses a separate VBlank input routine
and keeps the original digital steering as a fallback.

The 1993 2P variant maps the first car to `A612/A656` and the second car to
`A6FC/A740`. Bit 11 of each angle word is used as a per-frame "XE active"
marker; the real 10-bit angle is `value & 0x7FF`. This avoids touching the
game's RAM flags, which are reused in 2P mode.

## Compatibility and testing

- Tested with Genesis Plus GX in RetroArch using the original ROMs listed
  above.
- All ten IPS patches were applied to their originals and the results match
  the tested patched ROMs byte-for-byte.
- The Military Smooth Shots shell was tested from a savestate: the original
  shell flew straight up, while the patched shell followed the car's 10-bit
  angle (about 7 degrees in the test).
- The car sprite remains 32-direction. A fully smooth sprite would require
  replacing the graphics and is outside the scope of these patches.

## Known limitations

- **1993 2P:** The **Smooth Angle 2P** variant was verified on a genuine live
  2P race with two XE-1AP devices. Controller port 1 drives the first car
  (`A612/A656`), controller port 2 drives the second car (`A6FC/A740`); both
  channels are independent and the cars followed different paths. The test
  used XE-1AP on both ports; digital-pad steering with this specific 2P
  variant was not separately verified. The P1-only patch remains for 1P use.
- **Military 2P:** The P1-only patch writes `D07A/D08A`. The new
  **Smooth Angle 2P** variant adds a second hook that reads the second XE-1AP
  and writes the second car's 10-bit angle (`D07C/D08C`). Live test in a real
  2P race: controller port 1 XE changed `D07A`, controller port 2 XE changed
  `D08C`, and both tanks responded; the game did not crash. The P1-only patch
  remains for 1P use.
- **TT96 2P:** The Smooth Angle 2P variant adds a second hook for the second
  car (`D07C/D08C`). Live test with two XE-1AP devices: controller port 1
  changed `D07A`, controller port 2 changed `D08C`, and the game stayed stable.
  The P1-only patch remains for 1P use.
- **MM2 2P:** The Smooth Angle 2P variant adds a second hook (`D87C/D88C`).
  Live test with two XE-1AP devices: controller port 1 changed `D87A`,
  controller port 2 changed `D88C`, and the game stayed stable. Important:
  create the 2P state with the 2 MB patched ROM; loading a 1 MB state into the
  2 MB build produced a black screen.
- **Military Smooth Shots 2P:** The 2P variant adds the second steering
  channel (`D08C`) and both cars were live-tested. The weapon/shell hooks are
  still the existing 1P hooks; player 2's projectile angle has not been
  separately verified.
- **The Smooth Shots shell hook is player-1 only.** It handles the first shell
  table (`0xEDA0`). Player 2's shot direction is not handled by the hook and
  should be considered unchanged.
- **Battle Arena missile hazards are unchanged.** They are a separate scripted
  projectile system, not the vehicle weapon routine.

## Legal

No ROMs, BIOS files or game data are included in this repository. You must
obtain the original games legally and own the right to use them.

Micro Machines and related names are trademarks of their respective owners.
This project is not affiliated with or endorsed by Codemasters or any other
rights holder.

The original code and documentation in this repository are licensed under the
Apache License 2.0 (see [`LICENSE`](LICENSE)). The patches modify the original
games and are derivative works; the license does not grant any rights to the
original game code or assets.

## Credits

- Hook code, reverse engineering and testing: the Micro Machines Analog Mods
  contributors.
- Sine table and velocity routine: original Micro Machines game code.
- IPS patching: [Flips](https://github.com/Alcaro/Flips) by Alcaro.
