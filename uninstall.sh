#!/system/bin/sh

# Re-enable OTA packages when the module is removed.
#
# Magisk runs this script early in the next boot (post-fs-data),
# before the package manager service is up — in that case detach
# a waiter that re-enables the packages once boot completes.
# KernelSU/APatch run it from the manager on a fully booted
# system, where the re-enable happens immediately.

PATH=/system/bin:$PATH

OTA_PACKAGES="
com.oplus.ota
com.oplus.cota
com.cota.notification
com.oplus.romupdate
com.oplus.sau
com.oplus.sauhelper
"

reenable() {
  until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 5
  done
  # Extra delay to ensure package manager is ready
  sleep 10
  for pkg in $OTA_PACKAGES; do
    if pm list packages 2>/dev/null | grep -q "^package:${pkg}$"; then
      pm enable "$pkg" 2>/dev/null
    fi
  done
}

if [ "$(getprop sys.boot_completed)" = "1" ]; then
  reenable
else
  ( reenable ) >/dev/null 2>&1 &
fi
