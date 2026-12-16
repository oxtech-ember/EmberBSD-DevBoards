# Update an installed Zero 4

Use the [installed system update procedure](https://github.com/oxtech-ember/EmberBSD/blob/main/ember/tools/docs/installed-system-update.md) for package and OS updates.

## Two-slot microSD

For a fresh card, select the hardware with `-h orangepi-zero4` and pass the A733 family update profile with `-U ember/image/os-profiles/a733.json`.
Follow the [common image build procedure](https://github.com/oxtech-ember/EmberBSD/blob/main/ember/tools/docs/automatic-system-update.md#build-an-image-with-automatic-updates).
The [A733 description](https://github.com/oxtech-ember/EmberBSD/blob/main/ember/image/os-profiles/a733.json) selects the group profile `a733-ember64-minimal-noldap-comp`, the models `xunlong,orangepi-zero3w` and `xunlong,orangepi-zero4`, the `EMBER64` kernel and the group's device trees. The boot script selects the graphics device tree on the Zero 4.
The card has an EFI boot partition and two FFS roots, `netbsd-root` (A) and `ember-root-b` (B).
Slot B is left unformatted in the image. The updater formats it when it prepares the first candidate.

A distributable image has no network credentials or SSH keys.
Supply the board hostname and the root SSH key in a private site overlay with `-c`, as the image procedure describes.
The Zero 4 reaches the network over its gigabit Ethernet port (`eqos0`) through `dhcpcd`.
Connect the board through the USB-C port that powers it; the other USB-C port does not start the board.

For routine updates, run `ember-update` without arguments as root.
It checks the signed channel, prepares the inactive root, arms one trial boot and restarts the system at once.
It prints `idle` when nothing is left to install.
U-Boot and the A733 watchdog control the trial boot. `ember-update status` and `ember-update history` report the result.

## Verified on 2026-12-16

A generation-zero card booted slot A with markers A/A/- (`osgood.dat`, `osback.dat`, `osnext.dat`).
The signed channel `2026.12.15-amd64-libraries-22d6ec77` has no `os-update-a733-zero4-ember64-minimal-noldap-comp` descriptor, so no signed OS generation was available.
The no-argument `ember-update` printed `idle`, and `available.os_generation` stayed `null`.

The slot transaction was exercised with signed package installs, which use the same inactive root, trial boot and confirmation:

- `ember-update install security/picosha2` found slot B without a superblock, formatted it as FFS and prepared B. The status became `ready` with `reboot_required=true`.
- `ember-update` restarted the board. It booted slot B (`/dev/dk2`), confirmed it, and recorded `confirmed B`. The markers became B/B/-.
- For a failed trial, `/etc/ember-os-health` was replaced with a script that exits 2. `ember-update install devel/tcb-span` prepared slot A.
- `ember-update` restarted the board into the trial of slot A. The health check failed three times (`trial health check failed`). The kernel kept feeding the trial watchdog until its 120-second boot deadline.
- The watchdog then reset the board. U-Boot started the confirmed slot B, and the history recorded `rolled-back A`. Slot B kept `picosha2` and did not receive `tcb-span`.

The original health script was restored afterwards.
An OS generation update on this board still needs a signed A733 group update descriptor, `os-update-a733-ember64-minimal-noldap-comp`, in the release channel.
