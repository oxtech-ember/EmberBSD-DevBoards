# Allwinner A733 SBC, vendor model `Zero 4`

An eight-core microSD and gigabit Ethernet reference with AIC8800D80 wireless. Shared silicon does not transfer Zero 3W accelerator acceptance to this board.

[Boot and recovery](boot.md) · [Interfaces and current support](interfaces.md) · [Design transfer](design.md) · [Machine-readable profile](board.json)

The graphics DTB has [offscreen Vulkan evidence](evidence/graphics-offscreen.json) and
[accelerated Plasma with captured desktop pixels on a virtual output](evidence/plasma-virtual.json).
The [native NPU evidence](evidence/npu-tile-contours.json) covers 24 offline
96 × 96 parts-contour frames and cold and warm runs of a single 720 × 540
frame with the fixed INT8 model. A separate [combined graphics and NPU run](evidence/graphics-npu-plasma.json)
covers on-demand NPU preparation and two clip runs in an accelerated virtual Plasma session.
The `normal` loader mode leaves the NPU disabled.
A [physical Plasma test](evidence/plasma-hdmi.json) verified HDMI output and USB-C pointer input.
A [KMS and GPU interrupt comparison](evidence/kms-gpu-irq.json) measured 2000 native flips and two Qt scenes.
One buffered run presented a new buffer at every 60 Hz refresh. The Qt clients reported about 30 swaps/s.
The [idle comparison](evidence/idle-profiles.json) covers both boot profiles with HDMI disconnected.
The [CPU idle test](evidence/psci-idle.json) compares WFI and PSCI core power-down on the graphics profile.
The [cluster idle test](evidence/cluster-idle.json) separates wake timer behavior from load-based frequency control.
The [primary tick test](evidence/primary-tick.json) compares timer interrupts and idle returns with both cluster settings.
The [USB-C test](evidence/typec-irq.json) compares polling and PL9 interrupts with the same idle graphics profile.
While waiting for a display, the graphics profile keeps 64 MiB for KMS.
Use `normal` for applications that need no display, GPU rendering or NPU service.
The board revision is unknown.

Source for the original platform baseline: `os-zero4-reference` in [sources.json](../../sources.json).
