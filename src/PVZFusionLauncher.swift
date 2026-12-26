import Cocoa
import Foundation

final class SplashWindowController: NSWindowController {
    private let statusLabel = NSTextField(labelWithString: "Iniciando PVZ Fusion 4.2 Español...")
    private let subLabel = NSTextField(labelWithString: "Apple Silicon • Alpha 0.2 • Mantén ⌥ al abrir para opciones")
    private let progress = NSProgressIndicator()

    init(icon: NSImage?) {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 410, height: 152),
            styleMask: [.titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.center()

        let visualEffect = NSVisualEffectView(frame: panel.contentView!.bounds)
        visualEffect.autoresizingMask = [.width, .height]
        visualEffect.material = .hudWindow
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        visualEffect.wantsLayer = true
        visualEffect.layer?.cornerRadius = 16
        visualEffect.layer?.masksToBounds = true
        panel.contentView = visualEffect

        let iconView = NSImageView(frame: NSRect(x: 24, y: 42, width: 68, height: 68))
        iconView.image = icon
        iconView.imageScaling = .scaleProportionallyUpOrDown
        visualEffect.addSubview(iconView)

        let titleLabel = NSTextField(labelWithString: "PVZ Fusion 4.2 Español")
        titleLabel.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .labelColor
        titleLabel.frame = NSRect(x: 108, y: 94, width: 282, height: 24)
        visualEffect.addSubview(titleLabel)

        statusLabel.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.lineBreakMode = .byTruncatingTail
        statusLabel.frame = NSRect(x: 108, y: 70, width: 282, height: 18)
        visualEffect.addSubview(statusLabel)

        progress.style = .bar
        progress.isIndeterminate = true
        progress.frame = NSRect(x: 108, y: 46, width: 274, height: 12)
        progress.startAnimation(nil)
        visualEffect.addSubview(progress)

        subLabel.font = NSFont.systemFont(ofSize: 10, weight: .regular)
        subLabel.textColor = .tertiaryLabelColor
        subLabel.frame = NSRect(x: 108, y: 20, width: 282, height: 14)
        visualEffect.addSubview(subLabel)

        super.init(window: panel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateStatus(_ text: String) {
        DispatchQueue.main.async {
            self.statusLabel.stringValue = text
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var splash: SplashWindowController?
    private var gameProcess: Process?
    private let fm = FileManager.default

    private var appSupportURL: URL {
        fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("PVZ Fusion 4.2")
    }

    private var prefixURL: URL { appSupportURL.appendingPathComponent("prefix") }
    private var cacheURL: URL { appSupportURL.appendingPathComponent("cache") }
    private var logsURL: URL { appSupportURL.appendingPathComponent("logs") }
    private var dailyBackupURL: URL { appSupportURL.appendingPathComponent("daily_progress") }
    private var retinaPrefURL: URL { appSupportURL.appendingPathComponent(".retina_mode") }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Prevent duplicate simultaneous instances
        let running = NSWorkspace.shared.runningApplications.filter {
            $0.bundleIdentifier == Bundle.main.bundleIdentifier &&
            $0.processIdentifier != ProcessInfo.processInfo.processIdentifier
        }
        if !running.isEmpty {
            for app in NSWorkspace.shared.runningApplications {
                if app.localizedName?.lowercased().contains("plantsvszombies") == true ||
                   app.executableURL?.lastPathComponent.lowercased().contains("wine") == true {
                    app.activate(options: [.activateIgnoringOtherApps])
                }
            }
            NSApp.terminate(nil)
            return
        }

        // Detect read-only DMG or macOS App Translocation
        let bundlePath = Bundle.main.bundlePath
        if bundlePath.contains("/AppTranslocation/") || bundlePath.hasPrefix("/Volumes/") {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = "Mueve la app a Aplicaciones / Move app to Applications"
            alert.informativeText = """
            PVZ Fusion 4.2 se abrió desde una imagen .dmg o una carpeta restringida por macOS (App Translocation).

            1. Arrastra «PVZ Fusion 4.2 Español.app» a tu carpeta Aplicaciones (/Applications).
            2. Ábrela desde Aplicaciones para que el progreso diario y la traducción funcionen correctamente.

            —
            Please drag "PVZ Fusion 4.2 Español.app" into /Applications and launch it from there.
            """
            alert.addButton(withTitle: "Abrir Aplicaciones")
            alert.addButton(withTitle: "Continuar de todas formas")
            alert.addButton(withTitle: "Cerrar")
            let resp = alert.runModal()
            if resp == .alertFirstButtonReturn {
                NSWorkspace.shared.open(URL(fileURLWithPath: "/Applications"))
                NSApp.terminate(nil)
                return
            } else if resp == .alertThirdButtonReturn {
                NSApp.terminate(nil)
                return
            }
        }

        // Hold Option (⌥) during launch to open Maintenance / Tools menu
        if NSEvent.modifierFlags.contains(.option) {
            if !showMaintenanceMenu() {
                NSApp.terminate(nil)
                return
            }
        }

        let splashController = SplashWindowController(icon: NSApp.applicationIconImage)
        self.splash = splashController
        splashController.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)

        DispatchQueue.global(qos: .userInitiated).async {
            self.bootAndRun()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let proc = gameProcess, proc.isRunning {
            proc.terminate()
        }
    }

    private func isRetinaEnabled() -> Bool {
        guard let raw = try? String(contentsOf: retinaPrefURL, encoding: .utf8) else {
            return true
        }
        return raw.trimmingCharacters(in: .whitespacesAndNewlines) != "N"
    }

    private func showMaintenanceMenu() -> Bool {
        while true {
            let retinaState = isRetinaEnabled() ? "Activado (Y)" : "Desactivado (N)"
            let alert = NSAlert()
            alert.alertStyle = .informational
            alert.messageText = "PVZ Fusion 4.2 Español — Herramientas / Tools"
            alert.informativeText = """
            Mantuviste presionada la tecla ⌥ Option al abrir.
            Modo Retina actual: \(retinaState)
            Partidas: ~/Library/Application Support/PVZ Fusion 4.2/Partidas
            """
            alert.addButton(withTitle: "Jugar ahora / Play")
            alert.addButton(withTitle: "Abrir Partidas / Open Saves")
            alert.addButton(withTitle: "Alternar Retina (\(isRetinaEnabled() ? "Desactivar" : "Activar"))")
            alert.addButton(withTitle: "Limpiar caché DXVK / Clear Cache")
            alert.addButton(withTitle: "Reiniciar entorno Wine (conserva partidas)")
            alert.addButton(withTitle: "Abrir Logs")

            let response = alert.runModal()
            switch response {
            case .alertFirstButtonReturn:
                return true
            case .alertSecondButtonReturn:
                let savesLink = appSupportURL.appendingPathComponent("Partidas")
                let target = fm.fileExists(atPath: savesLink.path) ? savesLink : appSupportURL
                NSWorkspace.shared.open(target)
                return false
            case .alertThirdButtonReturn:
                let nextVal = isRetinaEnabled() ? "N" : "Y"
                try? fm.createDirectory(at: appSupportURL, withIntermediateDirectories: true)
                try? nextVal.write(to: retinaPrefURL, atomically: true, encoding: .utf8)
                applyRetinaSettingToExistingPrefix(nextVal)
            default:
                let idx = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
                if idx == 3 {
                    try? fm.removeItem(at: cacheURL)
                    try? fm.createDirectory(at: cacheURL, withIntermediateDirectories: true)
                } else if idx == 4 {
                    try? fm.removeItem(at: prefixURL.appendingPathComponent(".pvz_prefix_v3"))
                    try? fm.removeItem(at: prefixURL.appendingPathComponent(".pvz_prefix_v2"))
                } else if idx == 5 {
                    NSWorkspace.shared.open(logsURL)
                    return false
                } else {
                    return false
                }
            }
        }
    }

    private func applyRetinaSettingToExistingPrefix(_ value: String) {
        guard let resourcesURL = Bundle.main.resourceURL else { return }
        let wineBin = resourcesURL.appendingPathComponent("wine/bin/wine").path
        let wineserverBin = resourcesURL.appendingPathComponent("wine/bin/wineserver").path
        guard fm.fileExists(atPath: wineBin), fm.fileExists(atPath: prefixURL.appendingPathComponent("user.reg").path) else { return }

        var env = ProcessInfo.processInfo.environment
        env["WINEPREFIX"] = prefixURL.path
        env["WINEARCH"] = "win64"
        env["WINEDLLOVERRIDES"] = "mscoree=d;mshtml=d;winemenubuilder.exe=d"
        env["WINEDEBUG"] = "-all"
        _ = runSync(executable: wineBin, arguments: ["reg", "add", "HKCU\\Software\\Wine\\Mac Driver", "/v", "RetinaMode", "/t", "REG_SZ", "/d", value, "/f"], env: env, logHandle: nil)
        _ = runSync(executable: wineserverBin, arguments: ["-w"], env: env, logHandle: nil)
    }

    private func showFatalError(title: String, message: String) {
        DispatchQueue.main.async {
            self.splash?.close()
            let alert = NSAlert()
            alert.alertStyle = .critical
            alert.messageText = title
            alert.informativeText = message
            alert.addButton(withTitle: "Cerrar")
            alert.runModal()
            NSApp.terminate(nil)
        }
    }

    private func checkRosetta() -> Bool {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/arch")
        proc.arguments = ["-x86_64", "/usr/bin/true"]
        proc.standardOutput = Pipe()
        proc.standardError = Pipe()
        do {
            try proc.run()
            proc.waitUntilExit()
            return proc.terminationStatus == 0
        } catch {
            return false
        }
    }

    private func runSync(executable: String, arguments: [String], env: [String: String], cwd: String? = nil, logHandle: FileHandle?) -> Int32 {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: executable)
        proc.arguments = arguments
        proc.environment = env
        if let cwd = cwd {
            proc.currentDirectoryURL = URL(fileURLWithPath: cwd)
        }
        if let logHandle = logHandle {
            proc.standardOutput = logHandle
            proc.standardError = logHandle
        }
        do {
            try proc.run()
            proc.waitUntilExit()
            return proc.terminationStatus
        } catch {
            if let data = "Error launching \(executable): \(error)\n".data(using: .utf8) {
                logHandle?.write(data)
            }
            return -1
        }
    }

    private func syncDailyProgress(gameDir: URL, restore: Bool) {
        let dailyDir = gameDir.appendingPathComponent("Translated/Dumps/Default Textures [Do Not Remove]")
        try? fm.createDirectory(at: dailyBackupURL, withIntermediateDirectories: true)
        guard fm.fileExists(atPath: dailyDir.path) else { return }

        if restore {
            if let files = try? fm.contentsOfDirectory(atPath: dailyBackupURL.path) {
                for name in files where name.hasPrefix("daily_progress") {
                    let src = dailyBackupURL.appendingPathComponent(name)
                    let dst = dailyDir.appendingPathComponent(name)
                    if !fm.fileExists(atPath: dst.path) {
                        try? fm.copyItem(at: src, to: dst)
                    }
                }
            }
        } else {
            if let files = try? fm.contentsOfDirectory(atPath: dailyDir.path) {
                for name in files where name.hasPrefix("daily_progress") {
                    let src = dailyDir.appendingPathComponent(name)
                    let dst = dailyBackupURL.appendingPathComponent(name)
                    try? fm.removeItem(at: dst)
                    try? fm.copyItem(at: src, to: dst)
                }
            }
        }
    }

    private func bootAndRun() {
        guard let resourcesURL = Bundle.main.resourceURL else {
            showFatalError(title: "Error de paquete", message: "No se encontró el directorio Resources dentro de la aplicación.")
            return
        }

        if !checkRosetta() {
            showFatalError(
                title: "Se requiere Rosetta 2 / Rosetta 2 Required",
                message: "PVZ Fusion 4.2 necesita Rosetta 2 para ejecutarse en Mac Apple Silicon.\n\nAbre Terminal y ejecuta:\nsoftwareupdate --install-rosetta --agree-to-license\n\nLuego vuelve a abrir PVZ Fusion 4.2."
            )
            return
        }

        let wineRoot = resourcesURL.appendingPathComponent("wine")
        let wineBin = wineRoot.appendingPathComponent("bin/wine").path
        let wineserverBin = wineRoot.appendingPathComponent("bin/wineserver").path
        let dxvkDir = resourcesURL.appendingPathComponent("dxvk")
        let gameDir = resourcesURL.appendingPathComponent("game")
        let gameExe = gameDir.appendingPathComponent("PlantsVsZombiesRH.exe").path

        guard fm.fileExists(atPath: wineBin), fm.fileExists(atPath: gameExe) else {
            showFatalError(
                title: "Archivos incompletos",
                message: "Faltan componentes internos de Wine o PlantsVsZombiesRH.exe dentro del paquete de la aplicación."
            )
            return
        }

        try? fm.createDirectory(at: prefixURL, withIntermediateDirectories: true)
        try? fm.createDirectory(at: cacheURL, withIntermediateDirectories: true)
        try? fm.createDirectory(at: logsURL, withIntermediateDirectories: true)

        let logPath = logsURL.appendingPathComponent("launch.log")
        fm.createFile(atPath: logPath.path, contents: nil)
        let logHandle = try? FileHandle(forWritingTo: logPath)
        let logMsg: (String) -> Void = { msg in
            let line = "[\(ISO8601DateFormatter().string(from: Date()))] \(msg)\n"
            if let data = line.data(using: .utf8) {
                logHandle?.write(data)
            }
        }

        logMsg("Starting PVZ Fusion 4.2 macOS Launcher (Alpha 0.2)")
        logMsg("Wine: \(wineBin)")
        logMsg("Prefix: \(prefixURL.path)")
        logMsg("Game: \(gameExe)")

        var env = ProcessInfo.processInfo.environment
        env["WINEPREFIX"] = prefixURL.path
        env["WINEARCH"] = "win64"
        env["WINEDLLOVERRIDES"] = "version=n,b;d3d11=n;d3d10core=n;mscoree=d;mshtml=d;winemenubuilder.exe=d"
        env["WINEDEBUG"] = env["PVZ_WINEDEBUG"] ?? "-all,err+module,err+seh"
        env["DXVK_ASYNC"] = "1"
        env["DXVK_LOG_LEVEL"] = env["DXVK_LOG_LEVEL"] ?? "warn"
        env["DXVK_LOG_PATH"] = "none"
        env["DXVK_STATE_CACHE_PATH"] = "Z:\(cacheURL.path)"
        env["MVK_CONFIG_LOG_LEVEL"] = "0"
        env["PATH"] = "\(wineRoot.appendingPathComponent("bin").path):/usr/bin:/bin:/usr/sbin:/sbin"
        if env["PVZ_ALLOW_UPDATE"] != "1" {
            env["PVZ_SKIP_UPDATE"] = "1"
        }

        let stampFile = prefixURL.appendingPathComponent(".pvz_prefix_v3")
        if !fm.fileExists(atPath: stampFile.path) {
            splash?.updateStatus("Preparando entorno macOS (solo la primera vez)...")
            logMsg("Initializing Wine 11.23 64-bit prefix (trimmed, no Gecko/Mono)...")

            let userName = NSUserName()
            let saveRel = "drive_c/users/\(userName)/AppData/LocalLow/LanPiaoPiao/PlantsVsZombiesRH"
            let existingSave = prefixURL.appendingPathComponent(saveRel)
            let tempBackup = appSupportURL.appendingPathComponent(".saves_backup_tmp")
            if fm.fileExists(atPath: existingSave.path) {
                try? fm.removeItem(at: tempBackup)
                try? fm.copyItem(at: existingSave, to: tempBackup)
            }

            if let items = try? fm.contentsOfDirectory(atPath: prefixURL.path), !items.isEmpty {
                for item in items {
                    try? fm.removeItem(at: prefixURL.appendingPathComponent(item))
                }
            }

            var initEnv = env
            initEnv["WINEDLLOVERRIDES"] = "mscoree=d;mshtml=d;winemenubuilder.exe=d"
            _ = runSync(executable: wineBin, arguments: ["wineboot", "--init"], env: initEnv, logHandle: logHandle)
            _ = runSync(executable: wineserverBin, arguments: ["-w"], env: initEnv, logHandle: logHandle)

            splash?.updateStatus("Instalando aceleración gráfica Metal (DXVK)...")
            logMsg("Installing DXVK-macOS DLLs into prefix...")

            let dxvk64 = dxvkDir.appendingPathComponent("x64")
            let sys32Dst = prefixURL.appendingPathComponent("drive_c/windows/system32")
            for dll in ["d3d11.dll", "d3d10core.dll"] {
                let src = dxvk64.appendingPathComponent(dll)
                let dst = sys32Dst.appendingPathComponent(dll)
                if fm.fileExists(atPath: src.path) {
                    try? fm.removeItem(at: dst)
                    try? fm.copyItem(at: src, to: dst)
                }
            }

            let dxvk32 = dxvkDir.appendingPathComponent("x32")
            let syswowDst = prefixURL.appendingPathComponent("drive_c/windows/syswow64")
            if fm.fileExists(atPath: syswowDst.path) {
                for dll in ["d3d11.dll", "d3d10core.dll"] {
                    let src = dxvk32.appendingPathComponent(dll)
                    let dst = syswowDst.appendingPathComponent(dll)
                    if fm.fileExists(atPath: src.path) {
                        try? fm.removeItem(at: dst)
                        try? fm.copyItem(at: src, to: dst)
                    }
                }
            }

            splash?.updateStatus("Configurando traducción y pantalla Retina...")
            logMsg("Applying Wine macOS registry optimizations in one pass...")
            let retinaValue = isRetinaEnabled() ? "Y" : "N"
            let regContent = """
            Windows Registry Editor Version 5.00

            [HKEY_CURRENT_USER\\Software\\Wine]
            "Version"="win10"

            [HKEY_CURRENT_USER\\Software\\Wine\\Direct3D]
            "renderer"="vulkan"

            [HKEY_CURRENT_USER\\Software\\Wine\\DllOverrides]
            "version"="native,builtin"
            "d3d11"="native"
            "d3d10core"="native"
            "mscoree"=""
            "mshtml"=""
            "winemenubuilder.exe"=""

            [HKEY_CURRENT_USER\\Software\\Wine\\Mac Driver]
            "RetinaMode"="\(retinaValue)"
            "UsePreciseScrolling"="Y"

            """
            let tmpReg = prefixURL.appendingPathComponent("pvz_init.reg")
            try? regContent.write(to: tmpReg, atomically: true, encoding: .utf8)
            _ = runSync(executable: wineBin, arguments: ["regedit", tmpReg.path], env: initEnv, logHandle: logHandle)
            try? fm.removeItem(at: tmpReg)
            _ = runSync(executable: wineserverBin, arguments: ["-w"], env: initEnv, logHandle: logHandle)

            let saveDir = prefixURL.appendingPathComponent(saveRel)
            try? fm.createDirectory(at: saveDir, withIntermediateDirectories: true)
            if fm.fileExists(atPath: tempBackup.path) {
                if let backupItems = try? fm.contentsOfDirectory(atPath: tempBackup.path) {
                    for item in backupItems {
                        let s = tempBackup.appendingPathComponent(item)
                        let d = saveDir.appendingPathComponent(item)
                        try? fm.removeItem(at: d)
                        try? fm.copyItem(at: s, to: d)
                    }
                }
                try? fm.removeItem(at: tempBackup)
            }

            let saveLink = appSupportURL.appendingPathComponent("Partidas")
            try? fm.removeItem(at: saveLink)
            try? fm.createSymbolicLink(at: saveLink, withDestinationURL: saveDir)

            try? "pvz_fusion_4.2_alpha_0.1_wine1123_dxvk\n".write(to: stampFile, atomically: true, encoding: .utf8)
            logMsg("Prefix setup complete.")
        }

        // Restore persisted daily mission progress if bundle was replaced/updated
        syncDailyProgress(gameDir: gameDir, restore: true)

        // Map game directory as Wine DOS drive P: so Windows ANSI APIs (GetModuleFileNameA inside
        // version.dll) always see pure-ASCII "P:\..." even when the .app or parent folder contains
        // macOS NFD Unicode characters like "ñ" or accents (e.g. "PVZ Fusion 4.2 Español.app").
        let dosDevicesDir = prefixURL.appendingPathComponent("dosdevices")
        try? fm.createDirectory(at: dosDevicesDir, withIntermediateDirectories: true)
        let pDriveLink = dosDevicesDir.appendingPathComponent("p:")
        try? fm.removeItem(at: pDriveLink)
        try? fm.removeItem(at: prefixURL.appendingPathComponent("drive_c/PVZ_Fusion_ES"))
        let mappedPDrive = (try? fm.createSymbolicLink(at: pDriveLink, withDestinationURL: gameDir)) != nil

        splash?.updateStatus("Abriendo PVZ Fusion 4.2 Español...")
        logMsg("Launching PlantsVsZombiesRH.exe (P: drive mapped=\(mappedPDrive))...")

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: wineBin)
        proc.arguments = [mappedPDrive ? "P:\\PlantsVsZombiesRH.exe" : gameExe]
        proc.currentDirectoryURL = gameDir
        proc.environment = env
        if let logHandle = logHandle {
            proc.standardOutput = logHandle
            proc.standardError = logHandle
        }

        let startTime = Date()
        do {
            try proc.run()
            self.gameProcess = proc
        } catch {
            logMsg("Failed to start game: \(error)")
            showFatalError(title: "Error al iniciar", message: "No se pudo ejecutar el juego:\n\(error.localizedDescription)")
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
            if proc.isRunning {
                self.splash?.close()
                NSApp.setActivationPolicy(.accessory)
            }
        }

        proc.waitUntilExit()
        let exitCode = proc.terminationStatus
        let elapsed = Date().timeIntervalSince(startTime)
        logMsg("Game exited with status \(exitCode) after \(String(format: "%.1f", elapsed))s")

        // Back up daily progress into Application Support
        syncDailyProgress(gameDir: gameDir, restore: false)

        _ = runSync(executable: wineserverBin, arguments: ["-w"], env: env, logHandle: logHandle)
        try? logHandle?.close()

        if exitCode != 0 && elapsed < 5.0 {
            showFatalError(
                title: "PVZ Fusion se cerró inesperadamente",
                message: "Código de salida: \(exitCode)\n\nPuedes revisar el registro en:\n\(logPath.path)"
            )
            return
        }

        DispatchQueue.main.async {
            NSApp.terminate(nil)
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
