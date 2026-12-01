# Verification

## How the patches were checked

For every patch, the original ROM was read, its size/CRC32/SHA-256 were
recorded, the IPS file was applied in memory, and the resulting SHA-256 was
compared with the tested patched ROM. All five patches produced the expected
output byte-for-byte.

Run the same check with:

```sh
python tools/verify_patches.py --roms /path/to/original/roms
```

The original ROM filenames expected by the script are listed below. Rename
your dump to match, or edit the `rom` field in `tools/verify_patches.py`.

## Original ROMs

| Game | File name | Size | CRC32 | SHA-256 |
|---|---|---|---|---|
| Micro Machines (Europe, 1993) | `Micro Machines (Europe).md` | 524288 | `7FFBD1AD` | `94175221fec37f1901d14dbcb821e8aa5d4bf22257994dfb2cc284f8974b00b3` |
| Micro Machines - Military (Europe) (J-Cart) | `Micro Machines - Military (Europe) (J-Cart).md` | 1048576 | `B3ABB15E` | `43e68f99620bb3dd0ff3b28d232ae43c5b6489716c4cde09725ab4b71704937e` |
| Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart) | `Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart).md` | 1048576 | `23319D0D` | `77ff023aa9f88aeb1605d3060b1331b816752b12b64ff2fe95d4a9f3c5dff946` |
| Micro Machines 2 - Turbo Tournament (Europe) (J-Cart) | `Micro Machines 2 - Turbo Tournament (Europe) (J-Cart).md` | 1048576 | `42BFB7EB` | `57fa3662f589929d180648090104f8c802894602a6f660755121cb44918f382c` |

## Patched ROMs

| Patch | Output size | Output SHA-256 |
|---|---|---|
| `micro-machines-1993-smooth-angle.ips` | 1048576 | `b449d1be9884eaa9eaed8ebe59518b268e56608accd644ad78e799dd9074cdbb` |
| `micro-machines-military-smooth-angle.ips` | 1048576 | `19df465afa8cee7a33e587c1d6ae7339f47a7e4b9aa2433be88081132f9d50fb` |
| `micro-machines-military-smooth-angle-smooth-shots.ips` | 1048576 | `2072728981f6132d29ecaf4da280533a086bd3a6217feab8a24b96354f4087b5` |
| `micro-machines-tt96-rev1-smooth-angle.ips` | 1048576 | `72adc1146fedc74bbfb337aa6a738732780d35e10993ca955ab7795cc1f82b80` |
| `micro-machines-2-jcart-smooth-angle.ips` | 2097152 | `bb06645bbc927c9969a6edd01974a29dc266a6249499b78c393087d0cea81bd9` |

## In-game checks

### Smooth Angle

The Military/TT96/MM2 Smooth Angle hook was checked by holding the analog stick in a live
race. The 10-bit angle `D07A` advanced in small steps while the original
32-direction sprite counter `D066` advanced in its normal steps. Half stick and
full stick produced different turn rates, and the car's position changed,
confirming that the movement angle was being used.

The 1993 hook was checked in a live Powerboats race: the heading at `0xA656`
changed from `0x03AD` at center to `0x01CD` left and `0x0551` right, with
repeatable results.

### Military Smooth Shots

The visible player shell was tracked from a savestate in the Military J-Cart
game:

- Original build: the shell's direction field `EDA6` stayed `0x0000` and the
  shell moved straight up (`x` center 157.8 while `y` moved 95.1 to 37.8 over
  frames 62-70).
- Smooth Shots build: `EDA6` was set to `0x0014` at the shot (the car's
  `D08A` was about `0x14`, roughly 7 degrees) and the shell's `x` center moved
  158.6 to 165.2 over the same `y` span, about 6.6 degrees. The shell followed
  the car's 10-bit angle instead of the old 32-step muzzle direction.

The weapon vector path was also checked independently by calling the real
weapon routine with `D08A=0x0280`; it produced `D702/D706 = FFFFB8E3/FFFFE5E3`
(-7240/-7195), matching the game's 10-bit sine calculation.

### Two-player test (1993 Smooth Angle)

A real 2P "Head to Head" race was started in Micro Machines (Europe) 1993
(Tournament, Single Race, both characters selected). The two player objects
were identified by sending input to RetroPad ports 0 and 1 separately:

- Port 0 (raw input `0x800F`) changed the object at `0xA612` and heading
  `0xA656`.
- Port 1 (raw input `0x800E`) changed the object at `0xA6FC` and heading
  `0xA740`.

The 1993 Smooth Angle hook checks `0xA612` and writes `0xA656`, so in 2P it is
wired to the P2 car, not P1. With an XE-1AP on the port the hook reads, the
heading test gave:

| Input | `A656` (P2 car) | `A740` (P1 car) |
|---|---|---|
| XE-1AP left | `0x8805` | `0x0006` |
| XE-1AP half-left | `0x4C05` | `0x0006` |
| XE-1AP right | `0xF105` | `0x0006` |
| Pad left (P1 port) | `0x0006` | unchanged in this state |
| Pad right (P1 port) | `0x0006` | unchanged in this state |

The XE-1AP input changed `A656` smoothly and left `A740` untouched. P1 is
therefore not modded in 2P; the 1993 port currently modifies P2 (and the
hook's input source is the P1 controller port). In single-player the same
object `0xA612` is the player car, which is why the mod works there.

## Notes

- The car sprite remains 32-direction. The patches change the movement angle,
  not the sprite frames.
- The XE-1AP analog input is player 1 only.
- A standard 3-button pad remains functional; without an XE-1AP the game uses
  its original digital controls.
- Two-player races were not part of these tests. The steering hooks write only
  player-1 variables by design; player 2 is expected to keep the original
  digital steering. The Smooth Shots weapon/shell path for player 2 is
  unverified.
- The Battle Arena's scripted missile hazards are a separate projectile system
  and are not changed by these patches.
