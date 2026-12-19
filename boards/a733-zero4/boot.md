# Boot and recovery

Vendor boot0 and U-Boot supply a device tree and boot the microSD root to multi-user.
Follow the shared [native AArch64 image contract](../../bootloaders/u-boot-native-image.md) for loader and artifact applicability.
Eight cores and serial console are recorded. Card signalling uses 1.8 V SDR104 at 150 MHz.
The recorded sequential read rate is 59 MB/s; no tuning was performed and sample delay stayed zero.
A reboot from that state worked. Preserve the exact memory and board firmware inputs.
The related Zero 3W uses a board-specific tree with Ethernet disabled; do not exchange their descriptions blindly.
The stock board has pads for an optional power key. Its tree skips key polling and keeps the PMIC regulators.
For a wired key, follow the [board tree contract](https://github.com/oxtech-ember/EmberBSD/blob/a69943f105ef48474968cd50cd2c37f2843cb063/sys/arch/arm/sunxi/docs/a733-boot-modes.md).
The pads were not exercised.
Power-off uses PSCI. Exact connector and recovery-control wiring remain unspecified.

Use a matching [kernel and DTB](https://github.com/oxtech-ember/EmberBSD/blob/04b2c34136398d460b2476e32f1254f53a5af9d9/sys/arch/arm/sunxi/docs/a733-boot-modes.md) for PSCI idle.
CPU0 covers the [core idle](evidence/psci-idle.json) deadlines of CPU1 through CPU7.
Timer 0 can wake CPU0 during a [cluster request](evidence/cluster-idle.json).
Cluster requests are off by default. The firmware does not report cluster residency.
CPU0 can [defer its regular tick](evidence/primary-tick.json) with either setting.
At 100 Hz this reduced CPU0 timer interrupts by 67% with cluster requests off and 70% with them on.
The Zero 4 image enables [load-based frequency control](https://github.com/oxtech-ember/EmberBSD/blob/04b2c34136398d460b2476e32f1254f53a5af9d9/distrib/utils/embedded/README.a733.md) for both CPU domains.

## Zero 4 kernel selection

The Zero 4 uses the universal AArch64 kernel `EMBER64`, the same kernel as
the Zero 3W and the other AArch64 boards. Build it with
`sh ember/build-kernel.sh /absolute/output EMBER64`.

For a Zero 4 update, use a verified signed A733 group release.
Check the PowerVR files on the current root before a graphics update.
The installer preserves installed firmware. It does not supply missing files.
The default SSH and route checks do not verify GPU startup.
The boot script selects the Zero 4 graphics tree
`sun60i-a733-orangepi-zero4-graphics.dtb` in graphics mode.

For a fresh microSD, follow the [Zero 4 image procedure](https://github.com/oxtech-ember/EmberBSD/blob/db166c917a1d369bfa38fc1c0539f2b9f30aa940/distrib/utils/embedded/README.a733.md#orange-pi-zero-4-image).
Select `mkimage -h orangepi-zero4` and pass the `EMBER64` kernel output directory
with `-K`. Use `-c` for the root overlay with the PowerVR firmware and license.
The kernel needs the firmware at root mount. Supply the verified vendor boot0 and boot-package for this board.
The generated `boot.scr` selects the named Zero 4 graphics DTB by default.
It uses the shared board check and existing FAT/FFS layout.
This graphics profile enables HDMI and on-demand NPU preparation.
Keep a separate verified recovery card.

## Graphics mode and recovery

The shared selector's `normal` mode selects the standard Zero 4 DTB. It leaves
the display path disabled and uses observation-only GPU diagnostics. The dedicated
Zero 4 graphics image selects the `graphics` mode at startup. This mode enables
native PowerVR firmware service and the DE3.52 and HDMI providers. With a kernel and DTB that support on-demand NPU preparation, it also
attaches the NPU at stage 0. The first admitted privileged tile ioctl prepares
the NPU. Later calls use the same interface and retain the warm context.
Use a kernel, DTB and PowerVR firmware that match the
[OS boot mode contract](https://github.com/oxtech-ember/EmberBSD/blob/9e63456660e5bafc5c75e5555446b5b32b0a1816/sys/arch/arm/sunxi/docs/a733-boot-modes.md).

Keep the original DTB and boot script available before selecting graphics mode.
Set `ember_boot_mode=graphics` in the optional loader entry. Set `normal` in
the recovery entry.
Keep an independent normal boot route on microSD or a serial console with a
verified way to select the normal DTB. To recover, select normal mode and reboot.
On an image without a mode selector, restore its original boot script and DTB
on the FAT boot partition from another system, then boot the card normally.
Keep the Zero 4 DTB with the Zero 4 board. The Zero 3W diagnostic mode has a
different device tree and does not apply to Zero 4.

A physical reboot verified `setenv ember_boot_mode graphics` with the standard
Zero 4 DTB restored under its normal name and a separate `-graphics.dtb`.
PowerVR firmware service ran at 600 MHz. The render probe passed 115 checks
as an ordinary user. The native KMS frontend attached and waited for HDMI
hot-plug detect with `fault=0`. The normal DTB and `boot-normal.scr` were
preserved for recovery. Emergency fallback was not exercised.
The [offscreen Vulkan evidence](evidence/graphics-offscreen.json) covers KMS with no HDMI sink.
The [virtual Plasma evidence](evidence/plasma-virtual.json) includes captured compositor pixels.
A [separate physical test](evidence/plasma-hdmi.json) recorded the HDMI mode
and active rendering after a warm reboot on [EmberBSD e29c9e337](https://github.com/oxtech-ember/EmberBSD/commit/e29c9e337c3faa4a3c8d0efda3b998636b6a0dcf).
The board revision is unknown.

The [combined graphics and NPU run](evidence/graphics-npu-plasma.json) used a reference
microSD configured to select `graphics` at each boot. Other Zero 4
installations select the loader mode in their own boot entry.

## NPU observation mode

The `normal` loader mode leaves the NPU disabled. Select
`ember_boot_mode=npu-observe` with the matching Zero 4 NPU observation DTB
and kernel to use the explicit diagnostic stages. Follow the
[OS boot mode contract](https://github.com/oxtech-ember/EmberBSD/blob/ff55aa034d41208744ee3e21d5620e1df8156813/sys/arch/arm/sunxi/docs/a733-boot-modes.md).
Keep a separate normal entry for recovery.

The opt-in DTB attaches the diagnostic driver at stage 0. Explicit stages
prepare identification and then admit the fixed INT8 profile. The physical
[execution record](evidence/npu-tile-contours.json) covers an enabled 800 mV
DCDC2 rail, 300 MHz NPU and 200 MHz AHB clocks, and the privileged repeated
tile path. The [baseline observation record](evidence/npu-passive.json)
covers an older kernel that returned `ENOTTY` for the tile ioctl.

Source for the boot baseline: `os-zero4-reference` in [sources.json](../../sources.json).
