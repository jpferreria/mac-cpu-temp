# cpu-temp

A native, ultra-lightweight macOS menu bar utility designed specifically for Apple Silicon (MacBook Air & MacBook Pro). Displays real-time CPU and SoC die temperatures in Celsius with a dynamic status bar icon, Apple Intelligence insights, and native Siri App Intents.

[![Platform: macOS](https://img.shields.io/badge/platform-macOS%2012.0%2B-blue.svg)](https://apple.com/macos)
[![Architecture: arm64](https://img.shields.io/badge/arch-Apple%20Silicon%20(M1--M4)-brightgreen.svg)]()
[![Permissions: Zero Root](https://img.shields.io/badge/permissions-zero%20root%20%2F%20no%20sudo-success.svg)]()
[![Release](https://img.shields.io/github/v/release/jpferreria/mac-cpu-temp?color=blue)](https://github.com/jpferreria/mac-cpu-temp/releases)
[![Homebrew Cask](https://img.shields.io/badge/homebrew-cask-orange.svg)](https://github.com/jpferreria/homebrew-tap)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](LICENSE)

---

## Overview

Unlike older Intel Macs or battery-heavy command-line tools that rely on `sudo powermetrics`, **`cpu-temp`** directly queries Apple Silicon's hardware thermal sensors through `IOHIDEventSystemClient`. It runs entirely in user-space with **zero root privileges** and is engineered specifically to prevent battery drain on fanless MacBook Air laptops.

<p align="center">
  <img src="assets/screenshot.png" alt="cpu-temp running in macOS Menu Bar" width="340">
</p>

```text
[ Menu Bar Glance ]
┌──────────────────────────────────────────────┐
│  ...  [🔋 92%]  [📶]  [ 🌡️ 36°C ]  Sun Oct 4 │
└───────────────────────────┬──────────────────┘
                            │ (Click)
┌───────────────────────────▼──────────────────────────┐
│  cpu-temp  •  Mac16,12 (Apple Silicon)               │
├──────────────────────────────────────────────────────┤
│  Max CPU Temp:       36.8°C                          │
│  Average SoC Temp:  35.8°C                          │
│  Battery Temp:       33.0°C                          │
│  Storage (NAND):    35.0°C                          │
├──────────────────────────────────────────────────────┤
│  Apple Intelligence & Insights                       │
│  Thermal State:     Normal (Headroom: 63°C)          │
│  Thermal Trend:     Stable (±0°C/min)                │
│  Diagnostic:        Safe thermal envelope for ...    │
│  Copy AI Diagnostics (JSON)                       ⌘C │
│  Voice: "Hey Siri, what's my CPU temp?"              │
├──────────────────────────────────────────────────────┤
│  SoC Sensors (24)                                  ▶ │
│  Other Sensors (12)                                ▶ │
├──────────────────────────────────────────────────────┤
│  Update Interval                                   ▶ │
│  Temperature Unit                                  ▶ │
│  ✓ Launch at Login                                   │
├──────────────────────────────────────────────────────┤
│  Refresh Now                                     ⌘R  │
│  Quit cpu-temp                                   ⌘Q  │
└──────────────────────────────────────────────────────┘
```

---

## Key Features

- **Menu Bar Display**: Real-time temperature readout (e.g., `36°C`) with an adaptive SF Symbol thermometer icon (`thermometer.low`, `thermometer.medium`, `thermometer.high`).
- **Apple Intelligence & Siri Integration**:
  - Native **App Intents** & **App Shortcuts** registered for voice and text prompts (*"Hey Siri, what's my CPU temperature?"*, *"Is my Mac overheating?"*).
  - **Smart Thermal Insights Engine**: Computes thermal velocity (°C/min), operational state (`Normal`, `Warm`, `Elevated`, `High`, `Critical`), and safe headroom before thermal throttling.
  - **AI Diagnostics Export**: One-click "Copy AI Diagnostics (JSON)" (`⌘C`) in the menu bar to paste live system telemetry directly into LLMs (ChatGPT, Claude, Gemini) for troubleshooting.
  - **CLI & Automation Ready**: Supports `--status`, `--json`, and `--temp` flags for integration with macOS Shortcuts, terminal scripts, or Raycast/Alfred.
- **No Root / No `sudo` Needed**: Communicates directly with Apple's HID thermal services (`0xff00:0x5`) without running continuous background helper daemons.
- **Battery-Friendly (MacBook Air Optimized)**:
  - **< 0.1% CPU consumption** and **< 10 MB memory footprint**.
  - **Sleep Aware**: Listens to `NSWorkspaceScreensDidSleepNotification` and completely halts the timer when your display or MacBook lid is closed.
  - **Coalesced Wakeups**: Uses `NSTimer.tolerance` so the CPU does not wake unnecessarily.
- **Detailed Thermal Breakdown**:
  - Max and average CPU/SoC die temperatures.
  - Battery pack and storage (NAND flash) thermals.
  - Full per-sensor inspector submenu listing all active hardware channels (`PMU tdie*`, etc.).
- **Configurable Settings**:
  - Refresh rates: `1s` (Fast), `2s` (Default), or `5s` (Power Saver).
  - Units: Toggle between Celsius (`°C`) and Fahrenheit (`°F`).
  - Native Launch at Login integration via macOS `SMAppService`.
- **Pure Accessory Mode**: Configured with `LSUIElement = true`—runs silently in the status bar with zero clutter in your Dock or Cmd+Tab switcher.

---

## Technical Architecture

```mermaid
flowchart TD
    subgraph Hardware ["Apple Silicon Hardware"]
        SOC["SoC Die Sensors: PMU tdie1..14, PMU2 tdie1..10"]
        BAT["Battery Gas Gauge"]
        NAND["NAND Storage Temp"]
    end

    subgraph Driver ["IOKit / HID Subsystem"]
        IOHID["IOHIDEventSystemClient (Page: 0xff00, Usage: 0x5)"]
    end

    subgraph App ["cpu-temp.app (User Space)"]
        direction TB
        Bridge["ThermalMonitor (Dynamic Type-Safe Bridge)"]
        Engine["ThermalInsightEngine (Velocity, Headroom, Diagnosis)"]
        Intents["CPUTempIntents (Swift App Intents & Siri Shortcuts)"]
        Timer["Coalesced Dispatch Timer"]
        UI["AppDelegate / NSStatusItem"]
        Power["NSWorkspace Sleep & Wake Observers"]
    end

    subgraph SystemAI ["Apple Intelligence & Automation"]
        Siri["Siri Voice / Type to Siri"]
        Shortcuts["macOS Shortcuts & CLI"]
    end

    SOC & BAT & NAND --> IOHID
    IOHID --> Bridge
    Bridge --> Engine
    Timer -->|"Tick (1s / 2s / 5s)"| Bridge
    Power -->|"Pause / Resume"| Timer
    Engine --> UI
    Engine <--> Intents
    Intents <--> Siri & Shortcuts
```

---

## Installation & Usage

### 1. Install via Homebrew (Recommended)

You can install `cpu-temp` directly via Homebrew Cask:

```bash
brew install --cask jpferreria/tap/cpu-temp
```

*If macOS Gatekeeper shows an unverified developer warning:*
```bash
xattr -cr /Applications/cpu-temp.app
```

---

### 2. Download `.dmg` Installer

Download the pre-built macOS disk image directly from GitHub:

- **[Download cpu-temp-v1.1.0.dmg](https://github.com/jpferreria/mac-cpu-temp/raw/main/resources/cpu-temp-v1.1.0.dmg)** *(Apple Silicon `arm64`, 49 KB)*

**Installation steps:**
1. Download `cpu-temp-v1.1.0.dmg`.
2. Double-click the `.dmg` file and drag **`cpu-temp.app`** into the **`Applications`** folder.
3. Launch **`cpu-temp`** from Spotlight (`Cmd + Space`) or `/Applications`.

*If macOS Gatekeeper shows an unverified developer warning:*
```bash
xattr -cr /Applications/cpu-temp.app
```

**SHA-256 Checksum:**
```text
ce7f2c64195859e7b4d96431d3501165bed9662b37b02fe1d121410a8f0b5d67  cpu-temp-v1.1.0.dmg
```

---

### 3. Build & Install from Source

#### Prerequisites
- macOS 12.0 Monterey or newer (tested through macOS 15+ / macOS 26+).
- Apple Silicon Mac (`arm64`: M1, M2, M3, M4).
- Xcode Command Line Tools (`xcode-select --install`).

#### Build & Run
```bash
# Clone the repository
git clone https://github.com/jpferreria/mac-cpu-temp.git
cd mac-cpu-temp

# Build the app bundle
make build

# Package a .dmg installer
make dmg

# Run in background
make run

# Install to ~/Applications (searchable in Spotlight / Raycast)
make install
```

#### Run Automated Verification Tests
```bash
make test
```

---

### 4. CLI & Shortcuts Automation

Query thermal metrics directly from the command line, Shortcuts, or automation scripts without opening a window:

```bash
# Print natural language Apple Intelligence summary
/Applications/cpu-temp.app/Contents/MacOS/cpu-temp --status

# Print raw numeric temperature in Celsius
/Applications/cpu-temp.app/Contents/MacOS/cpu-temp --temp

# Output full JSON telemetry for AI models or scripts
/Applications/cpu-temp.app/Contents/MacOS/cpu-temp --json
```

**Example JSON Output:**
```json
{
  "state" : "Normal",
  "currentTempCelsius" : 36.8,
  "averageTempCelsius" : 35.8,
  "thermalHeadroomCelsius" : 63.2,
  "rateOfChangePerMinute" : 0.0,
  "trend" : "Stable",
  "summary" : "Your CPU is at 37°C (Normal) and temperature is stable. Thermal headroom is 63°C before throttling.",
  "recommendation" : "Safe thermal envelope for fanless operation.",
  "sensorCount" : 43
}
```

---

## Security & Reliability Hardening

The codebase was audited and compiled with strict security measures:
- **Hardened Runtime**: Signed with macOS `codesign --options runtime` to satisfy modern Gatekeeper integrity.
- **Type-Safe CF Bridging**: Safely inspects CoreFoundation type IDs (`CFGetTypeID(val) == CFStringGetTypeID()`) prior to bridging to prevent Objective-C selector crashes from driver anomalies.
- **Sanitized String & Buffer Handling**: Zeroed `sysctl` buffers with enforced null termination, and fallback protection against format string attacks.
- **Thread Synchronization**: Guarded with `@synchronized (self)` to prevent race conditions during rapid sleep/wake transitions.
- **Compiler Protections**: Built with `-Wall -Wextra -Wformat=2 -Wformat-security -fstack-protector-strong -D_FORTIFY_SOURCE=2`.

---

## Project Structure

```text
.
├── Makefile                   # Build, dmg, run, test, install, uninstall targets
├── build.sh                   # Hardened build script creating cpu-temp.app
├── create-dmg.sh              # Packages cpu-temp.app into a verified .dmg installer
├── Info.plist                 # Bundle metadata (LSUIElement = true)
├── README.md                  # Documentation and architecture guide
├── cpu-temp-plan.md           # Architectural roadmap and design decisions
├── resources/
│   └── cpu-temp-v1.1.0.dmg    # Pre-built macOS .dmg installer (arm64)
└── src/
    ├── main.m                 # App bootstrap, CLI flags, & accessory policy
    ├── AppDelegate.h/m        # Menu bar item, dynamic dropdown, & sleep observer
    ├── ThermalMonitor.h/m     # IOHID thermal sensor scanner & classifier
    ├── SensorInfo.h/m         # Sensor model and temperature unit formatting
    ├── ThermalInsightEngine.h/m # Smart thermal velocity, headroom, & AI summaries
    ├── CPUTempIntents.swift   # Apple Intelligence App Intents & Siri Shortcuts
    └── BridgingHeader.h       # ObjC-to-Swift bridging interface
```

---

## Troubleshooting & FAQ

- **Icon not visible in menu bar?**
  If your menu bar has many icons or a MacBook display camera notch, macOS may hide trailing status items. Hold `Cmd (⌘)` and drag `cpu-temp` to the right side of the menu bar.
- **How to quit?**
  Click the `cpu-temp` icon in the menu bar and select **Quit cpu-temp** or press `⌘Q`.
- **Does it require internet access?**
  No. `cpu-temp` makes zero network requests and does not link any network frameworks.
- **How to uninstall?**
  ```bash
  brew uninstall --cask cpu-temp
  # Or: make uninstall
  ```

---

## License

Released under the [MIT License](LICENSE).
