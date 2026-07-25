#!/system/bin/sh

# Action button: toggle OTA blocking on/off.
# Requires KernelSU/APatch, or Magisk 28+ for action.sh support.

MODDIR=$(dirname "$0")
STATE_FILE="$MODDIR/state"
TARGETS_FILE="$MODDIR/targets"

if [ -d /data/adb/ksu ]; then
  METHOD=ksu
elif [ -d /data/adb/ap ]; then
  METHOD=apatch
else
  METHOD=magisk
fi

OTA_PACKAGES="
com.oplus.ota
com.oplus.cota
com.cota.notification
com.oplus.romupdate
com.oplus.sau
com.oplus.sauhelper
"

# Canonical target list (same as customize.sh), used to rebuild
# the targets file if it ever goes missing
OTA_DIRS="
/system_ext/app/OTA
/system_ext/app/SystemAppUpdateService
/system_ext/app/SAUHelper
/product/priv-app/Cota
/product/priv-app/NOTIFICATION
/product/app/RomUpdate
"

set_desc() {
  sed -i "s|^description=.*|description=$1|" "$MODDIR/module.prop"
}

hide_dir() {
  if [ "$METHOD" = magisk ]; then
    mkdir -p "$MODDIR/system$1"
    touch "$MODDIR/system$1/.replace"
  else
    # KernelSU/APatch whiteout: char device 0:0 at the target path
    mkdir -p "$MODDIR$(dirname "$1")"
    [ -e "$MODDIR$1" ] || mknod "$MODDIR$1" c 0 0
    chmod 644 "$MODDIR$1" 2>/dev/null
  fi
}

unhide_dir() {
  if [ "$METHOD" = magisk ]; then
    rm -rf "$MODDIR/system$1"
  else
    rm -f "$MODDIR$1"
  fi
}

pkg_present() {
  pm list packages 2>/dev/null | grep -q "^package:$1$"
}

STATE=$(cat "$STATE_FILE" 2>/dev/null)
[ -z "$STATE" ] && STATE=on

# Rebuild the targets file if missing/empty; only trustworthy while
# blocking is OFF (dirs are visible then), otherwise fall back to
# the full canonical list so unhide still cleans everything up
if [ ! -s "$TARGETS_FILE" ]; then
  : > "$TARGETS_FILE"
  for dir in $OTA_DIRS; do
    if [ "$STATE" = on ] || [ -d "$dir" ]; then
      echo "$dir" >> "$TARGETS_FILE"
    fi
  done
fi

echo "======================================="
echo " OxygenOS 16 OTA Blocker"
echo "======================================="

if [ "$STATE" = on ]; then
  echo "- Current state: ON -> deactivating"
  echo ""

  while IFS= read -r dir; do
    [ -n "$dir" ] || continue
    unhide_dir "$dir"
    echo "  [+] unhide $dir"
  done < "$TARGETS_FILE"

  for pkg in $OTA_PACKAGES; do
    if pkg_present "$pkg"; then
      pm enable "$pkg" >/dev/null 2>&1
      echo "  [+] pm enable $pkg"
    fi
  done

  echo off > "$STATE_FILE"

  HIDDEN_LEFT=0
  while IFS= read -r dir; do
    [ -n "$dir" ] || continue
    [ -d "$dir" ] || HIDDEN_LEFT=1
  done < "$TARGETS_FILE"

  if [ "$HIDDEN_LEFT" = 1 ]; then
    set_desc "⭕ OTA blocking OFF — reboot to fully restore hidden apps"
    echo ""
    echo "- OTA blocking is now OFF"
    echo "- Some apps are still mount-hidden:"
    echo "  reboot to fully restore them"
  else
    set_desc "⭕ OTA blocking OFF — updates allowed"
    echo ""
    echo "- OTA blocking is now OFF (effective immediately)"
  fi
else
  echo "- Current state: OFF -> activating"
  echo ""

  while IFS= read -r dir; do
    [ -n "$dir" ] || continue
    hide_dir "$dir"
    echo "  [x] hide $dir"
  done < "$TARGETS_FILE"

  for pkg in $OTA_PACKAGES; do
    if pkg_present "$pkg"; then
      pm disable-user --user 0 "$pkg" >/dev/null 2>&1
      echo "  [x] pm disable $pkg"
    fi
  done

  echo on > "$STATE_FILE"
  set_desc "✅ OTA blocking ON — update components disabled"
  echo ""
  echo "- OTA blocking is now ON (effective immediately)"
  echo "- Visible apps are pm-disabled now;"
  echo "  mount-hiding completes at next reboot"
fi

echo "======================================="
