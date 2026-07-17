#!/system/bin/sh

# Belt-and-suspenders: disable OTA packages via pm after boot
# This catches cases where the overlay alone isn't enough
# (e.g. com.oplus.ota surviving as an updated copy in /data)

MODDIR=$(dirname "$0")

OTA_PACKAGES="
com.oplus.ota
com.oplus.cota
com.cota.notification
com.oplus.romupdate
com.oplus.sau
com.oplus.sauhelper
"

set_desc() {
  sed -i "s|^description=.*|description=$1|" "$MODDIR/module.prop"
}

# Wait for boot to complete
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 5
done

# Extra delay to ensure package manager is ready
sleep 10

# Respect the action.sh toggle: do nothing while blocking is off
STATE=$(cat "$MODDIR/state" 2>/dev/null)
[ -z "$STATE" ] && STATE=on

if [ "$STATE" = off ]; then
  set_desc "⭕ OTA blocking OFF — updates allowed"
  exit 0
fi

for pkg in $OTA_PACKAGES; do
  if pm list packages 2>/dev/null | grep -q "^package:${pkg}$"; then
    pm clear "$pkg" 2>/dev/null
    pm disable-user --user 0 "$pkg" 2>/dev/null
  fi
done

set_desc "✅ OTA blocking ON — update components disabled"
