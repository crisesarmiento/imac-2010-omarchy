# imac-2010-omarchy

Notes, fixes and tools for running [Omarchy](https://omarchy.org) on a mid-2010 21.5" iMac (`iMac11,2`).

> **Unofficial, not affiliated with Omarchy or Apple.** This is one person's machine. Everything here is tested on that machine only.

## Hardware

| Item | Value |
|---|---|
| Model | iMac 21.5" Mid 2010, `iMac11,2` |
| CPU | Intel Core i3-550 |
| GPU | AMD Evergreen / TeraScale 2 (PCI `1002:68c0`), legacy `radeon` kernel driver + Mesa `r600` |
| Display | Internal panel `eDP-1`, 1920x1080@60 |
| Storage | Original HDD replaced by a Kingston SV300 SATA SSD |
| Software (2026-11-30) | Omarchy 4.6.0rc1, kernel `7.3.6-1-omarchy`, Mesa 26.3.1, Hyprland 0.57.2 |

## Contents

| Path | What | Status |
|---|---|---|
| [`fan/`](fan/) | `imac-hdd-fand`: a small daemon that controls only the HDD-bay fan, because with an SSD the SMC runs it near max (~6100 RPM) | Running on the machine since 2026-11-28 |
| [`research/`](research/) | Fan research notes (CoolerControl, mbpfan, applesmc on the 7.3 hwmon layout), in Spanish | Notes from before the daemon existed |
| [`flicker/`](flicker/) | Screen flicker / black flashes on the legacy radeon GPU | Open, no fix yet |

## Fan daemon

With the original HDD gone, the SMC gets no drive temperature (`TH0O`/`TH1O` read a bogus 9 °C) and keeps `fan2` (label `HDD`) close to its 6300 RPM max. `imac-hdd-fand` takes over **only `fan2`**. The ODD and CPU fans stay with the SMC. It drives `fan2_target` from the hottest of: SSD (`drivetemp`), PSU (`Tp*`), memory (`Tm*`) and ambient (`TA0P`). It has an 1800 RPM floor and a 4500 RPM failsafe if a reading fails, and it hands `fan2` back to the SMC on stop.

Details, curves and verification steps: [`fan/README.md`](fan/README.md) (Spanish).

> **Warning.** This writes to the SMC through `applesmc` and runs as root. It is written for `iMac11,2` on the Linux 7.3+ hwmon layout (`pwmN_enable` / `fanN_target`, where auto is `2`, not `0`). It also understands the older `fanN_manual` layout, but that path is untested here. On another model the fan numbering, sensors and safe limits may differ. Read the code and the config first, and watch temperatures after installing. No warranty (see [LICENSE](LICENSE)).

Install (on the iMac, from a clone of this repo):

```sh
cd fan
./imac-hdd-fand --self-test        # no hardware access
sudo ./install.sh                  # installs the daemon, unit, config and drivetemp, then starts it
journalctl -u imac-hdd-fan -b --no-pager
```

Uninstall (hands `fan2` back to the SMC; it will go back to ~6000 RPM):

```sh
cd fan
sudo ./uninstall.sh
```

## Credits

The fan daemon is inspired by [carcuevas/omarchy-oldmac-tricks](https://github.com/carcuevas/omarchy-oldmac-tricks) by Carlos Cuevas (MIT), written for a 27" mid-2010 iMac. `imac-hdd-fand` is a new, smaller implementation for `iMac11,2`.

## License

[MIT](LICENSE).
