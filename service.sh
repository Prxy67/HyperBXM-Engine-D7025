#!/system/bin/sh
MODDIR=${0%/*}
PROP="$MODDIR/module.prop"
LOG="$MODDIR/health.log"
CONF="$MODDIR/config.txt"
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 5; done

GPU_VOLT_NODE="/proc/gpufreqv2/fix_custom_freq_volt"
GPU_STAT_NODE="/proc/gpufreqv2/gpufreq_status"
CPU_MAX_NODE="/sys/devices/system/cpu/cpufreq/policy6/cpuinfo_max_freq"
CPU_MIN_NODE="/sys/devices/system/cpu/cpufreq/policy6/cpuinfo_min_freq"
CPU_SET_NODE="/sys/devices/system/cpu/cpufreq/policy6/scaling_min_freq"
DDR_PATH="/sys/class/devfreq/mtk-dvfsrc-devfreq"

MAX_CPU6=$(cat "$CPU_MAX_NODE" 2>/dev/null)
MIN_CPU6=$(cat "$CPU_MIN_NODE" 2>/dev/null)
MAX_DDR=$(cat "$DDR_PATH/max_freq" 2>/dev/null)
LOCKED=0
ACTIVE_PKG=""
LAST_WARN=""

load_config() {
    GPU_FREQ=950000
    GPU_VOLT=72500
    LOCK_A78=1
    LOCK_DDR=1
    BOOST_UFS=1
    [ -f "$CONF" ] && . "$CONF"
}

log_event() {
    echo "[$(date '+%H:%M:%S')] $1" >> "$LOG"
    tail -n 30 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
}

get_temp() {
    T=$(cat /sys/class/power_supply/battery/temp 2>/dev/null)
    if [ -n "$T" ]; then
        echo "$((T / 10)).$((T % 10))°C"
    else
        echo "N/A"
    fi
}

apply_boost() {
    load_config
    echo "$GPU_FREQ" "$GPU_VOLT" > "$GPU_VOLT_NODE" 2>/dev/null
    [ "$LOCK_A78" = "1" ] && [ -n "$MAX_CPU6" ] && echo "$MAX_CPU6" > "$CPU_SET_NODE" 2>/dev/null
    [ "$LOCK_DDR" = "1" ] && [ -n "$MAX_DDR" ] && echo "$MAX_DDR" > "$DDR_PATH/min_freq" 2>/dev/null
    if [ "$BOOST_UFS" = "1" ]; then
        for q in /sys/block/sd*/queue; do
            echo 0 > "$q/iostats" 2>/dev/null
            echo 256 > "$q/read_ahead_kb" 2>/dev/null
        done
    fi
}

reset_boost() {
    echo 0 0 > "$GPU_VOLT_NODE" 2>/dev/null
    [ -n "$MIN_CPU6" ] && echo "$MIN_CPU6" > "$CPU_SET_NODE" 2>/dev/null
    [ -d "$DDR_PATH" ] && echo 0 > "$DDR_PATH/min_freq" 2>/dev/null
    for q in /sys/block/sd*/queue; do
        echo 1 > "$q/iostats" 2>/dev/null
        echo 128 > "$q/read_ahead_kb" 2>/dev/null
    done
}

verify_and_update() {
    load_config
    COUNT=$(grep -cve '^\s*$' "$MODDIR/gamelist.txt" 2>/dev/null)
    TEMP=$(get_temp)

    if [ ! -w "$GPU_VOLT_NODE" ] || [ ! -w "$CPU_SET_NODE" ]; then
        DESC="[❌ NODE ERROR] Missing kernel sysfs/procfs permissions! Check root/OTA."
        [ "$LAST_WARN" != "NODE_ERR" ] && log_event "ERROR: Kernel nodes unwritable" && LAST_WARN="NODE_ERR"
        sed -i "s|^description=.*|description=$DESC|" "$PROP"
        return
    fi

    if [ "$1" = "ACTIVE" ]; then
        CUR_VOLT=$(grep -m1 "ReguVolt:" "$GPU_STAT_NODE" 2>/dev/null | sed 's/.*ReguVolt:[[:space:]]*\([0-9]*\).*/\1/')
        CUR_CPU=$(cat "$CPU_SET_NODE" 2>/dev/null)
        CUR_DDR=$(cat "$DDR_PATH/min_freq" 2>/dev/null)
        ISSUES=""

        [ "$CUR_VOLT" != "$GPU_VOLT" ] && ISSUES="${ISSUES}GPU-Volt(${CUR_VOLT}) "
        [ "$LOCK_A78" = "1" ] && [ "$CUR_CPU" != "$MAX_CPU6" ] && ISSUES="${ISSUES}A78-Cap(${CUR_CPU}) "
        [ "$LOCK_DDR" = "1" ] && [ -n "$MAX_DDR" ] && [ "$CUR_DDR" != "$MAX_DDR" ] && ISSUES="${ISSUES}DDR-Drop(${CUR_DDR}) "

        if [ -z "$ISSUES" ]; then
            DESC="[✅ HEALTHY | ⚡ BOOST: $2] Temp: $TEMP | GPU: $((GPU_FREQ/1000))MHz@$((GPU_VOLT/100))mV | A78: 2.5GHz | DDR: 4266Mbps"
            LAST_WARN=""
        else
            DESC="[⚠️ OVERRIDE: ${ISSUES}| ⚡ $2] Temp: $TEMP | Re-locking hardware..."
            if [ "$LAST_WARN" != "$ISSUES" ]; then
                log_event "WARN ($2) at $TEMP: Overridden -> $ISSUES"
                LAST_WARN="$ISSUES"
            fi
            apply_boost
        fi
    else
        DESC="[✅ OK |  IDLE] Temp: $TEMP | $COUNT games armed | All kernel nodes verified"
        LAST_WARN=""
    fi

    sed -i "s|^description=.*|description=$DESC|" "$PROP"
}

: > "$LOG"
log_event "HyperBXM Engine v2.2 started"
verify_and_update "IDLE"

while true; do
    TOP_APP=$(dumpsys activity activities 2>/dev/null | grep -E "mResumedActivity|topResumedActivity" | head -n 1)
    MATCH=0
    FOUND_PKG=""
    while IFS= read -r pkg || [ -n "$pkg" ]; do
        [ -z "$pkg" ] && continue
        case "$TOP_APP" in
            *"$pkg"*) MATCH=1; FOUND_PKG="$pkg"; break ;;
        esac
    done < "$MODDIR/gamelist.txt"

    if [ "$MATCH" -eq 1 ]; then
        if [ "$LOCKED" -eq 0 ]; then
            apply_boost
            LOCKED=1
            ACTIVE_PKG="$FOUND_PKG"
            log_event "BOOST ON: $ACTIVE_PKG"
        fi
        verify_and_update "ACTIVE" "$ACTIVE_PKG"
    else
        if [ "$LOCKED" -eq 1 ]; then
            reset_boost
            LOCKED=0
            log_event "BOOST OFF: $ACTIVE_PKG"
            ACTIVE_PKG=""
        fi
        verify_and_update "IDLE"
    fi
    sleep 3
done
