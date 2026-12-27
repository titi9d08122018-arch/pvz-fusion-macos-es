<p align="center">
  <img src="assets/icon.png" alt="PVZ Fusion 4.2 macOS" width="128" height="128" />
</p>

<h1 align="center">PVZ Fusion 4.2 (Español + English) — macOS Apple Silicon</h1>

<p align="center">
  <strong>Alpha 0.3</strong> — Self-contained bilingual double-click macOS app to play <strong>Plants vs. Zombies Fusion 4.2</strong> in <strong>Español (DailyMod)</strong> or <strong>English (Lite / Enhanced)</strong> on <strong>Apple Silicon Macs (M1 / M2 / M3 / M4 / M5)</strong>, GPU-accelerated via <strong>DXVK + MoltenVK (Apple Metal)</strong>.
</p>

<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/Idioma-Espa%C3%B1ol-2ea44f?style=for-the-badge" alt="Español" /></a>
  <a href="README.en.md"><img src="https://img.shields.io/badge/Language-English-0969da?style=for-the-badge" alt="English" /></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-Alpha%200.3-f59e0b?style=flat-square" alt="Alpha 0.3" />
  <img src="https://img.shields.io/badge/Languages-ES%20%2B%20EN%20(Lite%2FEnhanced)-10b981?style=flat-square" alt="ES + EN" />
  <img src="https://img.shields.io/badge/Apple%20Silicon-M1%20%E2%80%93%20M5-000000?style=flat-square&logo=apple" alt="Apple Silicon" />
  <img src="https://img.shields.io/badge/macOS-13.0%2B-007aff?style=flat-square&logo=apple" alt="macOS 13+" />
  <img src="https://img.shields.io/badge/Graphics-DXVK%20%2B%20MoltenVK%20(Metal)-7c3aed?style=flat-square" alt="DXVK + MoltenVK" />
  <img src="https://img.shields.io/badge/Launcher-Swift%20arm64-f05138?style=flat-square&logo=swift" alt="Swift arm64" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="MIT License" />
</p>

---

> [!NOTE]
> **New in Alpha 0.3 (Bilingual ES + EN):** Features a **native macOS language picker at launch** to switch seamlessly between **Español (DailyMod)** and **English** ([Tproplay/Pvz-Fusion-Translation-Lite](https://github.com/Tproplay/Pvz-Fusion-Translation-Lite)) while **sharing the exact same save files**. Available in two editions: **ES-EN Lite** and **ES-EN Enhanced**.

---

## Available Editions (`.dmg`)

| Edition | What's Included | Approx. Size |
|---|---|---|
| **`ES-EN Lite`** | Español (DailyMod) + **English Lite** (clean English localization with stock audio, faithful to the original release). | ~1.1 GB |
| **`ES-EN Enhanced`** | Español (DailyMod) + **English Enhanced** (English localization + 19 enhanced audio/music tracks). | ~1.2 GB |

Both editions deduplicate shared Unity files inside the `.app` bundle, share saves in `~/Library/Application Support/PVZ Fusion 4.2/Partidas`, and include the `version.dll` stability patch (fixing the use-after-free crash when returning to the main menu in Spanish).

---

## Key Features

| Feature | Details |
|---|---|
| **Native Language Selector** | Choose **Español (DailyMod)** or **English (Lite / Enhanced)** on launch, with an optional *"Remember my choice"* toggle (change anytime by holding **`⌥ Option`**). |
| **Self-contained `.dmg` App** | No need to install CrossOver, Whisky, or Wine manually. Drag to `Applications` and play. |
| **Native Swift Launcher (`arm64`)** | Native Apple Silicon binary with glassmorphic loading HUD, duplicate-instance guard, instant symlink overlay (`active_game/`), and Rosetta 2 / App Translocation checks. |
| **Apple Metal GPU Acceleration** | Translates **Direct3D 11 → Vulkan (DXVK Async) → MoltenVK → Apple Metal** for smooth, stutter-free rendering. |
| **Clean Isolation Between ES & EN** | Spanish enables patched `version=n,b` (28,931 strings, 87 textures, Spanish TMP fonts, 48 hooks over ASCII drive `P:`); English runs pure Wine builtin `version=b` with zero external hooks. |
| **Shared Persistent Save Files** | Stored safely outside the `.app` bundle in `~/Library/Application Support/PVZ Fusion 4.2/Partidas` (plus automatic Spanish daily-progress backup). |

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

1. Download your preferred installer from [**Releases**](https://github.com/titi9d08122018-arch/pvz-fusion-macos-es/releases):
   - **`PVZ-Fusion-4.2-ES-EN-Lite-macOS-AppleSilicon-alpha-0.3.dmg`** (Español + English Lite)
   - **`PVZ-Fusion-4.2-ES-EN-Enhanced-macOS-AppleSilicon-alpha-0.3.dmg`** (Español + English Enhanced)
2. Open the `.dmg` and **drag the `.app` bundle into `Applications`**.
3. Because the app is ad-hoc signed (not Apple-notarized), clear macOS quarantine once in **Terminal**:
   ```bash
   xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Lite).app"
   # or for Enhanced:
   xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Enhanced).app"
   ```
4. Launch the app from Applications and pick **Español (DailyMod)** or **English**.
   - **First launch** takes **~20–30 seconds** to initialize the Wine + DXVK prefix.
   - Subsequent launches open in just a few seconds.

---

## Maintenance Menu (`⌥ Option`) & Save Files

Hold the **`⌥ Option`** key while opening the app to access the built-in Tools menu:

- **Change Language:** Clears your saved language preference so the language selector appears again on launch.
- **Open Saves:** Opens `~/Library/Application Support/PVZ Fusion 4.2/Partidas`.
- **Toggle Retina Mode (`Y`/`N`):** Helpful for external non-Retina monitors or custom scaling preferences.
- **Clear DXVK Cache:** Rebuilds the shader cache if you experience visual glitches.
- **Reset Wine Prefix:** Recreates a clean Wine environment while **automatically preserving your save files**.
- **Open Logs:** Opens `launch.log` for quick troubleshooting.

> [!TIP]
> Power users can also override the language from Terminal using `PVZ_LANG=en` or `PVZ_LANG=es`.

### Importing Saves from Windows
Copy `playerData.json` from Windows (`%USERPROFILE%\AppData\LocalLow\LanPiaoPiao\PlantsVsZombiesRH\`) into:
```text
~/Library/Application Support/PVZ Fusion 4.2/Partidas/
```

---

## Technical Architecture

PVZ Fusion 4.2 is compiled with **Unity 2022.3 (IL2CPP x86_64)**. Inside the `.app` bundle, byte-identical binaries and assets live once under `Resources/game_shared/`, while language-specific overlays live in `Resources/langs/{es,en}/`. At launch, the Swift launcher assembles an instant `active_game/` view mapped to ASCII drive `P:`:

```mermaid
flowchart LR
    A["PVZ Fusion 4.2.app<br/>Swift Launcher (arm64)"] --> S["ES / EN Selector<br/>(active_game/ → P: drive)"]
    S --> B["Wine 11.23 Staging<br/>(Rosetta 2, trimmed: no Gecko/Mono)"]
    B --> C["PlantsVsZombiesRH.exe<br/>Unity IL2CPP + GameAssembly.dll"]
    B -. "Spanish only (version=n,b)" .-> D["Patched version.dll<br/>Spanish Patch + 48 Hooks + DailyMod"]
    C --> E["DXVK-macOS Async<br/>Direct3D 11 → Vulkan"]
    E --> F["MoltenVK 1.4<br/>Vulkan → Apple Metal"]
    F --> G["Apple Silicon GPU<br/>(M1 / M2 / M3 / M4 / M5)"]
```

---

## Build from Source

To build bilingual `.app` bundles and `.dmg` installers from Windows PC folders or `.zip` archives:

```bash
git clone https://github.com/titi9d08122018-arch/pvz-fusion-macos-es.git
cd pvz-fusion-macos-es
chmod +x scripts/build-mac-app.sh

# Bilingual Lite Edition (ES + EN Lite)
./scripts/build-mac-app.sh --es /path/to/PC_PVZ-Fusion-4.2 --en /path/to/PvZ-Fusion-4.2-English-PC.zip --edition lite --dmg

# Bilingual Enhanced Edition (ES + EN Enhanced)
./scripts/build-mac-app.sh --es /path/to/PC_PVZ-Fusion-4.2 --en /path/to/PvZ-Fusion-4.2-English-Enhanced-PC.zip --edition enhanced --dmg
```

The build script fetches Wine 11.23 Staging (Gcenx) and DXVK-macOS Async, deduplicates shared files across languages, patches `langs/es/version.dll`, compiles the native `arm64` Swift launcher, and creates the `.dmg` installers in `dist/`.

---

## Troubleshooting (FAQ)

<details>
<summary><strong>macOS says "PVZ Fusion 4.2 is damaged and can't be opened"</strong></summary>

This is standard macOS Gatekeeper behavior for unsigned/ad-hoc signed open-source apps downloaded from the web. Make sure the app is in `/Applications`, then run once in Terminal:
```bash
xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Lite).app"
# or:
xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Enhanced).app"
```
</details>

<details>
<summary><strong>The app asks to be moved to Applications (App Translocation)</strong></summary>

macOS mounts apps launched directly from a `.dmg` or `Downloads` as read-only. Drag the `.app` into `/Applications` and launch it from there.
</details>

<details>
<summary><strong>How do I switch languages if I checked "Remember my choice"?</strong></summary>

Hold **`⌥ Option`** while opening the app, click **`Cambiar idioma / Change Language`**, and then click **`Jugar ahora / Play`**.
</details>

---

## Credits & Licenses

- **Lead Collaborator (macOS porting engineering, bilingual Swift launcher, DXVK/MoltenVK packaging & optimization):** **Antigravity** (Google DeepMind)
- **PVZ Fusion (PlantsVsZombiesRH):** **LanPiaoPiao (蓝飘飘fly)**
- **Spanish Translation & DailyMod (`version.dll`):** PVZ Fusion Spanish Localization Community
- **English Translation (Lite & Enhanced):** [Tproplay/Pvz-Fusion-Translation-Lite](https://github.com/Tproplay/Pvz-Fusion-Translation-Lite)
- **Wine 11.23 macOS Builds:** [Gcenx/macOS_Wine_builds](https://github.com/Gcenx/macOS_Wine_builds) (LGPL-2.1+)
- **DXVK-macOS Async:** [Gcenx/DXVK-macOS](https://github.com/Gcenx/DXVK-macOS) & [doitsujin/dxvk](https://github.com/doitsujin/dxvk) (zlib)
- **MoltenVK:** [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) (Apache-2.0)

See [`LICENSE`](LICENSE) and [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) for full license texts and notices. *Plants vs. Zombies* is a trademark of EA / PopCap Games; this is an unofficial, non-commercial community compatibility wrapper.
