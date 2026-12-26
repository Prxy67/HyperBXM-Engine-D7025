# ⚡ HyperBXM Engine [D7025-Ultra]

A lightweight, self-healing **KernelSU / KernelSU Next / Magisk** performance & undervolt module engineered specifically for the **Poco M7 Pro 5G** (**MediaTek Dimensity 7025 Ultra / IMG BXM-8-256 PowerVR GPU**).

Instead of relying on aggressive thermal-disabler mods that risk overheating your device 24/7, **HyperBXM Engine** dynamically locks your GPU, Cortex-A78 performance cores, DDR memory, and UFS storage *only* when a supported game is in the foreground—then restores stock power-saving scaling 3 seconds after you exit.

---

##  Key Features

* **PowerVR GPU Frequency Lock & Undervolt:** Pins the **IMG BXM-8-256** to **950 MHz @ 725 mV** (down from stock `756.25 mV`) via `/proc/gpufreqv2/fix_custom_freq_volt` for sustained peak clocks with lower heat.
* **Cortex-A78 Big-Core Pinning:** Locks `policy6` (**2× Cortex-A78 @ 2500 MHz**) during gameplay while letting the 6× Cortex-A55 efficiency cores scale naturally to preserve thermal headroom.
* **DDR DRAM Bandwidth Lock:** Eliminates memory downclock stutters (`4266 Mbps → 800 Mbps` dips) via `/sys/class/devfreq/mtk-dvfsrc-devfreq`.
* **UFS Storage I/O Optimization:** Doubles read-ahead to `256 KB` and disables `iostats` overhead during gameplay to eliminate map/chunk loading freezes.
* **Self-Healing Hardware Audit & Live Status:** Checks hardware registers every 3 seconds, displays live telemetry directly on the module card in KernelSU Next, and automatically re-applies clocks if HyperOS attempts to override them.
* **One-Tap Diagnostic Button (`action.sh`):** Tap the **Action (`▶`)** button on the module card to view real-time GPU/CPU/DDR frequencies and recent self-check logs.

---

##  Real-World Benchmark Results (OpenMonitor — Poco M7 Pro 5G)

Tested in **Stumble Guys** (4+ minute match, stock thermal daemon intact):

| Metric | Stock (Unmodified) | HyperBXM Engine v2.2 (+ Cooler) | Improvement |
| :--- | :---: | :---: | :---: |
| **Average FPS** | 68.9 FPS | **87.3 FPS** | **+26.7% (+18.4 FPS)** |
| **1% Low FPS** | 28.2 FPS | **43.4 FPS** | **+53.9% (+15.2 FPS)** |
| **5% Low FPS** | 28.4 FPS | **50.6 FPS** | **+78.2% (+22.2 FPS)** |
| **Minimum FPS** | 28.2 FPS | **43.4 FPS** | **Zero loading freezes** |
| **Smoothness (>45 FPS)** | ~85.0% | **98.9%** | Near-locked frame pacing |
| **Battery Temp (Avg)** | 39.4°C | **38.8°C** | Cooler than stock |

---

## ️ Installation & Configuration

1. Download **`HyperBXM-Engine-v2.2-D7025U.zip`** from the [Releases](../../releases) page.
2. Flash it in **KernelSU Next**, **KernelSU**, or **Magisk**, then **reboot**.
3. **Add Your Own Games:** Append any game's package name to `/data/adb/modules/pvr_autolock/gamelist.txt` (applies live within 3 seconds—no reboot required).
4. **Customize Voltages / Toggles:** Edit `/data/adb/modules/pvr_autolock/config.txt` to adjust `GPU_VOLT` (use `75625` for stock voltage or `72500` for tested undervolt) or toggle CPU/DDR/UFS locks.

---

## ⚠️ Disclaimer

* Built and verified on the **Poco M7 Pro 5G (MediaTek Dimensity 7025 Ultra / MT6855)**. The installer automatically aborts on unsupported SoCs.
* Every chip's silicon quality varies slightly. If you experience any screen freeze at `GPU_VOLT=72500` (725 mV), force-reboot your device and raise `GPU_VOLT` to `73750` or `75625` (stock) in `config.txt`.
