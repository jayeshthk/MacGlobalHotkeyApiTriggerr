import SwiftUI

struct ModeCardView: View {
    let mode: ModeConfig
    @State private var isHovered = false
    @State private var showingHotkeyConfig = false
    @EnvironmentObject var settingsService: SettingsService
    @EnvironmentObject var apiService: APIService
    
    let modeNames = [
        "Default Image + Suggestion A",
        "Text Image + Suggestion B",
        "ASCII Image + Suggestion C",
        "Initial Image + Suggestion D",
        "Profile Image Processing",
        "Stock Image (Whitelist)"
    ]
    
    let modeIcons = ["🖼️", "📄", "🔣", "✨", "👤", "📦"]
    
    let modeColors: [Color] = [
        Color(NSColor(red: 0.0, green: 0.59, blue: 1.0, alpha: 1.0)),
        Color(NSColor(red: 0.47, green: 0.39, blue: 1.0, alpha: 1.0)),
        Color(NSColor(red: 1.0, green: 0.55, blue: 0.31, alpha: 1.0)),
        Color(NSColor(red: 0.31, green: 0.78, blue: 0.47, alpha: 1.0)),
        Color(NSColor(red: 1.0, green: 0.78, blue: 0.31, alpha: 1.0)),
        Color(NSColor(red: 1.0, green: 0.39, blue: 0.59, alpha: 1.0))
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Accent bar
            Rectangle()
                .fill(modeColors[mode.modeNumber - 1])
                .frame(height: 3)
            
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Text("\(modeIcons[mode.modeNumber - 1])  MODE \(mode.modeNumber)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(modeColors[mode.modeNumber - 1])
                    
                    Spacer()
                }
                
                // Description
                Text(modeNames[mode.modeNumber - 1])
                    .font(.system(size: 10))
                    .foregroundColor(Color(NSColor(red: 0.71, green: 0.71, blue: 0.71, alpha: 1.0)))
                    .lineLimit(2)
                    .frame(height: 32, alignment: .top)
                
                // Hotkey display
                VStack(alignment: .leading, spacing: 4) {
                    if mode.isEnabled {
                        Text("⌨ Hotkey: \(mode.hotkeyDisplayString)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color(NSColor(red: 0.47, green: 0.47, blue: 0.47, alpha: 1.0)))
                        
                        if !mode.override.isEmpty {
                            Text("🎯 Override: Suggestion \(mode.override)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(Color(NSColor(red: 0.47, green: 0.47, blue: 0.47, alpha: 1.0)))
                        }
                    } else {
                        Text("🔴 Not configured")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color(NSColor(red: 0.47, green: 0.47, blue: 0.47, alpha: 1.0)))
                    }
                }
                .frame(height: 40, alignment: .top)
                
                Spacer()
                
                // Buttons
                HStack(spacing: 8) {
                    Button(action: {
                        Task {
                            await apiService.callAPI(for: mode.modeNumber)
                        }
                    }) {
                        Text("▶ Test")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(modeColors[mode.modeNumber - 1])
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(ModeCardButtonStyle())
                    
                    Button(action: {
                        showingHotkeyConfig = true
                    }) {
                        Text("⌨ Edit")
                            .font(.system(size: 9, weight: .regular))
                            .foregroundColor(Color(NSColor(red: 0.71, green: 0.71, blue: 0.71, alpha: 1.0)))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(ModeCardButtonStyle())
                }
            }
            .padding(15)
        }
        .frame(height: 220)
        .background(isHovered ? Color(NSColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1.0)) : Color(NSColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1.0)))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(NSColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1.0)), lineWidth: 1)
        )
        .onHover { hovering in
            isHovered = hovering
        }
        .sheet(isPresented: $showingHotkeyConfig) {
            HotkeyConfigView(mode: mode)
        }
    }
}

struct ModeCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color(NSColor(red: 0.27, green: 0.27, blue: 0.27, alpha: 1.0)) : Color(NSColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1.0)))
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color(NSColor(red: 0.31, green: 0.31, blue: 0.31, alpha: 1.0)), lineWidth: 1)
            )
    }
}
