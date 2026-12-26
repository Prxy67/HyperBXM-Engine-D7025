#!/system/bin/sh
ui_print "=========================================="
ui_print "  HyperBXM Engine [D7025-Ultra] v2.2"
ui_print "=========================================="

if [ ! -e "/proc/gpufreqv2/fix_custom_freq_volt" ]; then
    abort "! Unsupported device: /proc/gpufreqv2 not found. Built for MediaTek Dimensity 7025 / PowerVR BXM GPUs."
fi

ui_print "- Verified MediaTek gpufreqv2 & PowerVR IMG BXM interface"
ui_print "- Installing self-healing game booster daemon..."
set_perm_recursive "$MODPATH" 0 0 0755 0755
chmod 0644 "$MODPATH/config.txt" "$MODPATH/gamelist.txt"
