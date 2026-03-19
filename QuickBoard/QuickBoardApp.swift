//
//  QuickBoardApp.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//

import SwiftUI
import AppKit

@main
struct QuickBoardApp: App {
    
    let persistenceController = PersistenceController.shared
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            ContentView()
                .environment(\.managedObjectContext,
                              persistenceController.container.viewContext)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    
    private var statusBarController: StatusBarController?
    private let popover = NSPopover()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        let contentView = ContentView()
        popover.contentSize = NSSize(width: 360, height: 320)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: contentView)
        
        statusBarController = StatusBarController(popover: popover)
    }
}
