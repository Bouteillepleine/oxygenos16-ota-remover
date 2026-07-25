#!/system/bin/sh

SKIPUNZIP=1

# OTA-related app directories to remove
OTA_DIRS="
/system_ext/app/OTA
/system_ext/app/SystemAppUpdateService
/system_ext/app/SAUHelper
/product/priv-app/Cota
/product/priv-app/NOTIFICATION
/product/app/RomUpdate
"

ui_print "======================================="
ui_print " OxygenOS 16 OTA Blocker"
ui_print " by XxxY"
ui_print "======================================="
ui_print ""

if [ "$KSU" = true ]; then
  ui_print "- Root method: KernelSU (v${KSU_VER_CODE})"
elif [ "$APATCH" = true ]; then
  ui_print "- Root method: APatch"
else
  ui_print "- Root method: Magisk (v${MAGISK_VER_CODE})"
fi

ui_print "- Android API: $API"
ui_print ""
ui_print "- Removing OTA components:"

# Only act on directories that actually exist on this firmware
EXISTING=""
for dir in $OTA_DIRS; do
  if [ -d "$dir" ]; then
    ui_print "  [x] $dir"
    EXISTING="$EXISTING $dir"
  else
    ui_print "  [-] $dir (not found, skipping)"
  fi
done

if [ "$KSU" = true ] || [ "$APATCH" = true ]; then
  # KernelSU/APatch: whiteout the directories via the REMOVE list
  REMOVE="$EXISTING"
else
  # Magisk: magic mount only walks $MODPATH/system, so the .replace
  # overlays for /product and /system_ext must be nested under it
  for dir in $EXISTING; do
    mkdir -p "$MODPATH/system$dir"
    touch "$MODPATH/system$dir/.replace"
  done
fi

# Copy scripts + WebUI
unzip -o "$ZIPFILE" module.prop service.sh action.sh uninstall.sh -d "$MODPATH" >&2
unzip -o "$ZIPFILE" "webroot/*" -d "$MODPATH" >&2

# Record toggle state + target dirs for action.sh / service.sh
echo on > "$MODPATH/state"
: > "$MODPATH/targets"
for dir in $EXISTING; do
  echo "$dir" >> "$MODPATH/targets"
done
sed -i "s|^description=.*|description=✅ OTA blocking ON — active after reboot|" "$MODPATH/module.prop"

ui_print ""
ui_print "- OTA removal will take effect after reboot"
ui_print "- service.sh will disable OTA packages as fallback"
ui_print "- Use the Action button in your manager to"
ui_print "  toggle blocking on/off"
ui_print "- KernelSU/APatch: a WebUI is also available"
ui_print "  (Open WebUI on the module card)"
ui_print ""
ui_print "======================================="
ui_print " Installation complete!"
ui_print "======================================="
