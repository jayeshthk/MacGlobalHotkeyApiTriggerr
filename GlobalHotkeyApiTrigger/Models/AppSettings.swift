import Foundation

// MARK: - App Settings init
struct AppSettings: Codable {
    var apiBaseUrl: String
    var username: String
    var password: String
    var devBuy: Double
    var bnbDevBuy: Double
    var bnbGweiFee: Double
    var usd1DevBuy: Double
    var priorityFee: Double
    var tipAmount: Double
    var description: String
    var pumpEnabled: Bool
    var bonkEnabled: Bool
    var fourEnabled: Bool
    var modes: [ModeConfig]
    
    enum CodingKeys: String, CodingKey {
        case apiBaseUrl = "ApiBaseUrl"
        case username = "Username"
        case password = "Password"
        case devBuy = "DevBuy"
        case bnbDevBuy = "BnbDevBuy"
        case bnbGweiFee
        case usd1DevBuy
        case priorityFee = "PriorityFee"
        case tipAmount = "TipAmount"
        case description = "Description"
        case pumpEnabled = "PumpEnabled"
        case bonkEnabled = "BonkEnabled"
        case fourEnabled = "FourEnabled"
        case modes = "Modes"
    }
    
    static var `default`: AppSettings {
        return AppSettings(
            apiBaseUrl: "http://localhost:3000/api/exe-launch",
            username: "admin.joe",
            password: "YOUR_PASSWORD",
            devBuy: 0.001,
            bnbDevBuy: 0.01,
            bnbGweiFee: 6.0,
            usd1DevBuy: 5.0,
            priorityFee: 0.001,
            tipAmount: 0.0,
            description: "",
            pumpEnabled: true,
            bonkEnabled: false,
            fourEnabled: false,
            modes: [
                ModeConfig(modeNumber: 1, key: "F1", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: "A"),
                ModeConfig(modeNumber: 2, key: "F2", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: "B"),
                ModeConfig(modeNumber: 3, key: "F3", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: "C"),
                ModeConfig(modeNumber: 4, key: "F4", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: "D"),
                ModeConfig(modeNumber: 5, key: "F5", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: ""),
                ModeConfig(modeNumber: 6, key: "F6", useCtrl: true, useAlt: true, useShift: false, isEnabled: true, override: "")
            ]
        )
    }
}
