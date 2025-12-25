//
//  SettingsService.swift
//  GlobalHotkeyApiTrigger
//
//  Created by Jayesh Thakare on 25/12/25.
//

import Foundation
import Combine

class SettingsService: ObservableObject {
    static let shared = SettingsService()
    
    @Published var settings: AppSettings = .default
    @Published var logMessages: [LogMessage] = []
    
    private let settingsFileName = "appsettings.json"
    private var settingsURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("GlobalHotkeyApiTrigger", isDirectory: true)
        
        // Create directory if it doesn't exist
        if !FileManager.default.fileExists(atPath: appFolder.path) {
            try? FileManager.default.createDirectory(at: appFolder, withIntermediateDirectories: true)
        }
        
        return appFolder.appendingPathComponent(settingsFileName)
    }
    
    private init() {
        loadSettings()
    }
    
    func loadSettings() {
        do {
            if FileManager.default.fileExists(atPath: settingsURL.path) {
                let data = try Data(contentsOf: settingsURL)
                let decoder = JSONDecoder()
                settings = try decoder.decode(AppSettings.self, from: data)
                addLog("Settings loaded successfully!", type: .success)
            } else {
                settings = .default
                saveSettings()
                addLog("Created default settings file", type: .info)
            }
        } catch {
            settings = .default
            addLog("Error loading settings: \(error.localizedDescription)", type: .error)
            saveSettings()
        }
    }
    
    func saveSettings() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(settings)
            try data.write(to: settingsURL)
            addLog("Settings saved successfully!", type: .success)
        } catch {
            addLog("Error saving settings: \(error.localizedDescription)", type: .error)
        }
    }
    
    func updateMode(_ mode: ModeConfig) {
        if let index = settings.modes.firstIndex(where: { $0.modeNumber == mode.modeNumber }) {
            settings.modes[index] = mode
            saveSettings()
            
            // Re-register hotkeys
            HotkeyService.shared.registerAllHotkeys()
        }
    }
    
    func addLog(_ message: String, type: LogType = .info) {
        let logMessage = LogMessage(message: message, type: type)
        DispatchQueue.main.async {
            self.logMessages.insert(logMessage, at: 0)
            
            // Keep only last 500 messages
            if self.logMessages.count > 500 {
                self.logMessages.removeLast(self.logMessages.count - 500)
            }
        }
        
        // Print to console as well
        let prefix = type.emoji
        print("[\(Date().formatted(date: .omitted, time: .standard))] \(prefix) \(message)")
    }
}

// MARK: - Log Message
struct LogMessage: Identifiable {
    let id = UUID()
    let timestamp = Date()
    let message: String
    let type: LogType
}

enum LogType {
    case info
    case success
    case warning
    case error
    
    var color: String {
        switch self {
        case .info: return "primary"
        case .success: return "green"
        case .warning: return "orange"
        case .error: return "red"
        }
    }
    
    var emoji: String {
        switch self {
        case .info: return "ℹ️"
        case .success: return "✅"
        case .warning: return "⚠️"
        case .error: return "❌"
        }
    }
}
