//
//  ModeConfig.swift
//  GlobalHotkeyApiTrigger
//
//  Created by Jayesh Thakare on 25/12/25.
//
import Foundation
// MARK: - Mode Configuration
struct ModeConfig: Codable, Identifiable {
    var id: Int { modeNumber }
    var modeNumber: Int
    var key: String
    var useCtrl: Bool
    var useAlt: Bool
    var useShift: Bool
    var isEnabled: Bool
    var override: String
    
    enum CodingKeys: String, CodingKey {
        case modeNumber = "ModeNumber"
        case key = "Key"
        case useCtrl = "UseCtrl"
        case useAlt = "UseAlt"
        case useShift = "UseShift"
        case isEnabled = "IsEnabled"
        case override = "Override"
    }
    
    var hotkeyString: String {
        var parts: [String] = []
        if useCtrl { parts.append("⌃") }
        if useAlt { parts.append("⌥") }
        if useShift { parts.append("⇧") }
        parts.append(key)
        return parts.joined(separator: " ")
    }
    
    var hotkeyDisplayString: String {
        var parts: [String] = []
        if useCtrl { parts.append("Ctrl") }
        if useAlt { parts.append("Alt") }
        if useShift { parts.append("Shift") }
        parts.append(key)
        return parts.joined(separator: " + ")
    }
    
    // Convert key string to Carbon key code
    func getCarbonKeyCode() -> Int {
        let keyMap: [String: Int] = [
            "A": 0, "B": 11, "C": 8, "D": 2, "E": 14, "F": 3, "G": 5, "H": 4, "I": 34,
            "J": 38, "K": 40, "L": 37, "M": 46, "N": 45, "O": 31, "P": 35, "Q": 12,
            "R": 15, "S": 1, "T": 17, "U": 32, "V": 9, "W": 13, "X": 7, "Y": 16, "Z": 6,
            "D0": 29, "D1": 18, "D2": 19, "D3": 20, "D4": 21, "D5": 23,
            "D6": 22, "D7": 26, "D8": 28, "D9": 25,
            "F1": 122, "F2": 120, "F3": 99, "F4": 118, "F5": 96, "F6": 97,
            "F7": 98, "F8": 100, "F9": 101, "F10": 109, "F11": 103, "F12": 111,
            "Space": 49, "Enter": 36, "Tab": 48, "Escape": 53
        ]
        return keyMap[key] ?? 0
    }
    
    // Get modifier flags
    func getModifierFlags() -> Int {
        var flags = 0
        if useCtrl { flags |= 1 << 12 } // controlKey
        if useAlt { flags |= 1 << 11 }  // optionKey
        if useShift { flags |= 1 << 9 } // shiftKey
        return flags
    }
}
