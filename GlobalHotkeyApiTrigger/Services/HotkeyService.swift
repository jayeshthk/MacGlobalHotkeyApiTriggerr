import Foundation
import Carbon
import AppKit
import Combine

class HotkeyService: ObservableObject {
    static let shared = HotkeyService()
    
    @Published var isInitialized: Bool = false
    
    private var hotkeys: [Int: EventHotKeyRef?] = [:]
    private var eventHandler: EventHandlerRef?
    
    private init() {
        setupEventHandler()
    }
    
    private func setupEventHandler() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        
        InstallEventHandler(GetApplicationEventTarget(), { (nextHandler, theEvent, userData) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            GetEventParameter(theEvent, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
            
            let modeNumber = Int(hotKeyID.id)
            
            // Trigger API call for this mode
            DispatchQueue.main.async {
                HotkeyService.shared.triggerMode(modeNumber)
            }
            
            return noErr
        }, 1, &eventType, nil, &self.eventHandler)
    }
    
    func registerAllHotkeys() {
        // Unregister existing hotkeys
        unregisterAllHotkeys()
        
        let settings = SettingsService.shared.settings
        
        for mode in settings.modes where mode.isEnabled {
            registerHotkey(for: mode)
        }
    }
    
    private func registerHotkey(for mode: ModeConfig) {
        let keyCode = UInt32(mode.getCarbonKeyCode())
        let modifiers = UInt32(mode.getModifierFlags())
        
        var hotKeyRef: EventHotKeyRef?
        var hotKeyID = EventHotKeyID(signature: OSType(0x4D4C5052), id: UInt32(mode.modeNumber)) // 'MLPR' = Mode Launcher Pro
        
        let status = RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
        
        if status == noErr {
            hotkeys[mode.modeNumber] = hotKeyRef
            SettingsService.shared.addLog("Registered Mode \(mode.modeNumber): \(mode.hotkeyDisplayString)", type: .success)
        } else {
            SettingsService.shared.addLog("Failed to register Mode \(mode.modeNumber): \(mode.hotkeyDisplayString)", type: .error)
        }
    }
    
    private func unregisterAllHotkeys() {
        for (_, hotKeyRef) in hotkeys {
            if let ref = hotKeyRef {
                UnregisterEventHotKey(ref)
            }
        }
        hotkeys.removeAll()
    }
    
    private func triggerMode(_ modeNumber: Int) {
        SettingsService.shared.addLog("Mode \(modeNumber) hotkey pressed!", type: .info)
        
        // Show notification
        showNotification(title: "Mode \(modeNumber) Triggered", message: "Calling API...")
        
        // Call API
        Task {
            await APIService.shared.callAPI(for: modeNumber)
        }
    }
    
    private func showNotification(title: String, message: String) {
        let notification = NSUserNotification()
        notification.title = title
        notification.informativeText = message
        notification.soundName = NSUserNotificationDefaultSoundName
        
        NSUserNotificationCenter.default.deliver(notification)
    }
    
    deinit {
        unregisterAllHotkeys()
        if let handler = eventHandler {
            RemoveEventHandler(handler)
        }
    }
}
