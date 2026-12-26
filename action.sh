#!/system/bin/sh
MODDIR=${0%/*}
echo "=========================================="
echo "  HyperBXM Engine [D7025-Ultra] v2.1"
echo "=========================================="
echo "Status : $(grep '^description=' "$MODDIR/module.prop" | cut -d= -f2-)"
echo ""
echo "--- Live Hardware Check ---"
grep -E "Index:|FmeterFreq|ReguVolt" /proc/gpufreqv2/gpufreq_status | head -n 4
echo "A78 Min Freq : $(cat /sys/devices/system/cpu/cpufreq/policy6/scaling_min_freq) kHz"
echo "DDR Min Freq : $(cat /sys/class/devfreq/mtk-dvfsrc-devfreq/min_freq) Hz"
echo ""
echo "--- Recent Self-Check Log ---"
tail -n 10 "$MODDIR/health.log" 2>/dev/null || echo "No events logged yet."
