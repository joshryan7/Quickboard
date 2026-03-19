//
//  SystemSettingsLinks.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//

import AppKit

enum SystemSettingsLinks {
    static func openAccessibility() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
    
    static func openInputMonitoring() {
        if let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
        ) {
            NSWorkspace.shared.open(url)
        }
    }
}
