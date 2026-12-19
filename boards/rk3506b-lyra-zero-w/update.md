# Update an installed Lyra Zero W

Use the [installed system update procedure](https://github.com/oxtech-ember/EmberBSD/blob/main/ember/tools/docs/installed-system-update.md) for package and OS updates.

## Two-slot microSD

For a fresh card, select the hardware for the Luckfox Lyra Zero W and pass the `earmv7hf` group update profile with `-U ember/image/os-profiles/earmv7hf.json`.
Follow the [common image build procedure](https://github.com/oxtech-ember/EmberBSD/blob/main/ember/tools/docs/automatic-system-update.md#build-an-image-with-automatic-updates).
The [earmv7hf description](https://github.com/oxtech-ember/EmberBSD/blob/ac67e5e4d5b79f651555cb27d800ebcbef410ee1/ember/image/os-profiles/earmv7hf.json) selects the group profile `earmv7hf`, the model `luckfox,lyra-zero-w`, the ARMv7 `GENERIC` kernel, the device tree `rockchip/rk3506b-luckfox-lyra-zero-w.dtb`, the target `earmv7hf` with ABI `netbsd-11.99.11`, and the sets `boot`, `base`, `etc` and `comp`.

The card uses a GPT with four partitions:

| Partition | Label | Contents |
|---|---|---|
| 4 | `uboot` | FIT with OP-TEE and U-Boot for the factory SPL, at LBA 20480 |
| 1 | `EFI` | FAT boot partition with `boot.scr`, the kernel, the DTB and the slot markers |
| 2 | `netbsd-root` | FFS root of slot A |
| 3 | `ember-root-b` | FFS root of slot B |

The `uboot` partition keeps the Armbian U-Boot FIT that the factory SPL 2017.09 loads, as described in [boot and recovery](boot.md).
The trial boot is controlled by U-Boot and the DesignWare watchdog `dwcwdt0` (15-second period).

A distributable image has no network credentials or SSH keys.
Supply the board hostname, the Wi-Fi settings and the root SSH key in a private site overlay, as the image procedure describes.
The board reaches the network over its USB Wi-Fi radio (`aicwf0`) through `wpa_supplicant` and `dhcpcd`.

### Wi-Fi station files

Normal Wi-Fi station mode needs the six-file AIC8800DC U02 factory kit `g0a86431` in `/libdata/firmware/aic8800dc/`:

- `fmacfw_patch_8800dc_u02.bin`
- `fmacfw_patch_tbl_8800dc_u02.bin`
- `fmacfw_calib_8800dc_u02.bin`
- `aic8800dc_u02_tables.bin`
- `aic_userconfig_8800dc.txt`
- `aic_powerlimit_8800dc.txt`

The base set does not ship these files. Without them, `dmesg` reports `uaicfw0: station files unavailable (error 2)` and `aicwf0` stays in passive receive only, so the board has no network and cannot check for updates.
Put the kit in the private site overlay so that it is installed with the image.
The slot installer copies the running root from a snapshot into the inactive slot and extracts the new base set with `--exclude ./libdata/firmware`, so locally installed station files stay in place across slot switches. This follows from the installer source; a slot switch on this board has not been run yet.

### Clock

The board has no battery-backed RTC. The signed channel check needs a correct clock; with a stale clock `ember-update` records `signed channel is not yet valid. Check the system clock.`
Enable time synchronisation in `/etc/rc.conf`:

```
ntpdate=YES
ntpd=YES
ntpdate_flags="-b -s -4"
ntpd_flags="-4"
dhcpcd_flags="-w -C wpa_supplicant aicwf0"
```

`dhcpcd` runs in the background by default (`-b`), so `ntpdate` started before the DHCP lease and failed with `Temporary failure in name resolution`.
With `-w`, `dhcpcd` waits for the lease first. `-4` makes `ntpdate` and `ntpd` use IPv4 servers, because the board has no global IPv6 route.

For routine updates, run `ember-update` without arguments as root, or leave the `ember_update` service enabled.
`ember-update check` verifies the signed channel, and `ember-update status` reports the running and confirmed slots.

## Verified on 2026-12-19

The two-slot `earmv7hf` image was written to the microSD and booted on slot A.
The kernel listed `dk0` `EFI`, `dk1` `netbsd-root`, `dk2` `ember-root-b` and `dk3` `uboot`, and mounted `/dev/dk1` as `/`.
The installed OS is `EmberBSD:57ffc0b4d8de701de7c46e50ba016e7c5c685e14`, profile `earmv7hf`, generation 1, matching the published release `os-earmv7hf-57ffc0b4d8de701d-g1`.

The first boot had no station files, so Wi-Fi stayed passive. After the `g0a86431` kit was installed, `dmesg` reported `uaicfw0: station files verified: g0a86431`, `aicwf0` associated, and the board accepted SSH as `ember-lyra-rk3506-01.local` at `192.168.70.147`.

After the clock settings above, the board was rebooted with `shutdown -r now` and came back without manual steps.
UART0 showed the factory SPL, Armbian U-Boot, `station files verified: g0a86431`, the DHCP lease, and `Setting date via ntp.` without an error.
`ntpdate` stepped the clock by +9.54 seconds, and `ntpd` reached `sync_ntp`, stratum 3. The board clock matched the host.
`ember-update check` printed `idle` and exited 0. `ember-update status` reported `status: idle`, `running_slot: A`, `confirmed_slot: A` and `last_error: null`. The slot markers were `osgood.dat` A, `osback.dat` A and `osnext.dat` `-`.
`wdogctl` listed `dwcwdt0`.

A signed OS generation update and a slot switch with rollback have not been run on this board yet.
See the [reboot evidence](evidence/two-slot-reboot.json).
