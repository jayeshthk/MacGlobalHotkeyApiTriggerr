//
//  ContentView.swift
//  GlobalHotkeyApiTrigger
//
//  Created by Jayesh Thakare on 25/12/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settingsService: SettingsService
    @EnvironmentObject var hotkeyService: HotkeyService
    @EnvironmentObject var apiService: APIService
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView()
            
            // Mode Cards Grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20)
                ], spacing: 20) {
                    ForEach(settingsService.settings.modes) { mode in
                        ModeCardView(mode: mode)
                    }
                }
                .padding(25)
            }
            
            // Log Area
            LogView()
            
            // Status Bar
            StatusBarView()
        }
        .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
    }
}

struct HeaderView: View {
    @State private var showingSettings = false
    
    var body: some View {
        HStack(spacing: 15) {
            Button(action: {
                HotkeyService.shared.registerAllHotkeys()
                SettingsService.shared.addLog("Refreshed mode list and hotkeys", type: .info)
            }) {
                Label("🔄 Refresh Modes", systemImage: "arrow.clockwise")
                    .font(.system(size: 10, weight: .bold))
            }
            .buttonStyle(HeaderButtonStyle(color: Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0))))
            
            Button(action: { showingSettings = true }) {
                Label("⚙ Settings", systemImage: "gear")
                    .font(.system(size: 10, weight: .bold))
            }
            .buttonStyle(HeaderButtonStyle(color: Color(NSColor(red: 1.0, green: 0.71, blue: 0.27, alpha: 1.0))))
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .frame(width: 650, height: 700)
            }
            
            Button(action: { showHelp() }) {
                Label("❓ Help", systemImage: "questionmark.circle")
                    .font(.system(size: 10, weight: .bold))
            }
            .buttonStyle(HeaderButtonStyle(color: Color(NSColor(red: 0.39, green: 0.78, blue: 0.59, alpha: 1.0))))
            
            Button(action: { showAbout() }) {
                Label("ℹ️ About", systemImage: "info.circle")
                    .font(.system(size: 10, weight: .bold))
            }
            .buttonStyle(HeaderButtonStyle(color: Color(NSColor(red: 0.71, green: 0.71, blue: 0.71, alpha: 1.0))))
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(NSColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1.0)))
    }
    
    func showHelp() {
        let alert = NSAlert()
        alert.messageText = "Mode Launcher Pro Help"
        alert.informativeText = """
        • Refresh Modes: Reload mode configurations and hotkeys
        • Settings: Configure API settings and global parameters
        • Test Mode: Manually trigger a mode for testing
        • Edit Hotkey: Change keyboard shortcuts for each mode
        
        All hotkeys work globally, even when minimized to tray.
        
        Note: This app requires Accessibility permissions to work.
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    func showAbout() {
        let alert = NSAlert()
        alert.messageText = "About Mode Launcher Pro"
        alert.informativeText = """
        Version: 1.0.0
        A professional hotkey management system for triggering API modes with global keyboard shortcuts.
        
        All hotkeys are registered globally and remain active even when the application is minimized to menu bar.
        
        macOS Port - 2025
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

struct HeaderButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(configuration.isPressed ? color.opacity(0.8) : Color(NSColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)))
            .foregroundColor(color)
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(NSColor(red: 0.31, green: 0.31, blue: 0.31, alpha: 1.0)), lineWidth: 1)
            )
    }
}

struct LogView: View {
    @EnvironmentObject var settingsService: SettingsService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Application Log")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 25)
                .padding(.top, 5)
            
            ScrollView {
                ScrollViewReader { proxy in
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(settingsService.logMessages) { log in
                            HStack(alignment: .top, spacing: 8) {
                                Text(log.timestamp, style: .time)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(.gray)
                                
                                Text(log.type.emoji)
                                    .font(.system(size: 9))
                                
                                Text(log.message)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(colorForLogType(log.type))
                                
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .id(log.id)
                        }
                    }
                    .onChange(of: settingsService.logMessages.count) { _ in
                        if let firstLog = settingsService.logMessages.first {
                            withAnimation {
                                proxy.scrollTo(firstLog.id, anchor: .top)
                            }
                        }
                    }
                }
            }
            .frame(height: 150)
            .background(Color(NSColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1.0)))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(NSColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1.0)), lineWidth: 1)
            )
            .padding(.horizontal, 25)
            .padding(.bottom, 10)
        }
        .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
    }
    
    func colorForLogType(_ type: LogType) -> Color {
        switch type {
        case .info: return Color(NSColor(red: 0.71, green: 0.71, blue: 0.71, alpha: 1.0))
        case .success: return Color(NSColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0))
        case .warning: return Color(NSColor(red: 1.0, green: 0.60, blue: 0.0, alpha: 1.0))
        case .error: return Color(NSColor(red: 0.96, green: 0.26, blue: 0.21, alpha: 1.0))
        }
    }
}

struct StatusBarView: View {
    @EnvironmentObject var settingsService: SettingsService
    
    var body: some View {
        HStack {
            let enabledCount = settingsService.settings.modes.filter { $0.isEnabled }.count
            Text("✅ \(enabledCount)/6 modes active | 🌐 \(settingsService.settings.apiBaseUrl)")
                .font(.system(size: 10))
                .foregroundColor(enabledCount > 0 ? Color(NSColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1.0)) : Color(NSColor(red: 1.0, green: 0.60, blue: 0.0, alpha: 1.0)))
            
            Spacer()
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 8)
        .background(Color(NSColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1.0)))
    }
}
