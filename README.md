<p align="center">
  <img src="assets/icon.png" alt="PVZ Fusion 4.2 macOS" width="128" height="128" />
</p>

<h1 align="center">PVZ Fusion 4.2 Español — macOS (Apple Silicon)</h1>

<p align="center">
  <strong>Alpha 0.2</strong> — Aplicación autónoma de doble clic para jugar <strong>Plants vs. Zombies Fusion 4.2 (Versión en Español + DailyMod)</strong> en Mac con chip <strong>Apple Silicon (M1 / M2 / M3 / M4 / M5)</strong> acelerado mediante <strong>DXVK + MoltenVK (Metal)</strong>.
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
> **Versión Alpha 0.2:** Incluye correcciones críticas de estabilidad al regresar al menú principal (parche *use-after-free* en `version.dll`) y montaje de unidad ASCII `P:` para cargar el 100% de las 87 texturas, fuentes en español y `Daily.png` sin conflictos con `ñ`/acentos en macOS. Si encuentras algún problema, repórtalo en **Issues**.

---

## Características principales

| Característica | Detalle |
|---|---|
| **App autónoma (`.dmg`)** | No necesitas instalar CrossOver, Whisky ni Wine por separado. Arrastra a `Aplicaciones` y juega. |
| **Lanzador nativo en Swift (`arm64`)** | Binario nativo de Apple Silicon con ventana HUD de carga, control de instancias duplicadas y detección de Rosetta 2 / App Translocation. |
| **Aceleración Apple Metal** | Traducción **Direct3D 11 → Vulkan (DXVK Async) → MoltenVK → Apple Metal** sin bloqueos por compilación de shaders. |
| **Traducción al español + DailyMod activos** | Configura automáticamente `WINEDLLOVERRIDES` (`version=n,b`) para cargar `version.dll` (28,931 textos, 87 texturas, fuentes TMP en español y 48 hooks). |
| **Partidas seguras y persistentes** | Guardadas fuera del `.app` en `~/Library/Application Support/PVZ Fusion 4.2/Partidas` (incluye respaldo automático del progreso diario). |
| **Menú de herramientas (`⌥ Option`)** | Mantén presionada la tecla `⌥ Option` al abrir la app para abrir Partidas, alternar Modo Retina, limpiar caché DXVK o reiniciar el entorno Wine. |

---

## Requisitos

- Mac con procesador **Apple Silicon** (`M1`, `M2`, `M3`, `M4`, `M5`).
- **macOS 13.0 (Ventura)** o superior.
- **Rosetta 2** instalado (el lanzador te avisa si falta):
  ```bash
  softwareupdate --install-rosetta --agree-to-license
  ```

---

## Instalación rápida (`.dmg`)

1. Descarga **`PVZ-Fusion-4.2-Espanol-macOS-AppleSilicon-alpha-0.2.dmg`** desde la sección [**Releases**](https://github.com/titi9d08122018-arch/pvz-fusion-macos-es/releases).
2. Abre el `.dmg` y **arrastra `PVZ Fusion 4.2 Español.app` a la carpeta `Applications`**.
3. Como la app no está notarizada por Apple, ejecuta este comando en **Terminal** una sola vez para quitar la cuarentena de macOS:
   ```bash
   xattr -cr "/Applications/PVZ Fusion 4.2 Español.app"
   ```
4. Abre **PVZ Fusion 4.2 Español** desde Aplicaciones.
   - El **primer inicio** tarda entre **20 y 30 segundos** mientras configura el entorno Wine + DXVK.
   - Los siguientes inicios abren en pocos segundos.

---

## Menú de herramientas (`⌥ Option`) y partidas guardadas

Mantén presionada la tecla **`⌥ Option`** mientras abres `PVZ Fusion 4.2 Español.app` para acceder al menú de mantenimiento:

- **Abrir Partidas:** Abre directamente `~/Library/Application Support/PVZ Fusion 4.2/Partidas`.
- **Alternar Modo Retina (`Y`/`N`):** Útil si usas un monitor externo o prefieres otro escalado de pantalla.
- **Limpiar caché DXVK:** Regenera la caché de shaders en caso de artefactos gráficos.
- **Reiniciar entorno Wine:** Reconstruye el prefix desde cero **conservando automáticamente tus partidas guardadas**.
- **Abrir Logs:** Accede a `launch.log` para diagnosticar cualquier problema.

### Importar tu partida desde Windows
Copia tu archivo `playerData.json` desde Windows (`%USERPROFILE%\AppData\LocalLow\LanPiaoPiao\PlantsVsZombiesRH\`) y pégalo dentro de:
```text
~/Library/Application Support/PVZ Fusion 4.2/Partidas/
```

---

## Arquitectura técnica

PVZ Fusion 4.2 es un juego compilado con **Unity 2022.3 (IL2CPP x86_64)** junto con un hook nativo de Windows (`version.dll`) que inyecta la traducción y el DailyMod en `GameAssembly.dll`. Esta app encapsula todo el stack de compatibilidad de forma aislada y optimizada:

```mermaid
flowchart LR
    A["PVZ Fusion 4.2 Español.app<br/>Swift Launcher (arm64)"] --> B["Wine 11.23 Staging<br/>(Rosetta 2, sin Gecko/Mono)"]
    B --> C["PlantsVsZombiesRH.exe<br/>Unity IL2CPP + GameAssembly.dll"]
    B --> D["version.dll (native,builtin)<br/>Traducción ES + 48 Hooks + DailyMod"]
    C --> E["DXVK-macOS Async<br/>Direct3D 11 → Vulkan"]
    E --> F["MoltenVK 1.4<br/>Vulkan → Apple Metal"]
    F --> G["GPU Apple Silicon<br/>(M1 / M2 / M3 / M4 / M5)"]
```

---

## Compilar desde código fuente

Si prefieres construir tu propia app `.app` o `.dmg` a partir de tu archivo de Windows `PC_PVZ-Fusion-4.2.zip` (o una futura versión):

```bash
git clone https://github.com/titi9d08122018-arch/pvz-fusion-macos-es.git
cd pvz-fusion-macos-es
chmod +x scripts/build-mac-app.sh
./scripts/build-mac-app.sh /ruta/a/PC_PVZ-Fusion-4.2.zip --dmg
```

El script descarga automáticamente Wine 11.23 Staging (Gcenx) y DXVK-macOS Async, recorta Gecko/Mono (~308 MB), compila el lanzador `arm64` en Swift y genera `dist/PVZ Fusion 4.2 Español.app` y el `.dmg`.

---

## Solución de problemas (FAQ)

<details>
<summary><strong>macOS dice "PVZ Fusion 4.2 está dañado y no se puede abrir"</strong></summary>

Es el comportamiento estándar de macOS Gatekeeper para aplicaciones open-source sin firma de pago de Apple. Asegúrate de haber arrastrado la app a `/Applications` y ejecuta en Terminal:
```bash
xattr -cr "/Applications/PVZ Fusion 4.2 Español.app"
```
</details>

<details>
<summary><strong>La app dice que debe moverse a Aplicaciones (App Translocation)</strong></summary>

macOS ejecuta en modo solo lectura las apps abiertas directamente desde un `.dmg` o desde `Descargas`. Arrastra `PVZ Fusion 4.2 Español.app` a `/Applications` y ábrela desde allí para que la traducción y el progreso diario puedan guardarse sin errores.
</details>

<details>
<summary><strong>¿Cómo permito el auto-actualizador de la traducción?</strong></summary>

Por defecto el actualizador de Windows (`update.exe`) está pausado (`PVZ_SKIP_UPDATE=1`) para no alterar archivos internos del paquete macOS. Si deseas habilitarlo manualmente una vez:
```bash
PVZ_ALLOW_UPDATE=1 open "/Applications/PVZ Fusion 4.2 Español.app"
```
</details>

---

## Créditos y Licencias

- **Colaborador Principal (Ingeniería de port macOS, lanzador Swift, empaquetado DXVK/MoltenVK y optimización):** **Antigravity** (Google DeepMind)
- **PVZ Fusion (PlantsVsZombiesRH):** **LanPiaoPiao (蓝飘飘fly)**
- **Traducción al Español & DailyMod (`version.dll`):** Comunidad de traducción de PVZ Fusion
- **Wine 11.23 macOS Builds:** [Gcenx/macOS_Wine_builds](https://github.com/Gcenx/macOS_Wine_builds) (LGPL-2.1+)
- **DXVK-macOS Async:** [Gcenx/DXVK-macOS](https://github.com/Gcenx/DXVK-macOS) & [doitsujin/dxvk](https://github.com/doitsujin/dxvk) (zlib)
- **MoltenVK:** [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) (Apache-2.0)

Consulta [`LICENSE`](LICENSE) y [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) para los textos completos de licencias y avisos legales. *Plants vs. Zombies* es propiedad de EA / PopCap Games; este proyecto es un wrapper comunitario no oficial sin fines de lucro.
