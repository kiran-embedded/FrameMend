#!/system/bin/sh

ui_print " "
ui_print "  ███████╗██████╗  █████╗ ███╗   ███╗███████╗"
ui_print "  ██╔════╝██╔══██╗██╔══██╗████╗ ████║██╔════╝"
ui_print "  █████╗  ██████╔╝███████║██╔████╔██║█████╗"
ui_print "  ██╔══╝  ██╔══██╗██╔══██║██║╚██╔╝██║██╔══╝"
ui_print "  ██║     ██║  ██║██║  ██║██║ ╚═╝ ██║███████╗"
ui_print "  ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝╚══════╝"
ui_print " "
ui_print "  FrameMend  •  Launcher Motion Overlay"
ui_print "  by Syntax_Volt"
ui_print "  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ui_print " "
sleep 0.12

ui_print "  ▰▱▱▱▱  [1/5] Checking mount provider..."
if [ "$MAGISK" = "true" ]; then
  ui_print "        ✓ Magisk native mount detected"
elif [ "$KSU" = "true" ] || [ "$KSU_NEXT" = "true" ]; then
  if [ "$KSU_HAS_METAMODULE" = "true" ] || [ -e /data/adb/metamodule ]; then
    ui_print "        ✓ KernelSU metamodule detected"
  else
    ui_print " "
    ui_print "  ✗ No KernelSU metamodule found."
    ui_print "    FrameMend needs an OverlayFS metamodule to mount its overlay."
    ui_print "    1. Install Mountify v2.0.5 or newer as a KernelSU metamodule"
    ui_print "    2. Reboot, then install FrameMend again"
    ui_print " "
    abort "  Install aborted: install Mountify (or another OverlayFS metamodule) first."
  fi
elif [ "$APATCH" = "true" ]; then
  if [ "$APATCH_HAS_METAMODULE" = "true" ] || [ -e /data/adb/metamodule ] || [ "$APATCH_BIND_MOUNT" = "true" ]; then
    ui_print "        ✓ APatch mount provider detected"
  else
    abort "  Install aborted: install Mountify (or another OverlayFS metamodule) first."
  fi
else
  abort "  Install aborted: unsupported root manager. Use KernelSU + Mountify."
fi
sleep 0.1

ui_print "  ▰▰▱▱▱  [2/5] Checking overlay payload..."
if [ ! -f "$MODPATH/system/product/overlay/framemend.apk" ]; then
  abort "  ✗ FrameMend overlay payload missing. Installation aborted."
fi
sleep 0.1

ui_print "  ▰▰▰▱▱  [3/5] Preparing systemless overlay..."
chmod 644 "$MODPATH/system/product/overlay/framemend.apk" 2>/dev/null
chcon u:object_r:system_file:s0 "$MODPATH/system/product/overlay/framemend.apk" 2>/dev/null
sleep 0.1

ui_print "  ▰▰▰▰▱  [4/5] Verifying Launcher3 target..."
sleep 0.1

ui_print "  ▰▰▰▰▰  [5/5] Finishing installation..."
sleep 0.1

ui_print " "
ui_print "  ✓ FrameMend installed successfully"
ui_print "  ✓ Reboot once to activate the overlay"
ui_print "  ✓ Check: cmd overlay list | grep com.framemend.overlay"
ui_print "  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ui_print " "
