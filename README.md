# android_device_xiaomi_pisces_twrp

TWRP device tree for the Xiaomi Mi 3 TD (codename **pisces**), NVIDIA Tegra 4 (T114).

## Hardware

| Item | Specification |
|---|---|
| SoC | NVIDIA Tegra 4 (T114), 32-bit |
| RAM / storage | 2 GB / 16 GB eMMC |
| Display | 5.0" IPS, 1080x1920 |
| Partitions | system 4 GiB (repartitioned), cache 384 MiB, userdata ~10 GiB |
| Kernel | 3.4.113 (recovery prebuilt) |

## Notes

TWRP recovery device tree. Default branch: `twrp.3.7.0`.

## 3.7.0_9-2

The recovery kernel accepts SELinux policies up to version 26. The build
hook recompiles the Android 9 recovery policy for that version and uses
in-memory labels on rootfs. Keep SELinux initialization enabled in init.
Recovery runs permissive and writes persistent ext4 labels. Android uses
its own boot image and policy.

Use the pisces Android 9 build environment with the existing size, legacy
MTP and sbin patches. Apply the updated `patches/system_core.patch` to a
clean system/core at `53782f5` and `patches/bootable_recovery.patch` to
bootable/recovery at `90e5d95`. Replace the old patches before building.
Keep `patches/0003-system-core-sbin-world-exec.patch`. Build the host
checkpolicy and secilc tools before packaging recovery if absent.

```sh
source build/envsetup.sh
lunch omni_pisces-eng
make checkpolicy secilc
make recoveryimage
```

The image must fit in 16 MiB. Check for a loaded policy and a labelled
`/init` after boot. Verify that an ext4 test file retains its label after
unmount and remount. On the 4 GiB layout the Android 11 ARM BiTGApps CORE
20260822-112657 installer completed without chcon errors. Google Play
opened to its sign-in screen after a data-preserving reinstall.
