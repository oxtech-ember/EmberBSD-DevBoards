# Interfaces and current support

| Function | Current bounded evidence |
|---|---|
| Ethernet | Gigabit full-duplex YT8531 with measured RGMII delays. The combined CPU6 graphics profile sustained TCP above 933 Mbit/s. One short UDP receive trial lost 180 datagrams at the socket-buffer boundary. |
| Wi-Fi | AIC8800D80 on 2.4 and 5 GHz; WPA3-SAE and VHT80 at 5 GHz. With batched SDIO transfers, TCP to a Mac on the same channel ran at 93 Mbit/s out and 58 Mbit/s in, with 81% and 65% fewer SDIO interrupts. FT reassociation does not complete with firmware 0x06090101 |
| Bluetooth | Classic inquiry, service query, Secure Connections pairing and stored-key reconnect; BLE unsupported in the cited implementation |
| CPU and temperature | Eight cores, five calibrated sensors and speed-grade 0x04 voltage/frequency operation |
| PMIC and I2C | AXP8191 outputs read, two core supplies driven; always-on I2C works |
| GPIO | Pinmux, outputs and the active-low PL9 interrupt tested |
| RTC and watchdog | RTC retained time across reboot; watchdog tested |
| USB-C | High-speed storage read at 22 MB/s in one plug orientation. A Logitech `046d:c534` receiver used `ums` and `wsmouse`. The operator confirmed cursor movement. SuperSpeed remains untested. |
| USB-A controllers | EHCI/OHCI attach; external devices not tested |
| Random generator | Crypto engine generator seeds the kernel |
| Audio and fan | No accepted audio or fan-control path |
| GPU | The opt-in graphics DTB enabled PowerVR firmware service at 600 MHz. BVNC 36.56.104.183 and the native DRM driver were verified. Mesa 26.3.0 read back 256 expected RGBA8 pixels through its PowerVR Vulkan ICD without a display. |
| Plasma | A separate Virtual-0 test captured the desktop and completed logout. The physical test showed active KWin composition through Zink and OpenGL ES 3.1 on PowerVR B-Series BXM-4-64 MC1. |
| HDMI | Stock Plasma ran on physical HDMI at 1280 × 1024 and 60.020 Hz. On EmberBSD 0cba9eb9d, CPU-filled KMS completed 2000 flips in 33.453 and 33.422 seconds. The first run skipped two field steps. The quiet repeat had no skips. Cold boot, hotplug, and extended display operation remain unqualified. |
| NPU | The opt-in DTB and privileged tile ioctl ran the fixed INT8 profile at 300 MHz. The 24-frame 96 × 96 clip and cold and warm runs of a 720 × 540 frame matched the CPU reference. |

Wi-Fi requires `fmacfw_8800d80_u02.bin`; Bluetooth requires four vendor patch files.
The [SDIO command test](evidence/wifi-sdio-commands.json) compares interrupts and throughput with the earlier kernel. The [D80 FT test](evidence/wifi-ft-d80.json) records the reassociation orders that the firmware did not complete. The [signal test](evidence/wifi-signal-poll.json) checks the RSSI, channel width and centre frequency that `signal_poll` reports. The [signal monitor test](evidence/wifi-signal-monitor.json) checks the threshold events that bgscan uses.
Their implementation owner is EmberBSD `aicwf`; firmware is not redistributed by this catalog.
The cited profile does not advertise 802.11ac or 802.11ax.
Qualify Zero 4 radio and accelerator behavior with evidence for Zero 4; identify Zero 3W results as separate evidence.

The FUSB302 signals the USB-C data port on PL9. The VBUS switch uses PL8.
The [interrupt test](evidence/typec-irq.json) covers two storage attachment
and removal cycles. The I2C controller stayed idle with the port empty.
SuperSpeed PHY lock alone does not prove USB3 traffic.
The controller bus clock must remain 24 MHz for frame timing.
The source reports no sustained-use acceptance.

See the [offscreen Vulkan evidence](evidence/graphics-offscreen.json) and
[virtual Plasma session evidence](evidence/plasma-virtual.json) for inputs and limits.
The [physical Plasma evidence](evidence/plasma-hdmi.json) covers the monitor and pointer.
A [paired MDIO comparison](evidence/plasma-hdmi-mdio.json) measured a lower
95th percentile for native KMS intervals. It also records two Plasma workloads
and a bidirectional Gigabit Ethernet transfer.
The [KWin DRM margin test](evidence/plasma-drm-margin-073d12427.json) records lower Qt and CRTC rates at 1000 µs in one fixed-size window scene.
Two [KWin frame traces](evidence/plasma-renderloop-073d12427.json) measured about 30 framebuffer changes per second. For the verified dropped frames, KWin checked buffer readiness about 13 ms before the eligible refresh.
The [gigabit Ethernet baseline](evidence/ethernet-baseline.json) records TCP throughput, UDP loss and interrupt rates with Plasma locked and stopped.
The [MDIO lock test](evidence/ethernet-mdio-lock.json) records paced echo timings and ten-minute receive runs with concurrent PHY queries.
The [interrupt affinity test](evidence/ethernet-irq-affinity.json) compares TCP and UDP transfers on CPU0 and CPU6.
The [Qt render loop comparison](evidence/plasma-qt-render-loop.json) measures Qt swaps and HDMI framebuffer changes with the threaded and basic loops.
The [graphics-only build](evidence/graphics-720872134.json) and the [build with the combined Ethernet profile](evidence/graphics-073d12427.json) each completed 2000 consecutive flips, both Qt workloads, and the NPU test.
The [shared PowerVR and DRM build](evidence/graphics-0cba9eb9d.json) repeats those workloads, records both native KMS runs, and compares sampled CRTC states and CPU6 Ethernet.
The [board-specific 1000 Hz check](evidence/graphics-b66333b44.json) verifies native KMS, two stock Plasma workloads, reference NPU compute, and Ethernet and Wi-Fi transfers.
The [display CCU aperture check](evidence/graphics-367ee48ed.json) repeats the native KMS, stock Plasma and NPU workloads with the production aperture cache. The separate diagnostic comparison measures shorter display preparation and post-RCQ intervals.
A separate [100 Hz and 1000 Hz comparison](evidence/graphics-hz1000-comparison.json) records shorter timer wake delays, a higher sampled CRTC rate, and fewer Qt swaps in one scene.
The [combined Ethernet test](evidence/ethernet-combined-073d12427.json) records CPU6 interrupt placement, IPv4 throughput and process CPU, a single TX tail, and wire checksums.
The [follow-up Ethernet tests](evidence/ethernet-followup-073d12427.json) compare UDP socket drops at two buffer sizes and whole-board TCP CPU per delivered gigabit.
The [EQOS hardware and interrupt test](evidence/ethernet-dma-media-irq.json) records DMA address width, PHY query times and interrupt counts per CPU.
Separate tests cover the [receive watchdog](evidence/ethernet-rx-riwt.json), [transmit interrupt interval](evidence/ethernet-tx-ioc.json) and [IPv4 checksums](evidence/ethernet-ipv4-checksum.json).
In a separate Qt/Vulkan test, the window produced approximately 1 to 1.3
`frameSwapped` signals per second with KWin blur enabled. With blur disabled,
it produced approximately 12 to 13. This result applies to the tested workload.

[Ports source revision 9de0dcd9](https://github.com/oxtech-ember/EmberBSD-Ports/commit/9de0dcd99b83d6e9a330b9c366ec952cdefc484e)
checks DRM event readiness before KWin dispatch. The separately verified
signed package is `plasma6-kwin-6.8.3nb1`, SHA-256
`1705b0dbe1be1202fb6d0f6300bc1b3693cd1e7ba5d7bc53cc32e733c48cb1f7`.
See the [signed release metadata](https://emberbsd-pkg.oxteam.me/current/metadata/578776c62d19f3f1f0f7c64f7ca1309de8a04c42bcdce3b3c00d506dbe9d7ff5/release.p7m).
The [native NPU evidence](evidence/npu-tile-contours.json) records the exact
identity, inputs and checked results. The [NPU observation evidence](evidence/npu-passive.json)
covers the earlier diagnostic attach and baseline ioctl refusal.
The [combined graphics and NPU run](evidence/graphics-npu-plasma.json) covers direct
privileged tile submission during hardware-accelerated virtual Plasma.

Source for the earlier interface evidence: `os-zero4-reference` in [sources.json](../../sources.json).
