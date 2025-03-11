//
//  SafariWebExtensionHandler.swift
//  Syver Extension
//
//  Created by Wiktor Drab on 10/03/2025.
//

import SafariServices
import os.log

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {

    func beginRequest(with context: NSExtensionContext) {
        guard let request = context.inputItems.first as? NSExtensionItem else { return }

        /*let profile: UUID?
        if #available(iOS 17.0, macOS 14.0, *) {
            profile = request.userInfo?[SFExtensionProfileKey] as? UUID
        } else {
            profile = request.userInfo?["profile"] as? UUID
        }*/

        let message: Any?
        if #available(iOS 15.0, macOS 11.0, *) {
            message = request.userInfo?[SFExtensionMessageKey]
        } else {
            message = request.userInfo?["message"]
        }
        
        guard let dict = message as? [String: Any],
              let action = dict["action"] as? String else {
            // niepoprawna wiadomość
            respond(context: context, data: ["error": "No valid action"])
            return
        }

        switch action {
        case "getDarkModeSetting":
            // Odczytujemy z UserDefaults
            let darkModeValue = UserDefaults(suiteName: "group.com.drab.Syver")?.string(forKey: "darkMode") ?? "system"
            // Odpowiadamy do content.js
            respond(context: context, data: ["darkMode": darkModeValue])

        default:
            respond(context: context, data: ["error": "Unknown action: \(action)"])
        }

        /*os_log(.default, "Received message from browser.runtime.sendNativeMessage: %@ (profile: %@)", String(describing: message), profile?.uuidString ?? "none")

        let response = NSExtensionItem()
        if #available(iOS 15.0, macOS 11.0, *) {
            response.userInfo = [ SFExtensionMessageKey: [ "echo": message ] ]
        } else {
            response.userInfo = [ "message": [ "echo": message ] ]
        }

        context.completeRequest(returningItems: [ response ], completionHandler: nil)*/
    }
    private func respond(context: NSExtensionContext, data: [String: Any]) {
        let responseItem = NSExtensionItem()
        // SFExtensionMessageKey w nowszych iOS, "message" w starszych
        if #available(iOS 15.0, macOS 11.0, *) {
            responseItem.userInfo = [ SFExtensionMessageKey: data ]
        } else {
            responseItem.userInfo = [ "message": data ]
        }
        context.completeRequest(returningItems: [responseItem], completionHandler: nil)
    }
}
