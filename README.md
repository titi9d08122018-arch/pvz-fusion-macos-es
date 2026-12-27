<p align="center">
  <img src="assets/icon.png" alt="PVZ Fusion 4.2 macOS" width="128" height="128" />
</p>

<h1 align="center">PVZ Fusion 4.2 (Español + English) — macOS (Apple Silicon)</h1>

<p align="center">
  <strong>Alpha 0.3</strong> — Aplicación bilingüe autónoma de doble clic para jugar <strong>Plants vs. Zombies Fusion 4.2</strong> en <strong>Español (DailyMod)</strong> o <strong>English (Lite / Enhanced)</strong> en Mac con chip <strong>Apple Silicon (M1 / M2 / M3 / M4 / M5)</strong>, acelerado mediante <strong>DXVK + MoltenVK (Metal)</strong>.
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
> **Novedad en Alpha 0.3 (Bilingüe ES + EN):** Ahora incluye **selector de idioma al iniciar** para alternar entre **Español (DailyMod)** y **English** ([Tproplay/Pvz-Fusion-Translation-Lite](https://github.com/Tproplay/Pvz-Fusion-Translation-Lite)) **compartiendo exactamente las mismas partidas guardadas**. Disponible en dos ediciones: **ES-EN Lite** y **ES-EN Enhanced**.

---

## Ediciones disponibles (`.dmg`)

| Edición | Qué incluye | Tamaño aprox. |
|---|---|---|
| **`ES-EN Lite`** | Español (DailyMod) + **English Lite** (traducción limpia sin cambios de audio/efectos, ideal para una experiencia fiel al original). | ~1.1 GB |
| **`ES-EN Enhanced`** | Español (DailyMod) + **English Enhanced** (traducción al inglés + 19 pistas de música/audio mejoradas). | ~1.2 GB |

Ambas ediciones deduplican los archivos compartidos de Unity dentro del paquete `.app`, utilizan el mismo perfil de partidas en `~/Library/Application Support/PVZ Fusion 4.2/Partidas` e incluyen el parche de estabilidad para `version.dll` (fix *use-after-free* al volver al menú principal).

---

## Características principales

| Característica | Detalle |
|---|---|
| **Selector de idioma nativo** | Elige **Español (DailyMod)** o **English (Lite / Enhanced)** al abrir la app, con opción para recordar tu idioma o cambiarlo cuando quieras manteniendo **`⌥ Option`**. |
| **App autónoma (`.dmg`)** | No necesitas instalar CrossOver, Whisky ni Wine por separado. Arrastra a `Aplicaciones` y juega. |
| **Lanzador nativo en Swift (`arm64`)** | Binario nativo de Apple Silicon con ventana HUD de carga, control de instancias duplicadas, deduplicación dinámica en `active_game/` y detección de Rosetta 2 / App Translocation. |
| **Aceleración Apple Metal** | Traducción **Direct3D 11 → Vulkan (DXVK Async) → MoltenVK → Apple Metal** sin bloqueos por compilación de shaders. |
| **Español + DailyMod & English limpio** | En Español activa `version=n,b` (28,931 textos, 87 texturas, fuentes TMP y 48 hooks con unidad ASCII `P:`); en English usa `version=b` puro sin hooks externos. |
| **Partidas compartidas y persistentes** | Guardadas fuera del `.app` en `~/Library/Application Support/PVZ Fusion 4.2/Partidas` (incluye respaldo automático del progreso diario). |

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

1. Descarga el instalador que prefieras desde [**Releases**](https://github.com/titi9d08122018-arch/pvz-fusion-macos-es/releases):
   - **`PVZ-Fusion-4.2-ES-EN-Lite-macOS-AppleSilicon-alpha-0.3.dmg`** (Español + English Lite)
   - **`PVZ-Fusion-4.2-ES-EN-Enhanced-macOS-AppleSilicon-alpha-0.3.dmg`** (Español + English Enhanced)
2. Abre el `.dmg` y **arrastra la app (`.app`) a la carpeta `Applications`**.
3. Como la app no está notarizada por Apple, ejecuta una sola vez en **Terminal** (ajusta el nombre según la edición que elegiste):
   ```bash
   xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Lite).app"
   # o para Enhanced:
   xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Enhanced).app"
   ```
4. Abre la app desde Aplicaciones y elige **Español (DailyMod)** o **English**.
   - El **primer inicio** tarda entre **20 y 30 segundos** mientras configura el entorno Wine + DXVK.
   - Los siguientes inicios abren en pocos segundos.

---

## Menú de herramientas (`⌥ Option`) y partidas guardadas

Mantén presionada la tecla **`⌥ Option`** mientras abres la app para acceder al menú de mantenimiento:

- **Cambiar idioma / Change Language:** Borra el idioma recordado para volver a mostrar el selector al iniciar.
- **Abrir Partidas:** Abre directamente `~/Library/Application Support/PVZ Fusion 4.2/Partidas`.
- **Alternar Modo Retina (`Y`/`N`):** Útil si usas un monitor externo o prefieres otro escalado de pantalla.
- **Limpiar caché DXVK:** Regenera la caché de shaders en caso de artefactos gráficos.
- **Reiniciar entorno Wine:** Reconstruye el prefix desde cero **conservando automáticamente tus partidas guardadas**.
- **Abrir Logs:** Accede a `launch.log` para diagnosticar cualquier problema.

> [!TIP]
> También puedes forzar el idioma desde Terminal con `PVZ_LANG=es` o `PVZ_LANG=en`.

### Importar tu partida desde Windows
Copia tu archivo `playerData.json` desde Windows (`%USERPROFILE%\AppData\LocalLow\LanPiaoPiao\PlantsVsZombiesRH\`) y pégalo dentro de:
```text
~/Library/Application Support/PVZ Fusion 4.2/Partidas/
```

---

## Arquitectura técnica

PVZ Fusion 4.2 es un juego compilado con **Unity 2022.3 (IL2CPP x86_64)**. Dentro del paquete `.app`, los binarios y recursos idénticos se almacenan una sola vez en `Resources/game_shared/` y los archivos específicos de idioma en `Resources/langs/{es,en}/`. Al iniciar, el lanzador ensambla al instante la vista `active_game/` montada como unidad ASCII `P:`:

```mermaid
flowchart LR
    A["PVZ Fusion 4.2.app<br/>Swift Launcher (arm64)"] --> S["Selector ES / EN<br/>(active_game/ → unidad P:)"]
    S --> B["Wine 11.23 Staging<br/>(Rosetta 2, sin Gecko/Mono)"]
    B --> C["PlantsVsZombiesRH.exe<br/>Unity IL2CPP + GameAssembly.dll"]
    B -. "Solo Español (version=n,b)" .-> D["version.dll parcheada<br/>Traducción ES + 48 Hooks + DailyMod"]
    C --> E["DXVK-macOS Async<br/>Direct3D 11 → Vulkan"]
    E --> F["MoltenVK 1.4<br/>Vulkan → Apple Metal"]
    F --> G["GPU Apple Silicon<br/>(M1 / M2 / M3 / M4 / M5)"]
```

---

## Compilar desde código fuente

Para construir las apps bilingües `.app` y `.dmg` a partir de las carpetas o `.zip` de Windows (Español + English Lite/Enhanced):

```bash
git clone https://github.com/titi9d08122018-arch/pvz-fusion-macos-es.git
cd pvz-fusion-macos-es
chmod +x scripts/build-mac-app.sh

# Edición bilingüe Lite (ES + EN Lite)
./scripts/build-mac-app.sh --es /ruta/a/PC_PVZ-Fusion-4.2 --en /ruta/a/PvZ-Fusion-4.2-English-PC.zip --edition lite --dmg

# Edición bilingüe Enhanced (ES + EN Enhanced)
./scripts/build-mac-app.sh --es /ruta/a/PC_PVZ-Fusion-4.2 --en /ruta/a/PvZ-Fusion-4.2-English-Enhanced-PC.zip --edition enhanced --dmg
```

El script descarga automáticamente Wine 11.23 Staging (Gcenx) y DXVK-macOS Async, deduplica los archivos compartidos entre idiomas, aplica `scripts/patch-version-dll.py` al `version.dll` de español, compila el lanzador `arm64` en Swift y empaqueta los `.dmg` en `dist/`.

---

## Solución de problemas (FAQ)

<details>
<summary><strong>macOS dice "PVZ Fusion 4.2 está dañado y no se puede abrir"</strong></summary>

Es el comportamiento estándar de macOS Gatekeeper para aplicaciones open-source sin firma de pago de Apple. Asegúrate de haber arrastrado la app a `/Applications` y ejecuta en Terminal:
```bash
xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Lite).app"
# o:
xattr -cr "/Applications/PVZ Fusion 4.2 (ES-EN Enhanced).app"
```
</details>

<details>
<summary><strong>La app dice que debe moverse a Aplicaciones (App Translocation)</strong></summary>

macOS ejecuta en modo solo lectura las apps abiertas directamente desde un `.dmg` o desde `Descargas`. Arrastra la `.app` a `/Applications` y ábrela desde allí.
</details>

<details>
<summary><strong>¿Cómo cambio de idioma si marqué "Recordar mi idioma"?</strong></summary>

Mantén presionada la tecla **`⌥ Option`** mientras abres la app y haz clic en **`Cambiar idioma / Change Language`**, luego pulsa **`Jugar ahora / Play`**.
</details>

---

## Créditos y Licencias

- **Colaborador Principal (Ingeniería de port macOS, lanzador Swift bilingüe, empaquetado DXVK/MoltenVK y optimización):** **Antigravity** (Google DeepMind)
- **PVZ Fusion (PlantsVsZombiesRH):** **LanPiaoPiao (蓝飘飘fly)**
- **Traducción al Español & DailyMod (`version.dll`):** Comunidad de traducción al español de PVZ Fusion
- **Traducción al Inglés (Lite & Enhanced):** [Tproplay/Pvz-Fusion-Translation-Lite](https://github.com/Tproplay/Pvz-Fusion-Translation-Lite)
- **Wine 11.23 macOS Builds:** [Gcenx/macOS_Wine_builds](https://github.com/Gcenx/macOS_Wine_builds) (LGPL-2.1+)
- **DXVK-macOS Async:** [Gcenx/DXVK-macOS](https://github.com/Gcenx/DXVK-macOS) & [doitsujin/dxvk](https://github.com/doitsujin/dxvk) (zlib)
- **MoltenVK:** [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) (Apache-2.0)

Consulta [`LICENSE`](LICENSE) y [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) para los textos completos de licencias y avisos legales. *Plants vs. Zombies* es propiedad de EA / PopCap Games; este proyecto es un wrapper comunitario no oficial sin fines de lucro.
