# Building the hooks

The `.ips` files in [`patches/`](../patches) are the canonical, tested
artifacts. This document explains how the hook binaries were produced so the
sources can be rebuilt and checked.

## Toolchain

The sources use Motorola 68k syntax and are assembled with **vasm**:

```sh
vasmm68k_mot -Fbin -o output.bin source.s
```

Any recent vasm with the `vasmm68k_mot` frontend and 68000 support should work.
The source files use absolute `org` addresses, so the output is placed at the
intended ROM offset.

## Sources and addresses

| Source | Game | `org` | Hook/call site |
|---|---|---|---|
| `source/mm1_smooth_angle.s` | Micro Machines 1993 | `$080000`, `$080100`, `$080200` | `0x001ED6`, `0x00627C` |
| `source/mm1_smooth_angle_2p.s` | Micro Machines 1993 2P | `$080000`, `$080100`, `$080200`, `$080300` | `0x001ED6`, `0x00627C` |
| `source/tt96_smooth_angle.s` | TT96 Rev 1 | `$0FFB20` | `jump at 0x007960` |
| `source/military_smooth_angle.s` | Military | `$0E3DE4` | `jump at 0x00741E` |
| `source/mm2_smooth_angle.s` | MM2 J-Cart | `$100000` | `jump at 0x0041AA` |
| `source/military_smooth_shots.s` | Military Smooth Shots | `$0E4000` | `0x049728` |
| `source/military_shell_angle.s` | Military Smooth Shots | `$0E4200` | entry from `0x0E3DE4` |

Assemble all sources:

```sh
mkdir -p build
vasmm68k_mot -Fbin -o build/mm1_smooth_angle.bin      source/mm1_smooth_angle.s
vasmm68k_mot -Fbin -o build/mm1_smooth_angle_2p.bin   source/mm1_smooth_angle_2p.s
vasmm68k_mot -Fbin -o build/tt96_smooth_angle.bin     source/tt96_smooth_angle.s
vasmm68k_mot -Fbin -o build/military_smooth_angle.bin source/military_smooth_angle.s
vasmm68k_mot -Fbin -o build/mm2_smooth_angle.bin      source/mm2_smooth_angle.s
vasmm68k_mot -Fbin -o build/military_smooth_shots.bin source/military_smooth_shots.s
vasmm68k_mot -Fbin -o build/military_shell_angle.bin  source/military_shell_angle.s
```

## Applying the hooks

### Micro Machines 1993

1. Write `mm1_smooth_angle.bin` at ROM offset `0x080000`.
2. At `0x001ED6`, write `4E F9 00 08 00 00` (`jmp $080000`).
3. At `0x00627C`, write `4E F9 00 08 01 00` (`jmp $080100`).

### Micro Machines 1993 2P

1. Write `mm1_smooth_angle_2p.bin` at ROM offset `0x080000`.
2. At `0x001ED6`, write `4E F9 00 08 00 00` (`jmp $080000`).
3. At `0x00627C`, write `4E F9 00 08 01 00` (`jmp $080100`).

The 2P build reads the first XE-1AP through `$A10009/$A10003` and the second
through `$A1000B/$A10005`. Bit 11 of the angle word is a per-frame XE marker;
the 10-bit angle is `word & 0x7FF`.

### Military

1. Write `military_smooth_angle.bin` at `0x0E3DE4`.
2. At `0x00741E` the original instruction is `jmp $7424`; change its address
   to `$0E3DE4` (write `0E 3D E4` at `0x007421`).

### TT96 Rev 1

1. Write `tt96_smooth_angle.bin` at `0x0FFB20`.
2. At `0x007960` the original instruction is `jmp $7966`; change its address
   to `$0FFB20` (write `0F FB 20` at `0x007963`).

### MM2 J-Cart

1. Write `mm2_smooth_angle.bin` at `0x100000` (the patched ROM becomes 2 MB).
2. At `0x0041AA` the original instruction is `jmp $41B0`; change its address
   to `$100000` (write `10 00 00` at `0x0041AD`).

### Military Smooth Shots

This variant combines the Military input hook with two additional hooks.

1. Assemble `military_smooth_angle.bin`; this is the input hook at `0x0E3DE4`.
2. Replace the first six bytes of that hook at `0x0E3DE4` with
   `4E F9 00 0E 42 00` (`jmp $0E4200`). The shell hook replicates the
   overwritten `jsr $7424` and `move.b $A10005,d7` and jumps back to
   `0x0E3DEE`, so the rest of the input hook continues normally.
3. Write `military_shell_angle.bin` at `0x0E4200`.
4. Write `military_smooth_shots.bin` at `0x0E4000`.
5. At `0x049728`, write `4E F9 00 0E 40 00` (`jmp $0E4000`). The hook returns
   to `0x049730`, restoring the original `cmp.w #$10,d2` path.
6. Apply the Military input-hook call-site change at `0x00741E`.

## Generating an IPS patch

The patches are simple binary diffs against the original ROM. Any IPS
generator can be used, for example:

```sh
flips --create original.md patched.md patch.ips
```

Remember that the 1993 patch extends a 512 KB ROM to 1 MB and the MM2 J-Cart
patch extends a 1 MB ROM to 2 MB because the hook code is placed after the
original image. The IPS header/record format supports offsets past the end of
the original file.

## Verifying a build

After applying the hooks, run the repository verifier with the patched ROMs
renamed to the expected names, or compare the patched SHA-256 with
[`VERIFICATION.md`](VERIFICATION.md). The ten patches in `patches/` are the
reference outputs.
