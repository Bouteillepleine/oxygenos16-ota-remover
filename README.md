# OxygenOS 16 OTA Blocker

Root module that completely stops OxygenOS 16 from downloading, nagging
about, or flashing system updates — with an on/off toggle right on the
module card.

## Compatibility

**Device-specific:** OxygenOS 16 / ColorOS 16 (OnePlus, OPPO) only. It
targets the oplus OTA components listed below; on any other ROM every
target is simply skipped and the module does nothing. Verified on a
OnePlus 15 (OxygenOS 16, ROW).

## What it removes

| Component | Package | What it does |
|---|---|---|
| `/system_ext/app/OTA` | `com.oplus.ota` | The Software Update app — the only client of `update_engine`, i.e. the thing that actually flashes firmware |
| `/system_ext/app/SystemAppUpdateService` | `com.oplus.sau` | Silent background updates of OnePlus system apps |
| `/system_ext/app/SAUHelper` | `com.oplus.sauhelper` | Helper for the above |
| `/product/priv-app/Cota` | `com.oplus.cota` | Carrier/regional customization payloads |
| `/product/priv-app/NOTIFICATION` | `com.cota.notification` | COTA nag notifications (not present on all firmwares) |
| `/product/app/RomUpdate` | `com.oplus.romupdate` | Online configuration updates |

Missing directories are skipped gracefully, so regional firmware
differences are fine. `update_engine` itself is left alone — it is
passive and has no remaining client. Google Play system updates
(Mainline) are deliberately not touched.

Blocking works in two layers:

1. **Mount layer** — the app directories are whiteouted (KernelSU/APatch)
   or `.replace`-overlaid (Magisk) at boot.
2. **pm fallback** — `service.sh` disables any OTA package still visible
   after boot (e.g. `com.oplus.ota` surviving as an updated copy in
   `/data`).

## Toggle from the module card

The module ships an `action.sh`, so KernelSU / APatch / Magisk 28+
managers show an **Action** button on the module card:

- **Activate** — takes effect immediately (packages are pm-disabled on
  the spot; mount-hiding completes at the next reboot).
- **Deactivate** — pm-visible packages come back immediately; apps hidden
  by the boot-time mount return after a reboot.

The card's description line always shows the current state
(`✅ OTA blocking ON` / `⭕ OTA blocking OFF`), including a reboot hint
when one is needed. The state persists across reboots.

## WebUI

On KernelSU / APatch managers with WebUI support, the module card also
offers **Open WebUI**: a status page showing whether blocking is on,
the live state of every targeted directory (hidden / pending reboot /
restored) and OTA package (disabled / enabled / not present), a one-tap
toggle, and the output of the last toggle run. The toggle drives the
same `action.sh` as the Action button, so both stay in sync.

## Install

Flash the release zip in your root manager (KernelSU, APatch, or
Magisk 24+; the Action button needs Magisk 28+), then reboot.

## Uninstall

Remove the module in your manager. OTA packages are automatically
re-enabled — immediately on KernelSU/APatch, or right after the next
boot completes on Magisk — and the hidden apps return on reboot.

## Build

```sh
./build.sh          # produces build/oxygenos16-ota-blocker-vX.Y.Z.zip
./release.sh patch  # bump version, build, commit, tag
```

Pushing a `v*` tag triggers the GitHub Actions release workflow.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
