//
//  SettingsView.swift
//  GlobalHotkeyApiTrigger
//
//  Created by Jayesh Thakare on 25/12/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsService: SettingsService
    @Environment(\.dismiss) var dismiss
    
    @State private var apiBaseUrl: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var devBuy: String = ""
    @State private var bnbDevBuy: String = ""
    @State private var bnbGweiFee: String = ""
    @State private var usd1DevBuy: String = ""
    @State private var priorityFee: String = ""
    @State private var tipAmount: String = ""
    @State private var description: String = ""
    @State private var pumpEnabled: Bool = true
    @State private var bonkEnabled: Bool = false
    @State private var fourEnabled: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("⚙ Application Settings")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0)))
                Spacer()
            }
            .padding(25)
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
            
            // Form
            ScrollView {
                VStack(spacing: 18) {
                    FormField(label: "API Base URL:", text: $apiBaseUrl)
                    FormField(label: "Username:", text: $username)
                    FormField(label: "Password:", text: $password, isSecure: true)
                    FormField(label: "Dev Buy (SOL):", text: $devBuy)
                    FormField(label: "BNB Dev Buy:", text: $bnbDevBuy)
                    FormField(label: "BNB Gwei Fee:", text: $bnbGweiFee)
                    FormField(label: "USD1 Dev Buy:", text: $usd1DevBuy)
                    FormField(label: "Priority Fee:", text: $priorityFee)
                    FormField(label: "Tip Amount:", text: $tipAmount)
                    FormField(label: "Description:", text: $description)
                    
                    // Toggles
                    HStack(spacing: 20) {
                        Text("Toggles:")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                            .frame(width: 150, alignment: .leading)
                        
                        Toggle("Pump", isOn: $pumpEnabled)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 11))
                        
                        Toggle("Four", isOn: $fourEnabled)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 11))
                        
                        Toggle("Bonk", isOn: $bonkEnabled)
                            .toggleStyle(.checkbox)
                            .font(.system(size: 11))
                        
                        Spacer()
                    }
                }
                .padding(.horizontal, 25)
                .padding(.vertical, 20)
            }
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
            
            // Buttons
            HStack(spacing: 15) {
                Spacer()
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(SettingsButtonStyle(color: Color(NSColor(red: 0.39, green: 0.39, blue: 0.39, alpha: 1.0))))
                
                Button("Save Changes") {
                    saveSettings()
                    dismiss()
                }
                .buttonStyle(SettingsButtonStyle(color: Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0))))
            }
            .padding(25)
            .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
        }
        .background(Color(NSColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)))
        .onAppear {
            loadSettings()
        }
    }
    
    func loadSettings() {
        let settings = settingsService.settings
        apiBaseUrl = settings.apiBaseUrl
        username = settings.username
        password = settings.password
        devBuy = String(settings.devBuy)
        bnbDevBuy = String(settings.bnbDevBuy)
        bnbGweiFee = String(settings.bnbGweiFee)
        usd1DevBuy = String(settings.usd1DevBuy)
        priorityFee = String(settings.priorityFee)
        tipAmount = String(settings.tipAmount)
        description = settings.description
        pumpEnabled = settings.pumpEnabled
        bonkEnabled = settings.bonkEnabled
        fourEnabled = settings.fourEnabled
    }
    
    func saveSettings() {
        settingsService.settings.apiBaseUrl = apiBaseUrl
        settingsService.settings.username = username
        settingsService.settings.password = password
        settingsService.settings.devBuy = Double(devBuy) ?? 0.001
        settingsService.settings.bnbDevBuy = Double(bnbDevBuy) ?? 0.01
        settingsService.settings.bnbGweiFee = Double(bnbGweiFee) ?? 6.0
        settingsService.settings.usd1DevBuy = Double(usd1DevBuy) ?? 5.0
        settingsService.settings.priorityFee = Double(priorityFee) ?? 0.001
        settingsService.settings.tipAmount = Double(tipAmount) ?? 0.0
        settingsService.settings.description = description
        settingsService.settings.pumpEnabled = pumpEnabled
        settingsService.settings.bonkEnabled = bonkEnabled
        settingsService.settings.fourEnabled = fourEnabled
        
        settingsService.saveSettings()
        settingsService.addLog("Settings updated successfully!", type: .success)
    }
}

struct FormField: View {
    let label: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white)
                .frame(width: 150, alignment: .leading)
            
            if isSecure {
                SecureField("", text: $text)
                    .textFieldStyle(CustomTextFieldStyle())
            } else {
                TextField("", text: $text)
                    .textFieldStyle(CustomTextFieldStyle())
            }
        }
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 11))
            .padding(8)
            .background(Color(NSColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1.0)))
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color(NSColor(red: 0.31, green: 0.31, blue: 0.31, alpha: 1.0)), lineWidth: 1)
            )
    }
}

struct SettingsButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(configuration.isPressed ? Color(NSColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1.0)) : Color(NSColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1.0)))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(NSColor(red: 0.31, green: 0.31, blue: 0.31, alpha: 1.0)), lineWidth: 1)
            )
    }
}
