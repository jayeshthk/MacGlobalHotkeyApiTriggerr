//
//  HotkeyConfigView.swift
//  GlobalHotkeyApiTrigger
//
//  Created by Jayesh Thakare on 25/12/25.
//

import SwiftUI

struct HotkeyConfigView: View {
    let mode: ModeConfig
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settingsService: SettingsService
    
    @State private var selectedKey: String = "F1"
    @State private var useCtrl: Bool = false
    @State private var useAlt: Bool = false
    @State private var useShift: Bool = false
    @State private var isEnabled: Bool = true
    @State private var override: String = "None"
    
    let availableKeys = [
        "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",
        "D0", "D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "D9",
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
        "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
        "Space", "Enter", "Tab", "Escape"
    ]
    
    let overrideOptions = ["None", "A", "B", "C", "D"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("⌨ Configure Mode \(mode.modeNumber) Hotkey")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0)))
                Spacer()
            }
            .padding(25)
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
            
            // Form
            VStack(spacing: 20) {
                // Key Selection
                HStack(alignment: .center) {
                    Text("Hotkey Key:")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 150, alignment: .leading)
                    
                    Picker("", selection: $selectedKey) {
                        ForEach(availableKeys, id: \.self) { key in
                            Text(key).tag(key)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)
                }
                
                // Modifiers
                HStack(alignment: .center) {
                    Text("Modifiers:")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 150, alignment: .leading)
                    
                    HStack(spacing: 15) {
                        Toggle("Ctrl", isOn: $useCtrl)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 10))
                        
                        Toggle("Alt", isOn: $useAlt)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 10))
                        
                        Toggle("Shift", isOn: $useShift)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 10))
                    }
                    
                    Spacer()
                }
                
                // Override
                HStack(alignment: .center) {
                    Text("Override Suggestion:")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 150, alignment: .leading)
                    
                    Picker("", selection: $override) {
                        ForEach(overrideOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)
                }
                
                // Preview
                HStack(alignment: .center) {
                    Text("Preview:")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .frame(width: 150, alignment: .leading)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(previewText)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0)))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                            .background(Color(NSColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1.0)))
                            .cornerRadius(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color(NSColor(red: 0.31, green: 0.31, blue: 0.31, alpha: 1.0)), lineWidth: 1)
                            )
                        
                        if override != "None" {
                            Text("🎯 Override: Suggestion \(override)")
                                .font(.system(size: 10))
                                .foregroundColor(Color(NSColor(red: 0.71, green: 0.71, blue: 0.71, alpha: 1.0)))
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
                .frame(height: 80)
                
                // Enabled toggle
                HStack {
                    Spacer()
                    Toggle("✓ Enable this hotkey", isOn: $isEnabled)
                        .toggleStyle(.checkbox)
                        .font(.system(size: 11))
                }
                
                Spacer()
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 20)
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
            
            // Buttons
            HStack(spacing: 15) {
                Spacer()
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(SettingsButtonStyle(color: Color(NSColor(red: 0.39, green: 0.39, blue: 0.39, alpha: 1.0))))
                
                Button("Save Hotkey") {
                    saveHotkey()
                    dismiss()
                }
                .buttonStyle(SettingsButtonStyle(color: Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0))))
            }
            .padding(25)
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
        }
        .frame(width: 500, height: 450)
        .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
        .onAppear {
            loadModeConfig()
        }
    }
    
    var previewText: String {
        var parts: [String] = []
        if useCtrl { parts.append("Ctrl") }
        if useAlt { parts.append("Alt") }
        if useShift { parts.append("Shift") }
        parts.append(selectedKey)
        
        return parts.isEmpty ? "No hotkey selected" : parts.joined(separator: " + ")
    }
    
    func loadModeConfig() {
        selectedKey = mode.key
        useCtrl = mode.useCtrl
        useAlt = mode.useAlt
        useShift = mode.useShift
        isEnabled = mode.isEnabled
        override = mode.override.isEmpty ? "None" : mode.override
    }
    
    func saveHotkey() {
        var updatedMode = mode
        updatedMode.key = selectedKey
        updatedMode.useCtrl = useCtrl
        updatedMode.useAlt = useAlt
        updatedMode.useShift = useShift
        updatedMode.isEnabled = isEnabled
        updatedMode.override = override == "None" ? "" : override
        
        settingsService.updateMode(updatedMode)
    }
}
