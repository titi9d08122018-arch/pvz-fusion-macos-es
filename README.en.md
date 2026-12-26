<p align="center">
  <img src="assets/icon.png" alt="PVZ Fusion 4.2 macOS" width="128" height="128" />
</p>

<h1 align="center">PVZ Fusion 4.2 (Spanish Edition) — macOS Apple Silicon</h1>

<p align="center">
  <strong>Alpha 0.2</strong> — Self-contained double-click macOS app to play <strong>Plants vs. Zombies Fusion 4.2 (Spanish Edition / Versión en Español + DailyMod)</strong> on <strong>Apple Silicon Macs (M1 / M2 / M3 / M4 / M5)</strong>, GPU-accelerated via <strong>DXVK + MoltenVK (Apple Metal)</strong>.
</p>

<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/Idioma-Espa%C3%B1ol-2ea44f?style=for-the-badge" alt="Español" /></a>
  <a href="README.en.md"><img src="https://img.shields.io/badge/Language-English-0969da?style=for-the-badge" alt="English" /></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-Alpha%200.2-f59e0b?style=flat-square" alt="Alpha 0.2" />
  <img src="https://img.shields.io/badge/Apple%20Silicon-M1%20%E2%80%93%20M5-000000?style=flat-square&logo=apple" alt="Apple Silicon" />
  <img src="https://img.shields.io/badge/macOS-13.0%2B-007aff?style=flat-square&logo=apple" alt="macOS 13+" />
  <img src="https://img.shields.io/badge/Graphics-DXVK%20%2B%20MoltenVK%20(Metal)-7c3aed?style=flat-square" alt="DXVK + MoltenVK" />
  <img src="https://img.shields.io/badge/Launcher-Swift%20arm64-f05138?style=flat-square&logo=swift" alt="Swift arm64" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="MIT License" />
</p>

---

> [!WARNING]
> **Alpha 0.2 Release:** Fixes a critical use-after-free crash in `version.dll` when returning to the main menu after gameplay, and maps the game directory to Wine drive `P:` so all 87 Spanish textures, `Spanish TMP_FontAsset`, and `Daily.png` load reliably regardless of macOS NFD Unicode characters (`ñ`/accents) in folder paths. Please report any issues in the **Issues** tab.

---

## Key Features

| Feature | Details |
|---|---|
| **Self-contained `.dmg` App** | No need to install CrossOver, Whisky, or Wine manually. Drag to `Applications` and play. |
| **Native Swift Launcher (`arm64`)** | Native Apple Silicon binary with a glassmorphic loading HUD, duplicate-instance guard, and Rosetta 2 / App Translocation checks. |
| **Apple Metal GPU Acceleration** | Translates **Direct3D 11 → Vulkan (DXVK Async) → MoltenVK → Apple Metal** for smooth, stutter-free rendering. |
| **Spanish Translation + DailyMod Ready** | Automatically configures `WINEDLLOVERRIDES` (`version=n,b`) so `version.dll` loads all 28,931 strings, 87 textures, Spanish TMP fonts, and 48 hooks. |
| **Persistent Save Files** | Stored safely outside the `.app` bundle in `~/Library/Application Support/PVZ Fusion 4.2/Partidas` (plus automatic daily-progress backup). |
| **Maintenance Menu (`⌥ Option`)** | Hold `⌥ Option` while launching to open Saves, toggle Retina Mode, clear DXVK shader cache, reset Wine prefix (preserving saves), or inspect logs. |

---

## Requirements

- **Apple Silicon Mac** (`M1`, `M2`, `M3`, `M4`, `M5`).
- **macOS 13.0 (Ventura)** or later.
- **Rosetta 2** installed (the launcher checks automatically):
  ```bash
  softwareupdate --install-rosetta --agree-to-license
  ```

---

## Quick Installation (`.dmg`)

1. Download **`PVZ-Fusion-4.2-Espanol-macOS-AppleSilicon-alpha-0.2.dmg`** from [**Releases**](https://github.com/titi9d08122018-arch/pvz-fusion-macos-es/releases).
2. Open the `.dmg` and **drag `PVZ Fusion 4.2 Español.app` into `Applications`**.
3. Because the app is ad-hoc signed (not Apple-notarized), clear macOS quarantine once in **Terminal**:
   ```bash
   xattr -cr "/Applications/PVZ Fusion 4.2 Español.app"
   ```
4. Launch **PVZ Fusion 4.2 Español** from Applications.
   - **First launch** takes **~20–30 seconds** to initialize the Wine + DXVK prefix.
   - Subsequent launches open in just a few seconds.

---

## Maintenance Menu (`⌥ Option`) & Save Files

Hold the **`⌥ Option`** key while opening `PVZ Fusion 4.2 Español.app` to open the built-in Tools menu:

- **Open Saves:** Opens `~/Library/Application Support/PVZ Fusion 4.2/Partidas`.
- **Toggle Retina Mode (`Y`/`N`):** Helpful for external non-Retina monitors or custom scaling preferences.
- **Clear DXVK Cache:** Rebuilds the shader cache if you experience visual glitches.
- **Reset Wine Prefix:** Recreates a clean Wine environment while **automatically preserving your save files**.
- **Open Logs:** Opens `launch.log` for quick troubleshooting.

### Importing Saves from Windows
Copy `playerData.json` from Windows (`%USERPROFILE%\AppData\LocalLow\LanPiaoPiao\PlantsVsZombiesRH\`) into:
```text
~/Library/Application Support/PVZ Fusion 4.2/Partidas/
```

---

## Technical Architecture

PVZ Fusion 4.2 is compiled with **Unity 2022.3 (IL2CPP x86_64)** paired with a native Windows proxy DLL (`version.dll`) hooking into `GameAssembly.dll` for localization and DailyMod features. This bundle packages the full compatibility stack cleanly:

```mermaid
flowchart LR
    A["PVZ Fusion 4.2 Español.app<br/>Swift Launcher (arm64)"] --> B["Wine 11.23 Staging<br/>(Rosetta 2, trimmed: no Gecko/Mono)"]
    B --> C["PlantsVsZombiesRH.exe<br/>Unity IL2CPP + GameAssembly.dll"]
    B --> D["version.dll (native,builtin)<br/>Spanish Patch + 48 Hooks + DailyMod"]
    C --> E["DXVK-macOS Async<br/>Direct3D 11 → Vulkan"]
    E --> F["MoltenVK 1.4<br/>Vulkan → Apple Metal"]
    F --> G["Apple Silicon GPU<br/>(M1 / M2 / M3 / M4 / M5)"]
```

---

## Build from Source

To build your own `.app` bundle or `.dmg` from a Windows `PC_PVZ-Fusion-4.2.zip` (or future updates):

```bash
git clone https://github.com/titi9d08122018-arch/pvz-fusion-macos-es.git
cd pvz-fusion-macos-es
chmod +x scripts/build-mac-app.sh
./scripts/build-mac-app.sh /path/to/PC_PVZ-Fusion-4.2.zip --dmg
```

The build script automatically fetches Wine 11.23 Staging (Gcenx) and DXVK-macOS Async, trims ~308 MB of unused Gecko/Mono files, compiles the native `arm64` Swift launcher, and packages `dist/PVZ Fusion 4.2 Español.app` and the `.dmg`.

---

## Troubleshooting (FAQ)

<details>
<summary><strong>macOS says "PVZ Fusion 4.2 is damaged and can't be opened"</strong></summary>

This is standard macOS Gatekeeper behavior for unsigned/ad-hoc signed open-source apps downloaded from the web. Make sure the app is in `/Applications`, then run once in Terminal:
```bash
xattr -cr "/Applications/PVZ Fusion 4.2 Español.app"
```
</details>

<details>
<summary><strong>The app asks to be moved to Applications (App Translocation)</strong></summary>

macOS mounts apps launched directly from a `.dmg` or `Downloads` as read-only. Drag `PVZ Fusion 4.2 Español.app` into `/Applications` and launch it from there so daily mission progress and logs work properly.
</details>

<details>
<summary><strong>How do I enable the built-in Windows translation auto-updater?</strong></summary>

By default `update.exe` is disabled (`PVZ_SKIP_UPDATE=1`) so it doesn't modify files inside the macOS bundle unexpectedly. To allow an update check manually:
```bash
PVZ_ALLOW_UPDATE=1 open "/Applications/PVZ Fusion 4.2 Español.app"
```
</details>

---

## Credits & Licenses

- **Lead Collaborator (macOS porting engineering, native Swift launcher, DXVK/MoltenVK packaging & optimization):** **Antigravity** (Google DeepMind)
- **PVZ Fusion (PlantsVsZombiesRH):** **LanPiaoPiao (蓝飘飘fly)**
- **Spanish Translation & DailyMod (`version.dll`):** PVZ Fusion Spanish Localization Community
- **Wine 11.23 macOS Builds:** [Gcenx/macOS_Wine_builds](https://github.com/Gcenx/macOS_Wine_builds) (LGPL-2.1+)
- **DXVK-macOS Async:** [Gcenx/DXVK-macOS](https://github.com/Gcenx/DXVK-macOS) & [doitsujin/dxvk](https://github.com/doitsujin/dxvk) (zlib)
- **MoltenVK:** [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) (Apache-2.0)

See [`LICENSE`](LICENSE) and [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) for full license texts and notices. *Plants vs. Zombies* is a trademark of EA / PopCap Games; this is an unofficial, non-commercial community compatibility wrapper.
