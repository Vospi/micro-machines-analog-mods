# Verification

## How the patches were checked

For every patch, the original ROM was read, its size/CRC32/SHA-256 were
recorded, the IPS file was applied in memory, and the resulting SHA-256 was
compared with the tested patched ROM. All ten patches produced the expected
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
| `micro-machines-1993-smooth-angle-2p.ips` | 1048576 | `f485021910e8901297d68ccab74281a4e083eaf57116c7906fbc577dbd2984fd` |
| `micro-machines-military-smooth-angle.ips` | 1048576 | `19df465afa8cee7a33e587c1d6ae7339f47a7e4b9aa2433be88081132f9d50fb` |
| `micro-machines-military-smooth-angle-2p.ips` | 1048576 | `356b5aca9d0cbc9c38ac8aae2af23bd21204e86ebf256be72c0a57c284409896` |
| `micro-machines-military-smooth-angle-smooth-shots.ips` | 1048576 | `2072728981f6132d29ecaf4da280533a086bd3a6217feab8a24b96354f4087b5` |
| `micro-machines-military-smooth-angle-smooth-shots-2p.ips` | 1048576 | `651d5108622052b5cdb9941237198ef1b91d23d579cec2bc5e85818dc25b6944` |
| `micro-machines-tt96-rev1-smooth-angle.ips` | 1048576 | `72adc1146fedc74bbfb337aa6a738732780d35e10993ca955ab7795cc1f82b80` |
| `micro-machines-tt96-rev1-smooth-angle-2p.ips` | 1048576 | `6dc5a763347bfddcc125331dd0b6298bafa2169355dd3ba4723053842aecb0b4` |
| `micro-machines-2-jcart-smooth-angle.ips` | 2097152 | `bb06645bbc927c9969a6edd01974a29dc266a6249499b78c393087d0cea81bd9` |
| `micro-machines-2-jcart-smooth-angle-2p.ips` | 2097152 | `c442e8a6027b76a7c0def1a7fd6ad0832a8233e259a05bcc3bc102bc60ffa6ec` |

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

### Two-player test (1993 Smooth Angle 2P)

The 2P hook was traced in a genuine live 2P "Head to Head" race state. The
game calls the controller routine at `0x006260`; in the live state the return
addresses are `0x00626C/0x006278`, and the routine reaches the vector at
`0x00627C` every frame. An earlier note that the 2P path bypassed `0x00627C`
was wrong: the 1P build was skipping itself because it gates on
`$8052 != 0`, and the live 2P state has `$8052 = 0`.

Input mapping was confirmed with standard pads on RetroPad ports 0 and 1
(RetroPad port 0 is controller port 1; RetroPad port 1 is controller port 2):

- port 0 changed the car at `0xA612` and heading `0xA656`;
- port 1 changed the car at `0xA6FC` and heading `0xA740`.

The 2P patch (`micro-machines-1993-smooth-angle-2p.ips`) has no mode gate and
uses bit 11 of the angle word as a per-frame XE marker. With both ports set to
XE-1AP on the live 2P state, the 10-bit angles (`word & 0x7FF`) were:

| Input | `A656` | `A740` | Result |
|---|---|---|---|
| center | `0x0600` | `0x0600` | both cars straight |
| port 0 left | `0x0510` | `0x0600` | first car turns |
| port 0 right | `0x05D2` | `0x0600` | first car turns |
| port 1 left | `0x0600` | `0x0510` | second car turns |
| port 1 right | `0x0600` | `0x05D2` | second car turns |

The two channels are independent; the car positions followed different paths,
and screenshots from the live state show two cars with only the selected car
turning. This is the tested 2P build. The state was created from the user's
genuine 2P race, not the attract demo.

### Two-player test (Military Smooth Angle)

A real 2P race was started in Micro Machines - Military (Europe) (J-Cart):
`2 Player -> Single Race -> two drivers -> Funny Farm`. The race shows two
tanks and the LAPS counter, so it is a genuine 2P race, not the attract demo.

Separate input tests gave:

| Input | `D07A` | `D08A` | `D056` | `D068` |
|---|---|---|---|---|
| P1 left (port 1) | `0x0002` | `0x4B01` | `0x0000` | `0x0000` |
| P1 right (port 1) | `0xEC02` | `0x9101` | `0x0000` | `0x0000` |
| P2 left (port 0) | `0x6D02` | `0xAC01` | `0x1900` | `0x1800` |
| P2 right (port 0) | `0xB502` | `0x0002` | `0x0700` | `0x0800` |

P1 also has dedicated per-player values at `D058/D066`; P2 has `D056/D068`.
The P1-only Military patch writes **only** `D07A/D08A`.

The **Smooth Angle 2P** variant adds a second hook at `0x0E4300`. It reads the
second XE-1AP (`A10007/A10005`) and writes the second car's 10-bit angle
(`D07C/D08C`). A clean 2P test with both ports set to XE-1AP gave:

| Input | `D07A` | `D08C` | Result |
|---|---|---|---|
| port 0 left | `0x1C03` | `0x1C00` | first tank turns |
| port 0 right | `0xE300` | `0x1D00` | first tank turns |
| port 1 left | `0x0000` | `0x4001` | second tank turns |
| port 1 right | `0x0000` | `0x0400` | second tank turns |

The two channels are independent, both tanks respond, and the game does not
crash. This is the tested 2P build. The P1-only patch remains for 1P use.

### Two-player test (TT96 Smooth Angle)

A real 2P race was started in Micro Machines - Turbo Tournament 96 (Rev 1):
`2 Player -> Single Race -> two drivers -> race`. The race shows two cars and
the LAPS counter. The saved state was paused; it was unpaused with Start before
the input test.

| Input | `D07A` | `D08C` | Result |
|---|---|---|---|
| port 0 left | `0xBD02` | `0x2D00` | first car turns |
| port 0 right | `0x2301` | `0x2D00` | first car turns |
| port 1 left | `0x0000` | `0xA001` | second car turns |
| port 1 right | `0x0000` | `0x0400` | second car turns |

The two channels are independent and the game stays stable. This is the tested
TT96 2P build (`micro-machines-tt96-rev1-smooth-angle-2p.ips`).

### Two-player test (MM2 Smooth Angle)

A real 2P race was started in Micro Machines 2 - Turbo Tournament (J-Cart):
`2 Player -> Single Race -> two drivers -> race`. The race shows two cars and
the LAPS counter. The state was created with the 2 MB patched ROM; loading a
state created from the 1 MB original into the 2 MB build produced a black
screen, so the state must match the patched ROM.

| Input | `D87A` | `D88C` | Result |
|---|---|---|---|
| port 0 left | `0xD002` | `0x1D00` | first car turns |
| port 0 right | `0x1A01` | `0x1C00` | first car turns |
| port 1 left | `0x0000` | `0x9C01` | second car turns |
| port 1 right | `0x0000` | `0x0400` | second car turns |

The two channels are independent and the game stays stable. This is the tested
MM2 2P build (`micro-machines-2-jcart-smooth-angle-2p.ips`).

### Two-player test (Military Smooth Shots 2P)

The Smooth Shots 2P build combines the two-channel steering hook with the
existing weapon and shell hooks. A live 2P input test gave:

| Input | `D07A` | `D08C` | Result |
|---|---|---|---|
| port 0 left | `0x1C03` | `0x1C00` | first car turns |
| port 0 right | `0xE300` | `0x1D00` | first car turns |
| port 1 left | `0x0000` | `0x4001` | second car turns |
| port 1 right | `0x0000` | `0x0400` | second car turns |

Both steering channels work and the game stays stable. The weapon and shell
hooks are the existing 1P hooks; player 2's projectile angle has not been
separately verified.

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
