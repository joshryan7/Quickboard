//
//  AccessibilityPermission.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//


import Foundation
import ApplicationServices

enum AccessibilityPermission {
    static func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    /// Pops the system prompt (only works if the app is in a normal .app bundle and launched normally)
    @discardableResult
    static func requestPrompt() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}