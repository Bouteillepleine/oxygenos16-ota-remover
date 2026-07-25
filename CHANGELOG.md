# Changelog

## [1.4.0] - 2026-07-25

### Added
- WebUI for KernelSU / APatch managers (**Open WebUI** on the module
  card): live blocking status, per-component and per-package state,
  one-tap toggle, and the last action log. Status is gathered in a
  single batched root exec to stay clear of OxygenOS's repeated-root-exec
  heuristic; the toggle runs the same `action.sh` as the Action button.
- `update.json` + `updateJson=` in `module.prop`, so managers can offer
  updates directly from this repo's releases.

### Changed
- Author rebranded **YxxX → XxxY**.
- `action.sh` now rebuilds a missing or empty targets file from the
  canonical component list instead of silently toggling nothing.

## [1.3.0] - 2026-07-17

### Changed
- Renamed to **OxygenOS 16 OTA Blocker**; module id is now
  `oxygenos16-ota-blocker`. Because the id changed, this installs as a
  new module — if you are upgrading from a "Remover" build, remove the
  old `oxygenos16-ota-remover` module in your manager.

## [1.2.0] - 2026-07-17

### Added
- Action button (`action.sh`): toggle OTA blocking on/off directly from the
  root manager's module card (KernelSU/APatch, or Magisk 28+). Activating is
  immediate (`pm disable`); mount-hiding aligns at the next reboot.
- Live status on the module card: the description line updates to show
  whether blocking is ON or OFF, including a reboot hint when apps are
  still mount-hidden after deactivating.
- Persistent toggle state: `service.sh` respects the state across reboots
  and skips the pm fallback while blocking is off.

## [1.1.0] - 2026-07-17

### Added
- `/system_ext/app/SAUHelper` (`com.oplus.sauhelper`) target — companion of
  SystemAppUpdateService that was previously missed.
- `com.oplus.sau` and `com.oplus.sauhelper` added to the pm fallback and
  uninstall re-enable lists.

### Fixed
- Magisk overlays now actually mount: `.replace` markers are created under
  `$MODPATH/system/...` (magic mount does not read top-level `/product` or
  `/system_ext` module dirs).
- Uninstall now reliably re-enables OTA packages: when run early in boot
  (Magisk removes modules at post-fs-data, before the package manager is
  up), a detached waiter re-enables them once boot completes.
- Package checks are exact-anchored so e.g. `com.oplus.ota` cannot match a
  longer package name.

## [1.0.0] - 2026-02-16

### Added
- Initial release: removes OTA update components from OxygenOS 16 via
  directory whiteouts/overlays with a boot-time `pm disable` fallback.
