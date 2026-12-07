# gts7xlwifiPkg — Mu-Silicium UEFI platform package for the Galaxy Tab S7+ Wi-Fi

Samsung Galaxy Tab S7+ Wi-Fi (**SM-T970**, `gts7xlwifi`), Qualcomm **SM8250-AB**
(kona), Adreno 650.

**Status: source only. Never built, never flashed, never booted.** This is a first
draft derived from a public Samsung SM8250 package. Do not flash anything produced
from it without reading "Before any flash" below.

## Why this exists

As of 2026-12-07 there is no public UEFI firmware for any Samsung SM8250 tablet.
The one person known to be running iPadOS on an SM-T970
([rui12366B/UniXNU-gts7xlwifi](https://github.com/rui12366B/UniXNU-gts7xlwifi))
states in their own porting record:

- `limits = ["The UEFI firmware itself is not in this repository"]`
- `next_action = ["Publish the UEFI firmware tree or pin it"]`

UniXNU's own device page for `gts7xlwifi` and the third-party aggregator
`Chromitsune/Portsmith-iOS` both repeat that limit. So the device repository is
public and the firmware is not, which makes the port unreproducible.

This package is an attempt to close that gap from public sources only.

## Provenance

Derived from `Platforms/Samsung/r8qPkg` (Galaxy S20 FE, SM8250) in
[Project-Silicium/Mu-Silicium](https://github.com/Project-Silicium/Mu-Silicium),
which includes `KonaPkg/KonaPkg.dsc.inc` for SoC support. Files copied and renamed;
no code from any non-public source was used.

Circumstantial support for r8qPkg being the right base: r8q's `MemoryMapLib.c`
places "Display Reserved" at `0x9C000000`, and rui's record gives the SM-T970 UEFI
GOP framebuffer as `0x9c000000`. Same address.

## What is verified vs. assumed

| Value | Setting | Basis |
|---|---|---|
| `SOC_TYPE` | `1` (SM8250-AB) | SM-T970 is Snapdragon 865+ |
| `PcdFrameBufferWidth/Height` | `1752` / `2800` | ✅ read off this unit (panel `ss_dsi_panel_S6TUUM3_AMSA24VU01_WQXGA`) |
| `PcdFrameBufferColorDepth` | `32` | inherited |
| Display Reserved base/size | `0x9C000000` / `0x02400000` | base corroborated; 1752×2800×4 = `0x012B6A00` fits |
| SMBIOS strings | Galaxy Tab S7+ / gts7xlwifi | ours |
| `PcdSystemMemoryBase` | `0x80000000` | ⚠️ inherited from r8q, **not confirmed** |
| `PcdCPUCoresStackBase` | `0x9FF90000` | inherited; matches "UEFI Stack" in the memory map |
| DDR carve-outs (IPC SHM, SMEM, TZApps, PIL, MPSS EFS …) | inherited | ⚠️ **not confirmed.** Per-bootloader, not per-SoC. r8q is a phone with a modem; this tablet is Wi-Fi only, so MPSS/PIL entries are especially suspect |
| Total DDR extent | not set | ⚠️ this unit's RAM size has not been read |
| SoC register regions | inherited | same SoC, expected identical |
| `ConfigurationMapLib` | inherited unchanged | ⚠️ not reviewed against this device |

## Open items before this can be trusted

1. Read the real memory map off the tablet (read-only, needs root):
   ```
   adb shell su -c 'cat /proc/iomem'
   ```
   ```
   adb shell su -c 'cat /proc/meminfo'
   ```
   Then reconcile every "DDR Regions" row in
   `Library/MemoryMapLib/MemoryMapLib.c` against it.
2. Confirm `PcdSystemMemoryBase` and the total DDR extent.
3. Review `ConfigurationMapLib.c` for Wi-Fi-only vs. modem differences.
4. Decide whether an `FdtBlob` DTB is needed (the `.fdf` has a commented slot).

## Building

Mu-Silicium's `Building.md` documents **Windows and Linux only** — macOS is not a
supported build host. Two workable routes:

- A Linux container, then `./build_uefi.py -d gts7xlwifi` inside a Mu-Silicium
  checkout with this directory at `Platforms/Samsung/gts7xlwifiPkg`.
- GitHub Actions, which is how `yang232138/uefi-lmi` builds for SM8250.

## Before any flash

Installing a Mu-Silicium payload on this device means **writing the boot
partition**. On this unit specifically:

- Anti-rollback `rp=7`, bootloader `T970XXS7DXH1`, `vbstate=orange` (unlocked).
  Never write an image older than rp 7.
- Samsung **Download Mode / Heimdall**, not fastboot.
- Verified SHA-256 backups of the current `boot`, `dtbo`, `recovery` and `vbmeta`
  are in `backups/current-custom-rom/` and are the rollback route.
- Upstream Mu-Silicium notes that on the Galaxy S20 (x1s) the Platform Hypervisor
  partition (`uh`) traps EL1 MMU registers and had to be zeroed to boot a guest OS,
  **which stops Android from booting** until restored from the BL tar. Whether
  SM-T970 behaves the same way is unknown and should be settled before flashing.

No device write has been made or approved.
