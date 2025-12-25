import Foundation
import Combine

class APIService: ObservableObject {
    static let shared = APIService()
    
    @Published var isProcessing: Bool = false
    
    private init() {}
    
    func callAPI(for mode: Int) async {
        let settings = SettingsService.shared.settings
        
        guard let modeConfig = settings.modes.first(where: { $0.modeNumber == mode }) else {
            SettingsService.shared.addLog("Mode \(mode) not found", type: .error)
            return
        }
        
        await MainActor.run {
            self.isProcessing = true
        }
        
        let urlString = buildAPIURL(mode: mode, settings: settings, modeConfig: modeConfig)
        
        guard let url = URL(string: urlString) else {
            SettingsService.shared.addLog("Invalid API URL", type: .error)
            return
        }
        
        SettingsService.shared.addLog("Calling Mode \(mode) API...", type: .info)
        SettingsService.shared.addLog("URL: \(urlString)", type: .info)
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                SettingsService.shared.addLog("Invalid response", type: .error)
                return
            }
            
            if httpResponse.statusCode == 200 {
                let responseString = String(data: data, encoding: .utf8) ?? "No response body"
                let preview = String(responseString.prefix(500))
                
                SettingsService.shared.addLog("Mode \(mode) API call successful! Status: \(httpResponse.statusCode)", type: .success)
                SettingsService.shared.addLog("Response: \(preview)...", type: .info)
                
                // Show success notification
                showNotification(title: "Mode \(mode) Success!", message: "API call completed successfully", isSuccess: true)
            } else {
                let errorString = String(data: data, encoding: .utf8) ?? "No error message"
                SettingsService.shared.addLog("Mode \(mode) API call failed! Status: \(httpResponse.statusCode)", type: .error)
                SettingsService.shared.addLog("Error: \(errorString)", type: .error)
                
                // Show error notification
                showNotification(title: "Mode \(mode) Failed!", message: "Status: \(httpResponse.statusCode)", isSuccess: false)
            }
        } catch {
            SettingsService.shared.addLog("Mode \(mode) API call error: \(error.localizedDescription)", type: .error)
            
            // Show error notification
            showNotification(title: "Mode \(mode) Error!", message: error.localizedDescription, isSuccess: false)
        }
        
        await MainActor.run {
            self.isProcessing = false
        }
    }
    
    private func buildAPIURL(mode: Int, settings: AppSettings, modeConfig: ModeConfig) -> String {
        var components = URLComponents(string: settings.apiBaseUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/")))!
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "username", value: settings.username),
            URLQueryItem(name: "password", value: settings.password),
            URLQueryItem(name: "mode", value: String(mode)),
            URLQueryItem(name: "devBuy", value: String(settings.devBuy)),
            URLQueryItem(name: "bnbDevBuy", value: String(settings.bnbDevBuy)),
            URLQueryItem(name: "bnbGweiFee", value: String(settings.bnbGweiFee)),
            URLQueryItem(name: "usd1DevBuy", value: String(settings.usd1DevBuy))
        ]
        
        if settings.priorityFee > 0 {
            queryItems.append(URLQueryItem(name: "priorityFee", value: String(settings.priorityFee)))
        }
        
        if settings.tipAmount > 0 {
            queryItems.append(URLQueryItem(name: "tipAmount", value: String(settings.tipAmount)))
        }
        
        if !settings.description.isEmpty {
            queryItems.append(URLQueryItem(name: "description", value: settings.description))
        }
        
        // Add override parameter if specified
        if !modeConfig.override.isEmpty {
            queryItems.append(URLQueryItem(name: "override", value: modeConfig.override))
        }
        
        // Add fourEnabled parameter
        queryItems.append(URLQueryItem(name: "fourEnabled", value: settings.fourEnabled ? "true" : "false"))
        
        // Add platform parameters
        queryItems.append(URLQueryItem(name: "pumpEnabled", value: settings.pumpEnabled ? "true" : "false"))
        queryItems.append(URLQueryItem(name: "bonkEnabled", value: settings.bonkEnabled ? "true" : "false"))
        
        components.queryItems = queryItems
        
        return components.url?.absoluteString ?? settings.apiBaseUrl
    }
    
    private func showNotification(title: String, message: String, isSuccess: Bool) {
        let notification = NSUserNotification()
        notification.title = title
        notification.informativeText = message
        notification.soundName = isSuccess ? NSUserNotificationDefaultSoundName : nil
        
        NSUserNotificationCenter.default.deliver(notification)
    }
}
