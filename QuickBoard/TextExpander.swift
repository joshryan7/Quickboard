//
//  TextExpander.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//


import Cocoa

final class TextExpander {

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    private var buffer = ""
    private let maxBuffer = 50

    // you’ll inject this from the store later
    var snippets: [Snippet] = []
    
    private var isExpanding = false

    func start() {

        let mask = (1 << CGEventType.keyDown.rawValue)

        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            guard type == .keyDown else { return Unmanaged.passUnretained(event) }

            let mySelf = Unmanaged<TextExpander>
                .fromOpaque(refcon!)
                .takeUnretainedValue()

            return mySelf.handleKeyDown(event: event)
        }

        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        )

        guard let eventTap else {
            print("Failed to create event tap.")
            return
        }

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }

        CGEvent.tapEnable(tap: eventTap, enable: true)
        print("TextExpander started.")
    }

    func stop() {
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
        buffer = ""
    }

    private func handleKeyDown(event: CGEvent) -> Unmanaged<CGEvent>? {

        if isExpanding {
            return Unmanaged.passUnretained(event)
        }

        guard let str = event.keyboardString else {
            return Unmanaged.passUnretained(event)
        }

        // We only care about single-character input
        guard str.count == 1 else {
            return Unmanaged.passUnretained(event)
        }

        appendToBuffer(str)

        if let match = snippets.first(where: { buffer.hasSuffix($0.trigger) }) {

            let snippet = match

            // Defer expansion OUTSIDE the event tap
            DispatchQueue.main.async {
                self.expand(match: snippet)
            }

            return nil   // ⬅️ swallow the final trigger character
        }

        return Unmanaged.passUnretained(event)
    }

    private func appendToBuffer(_ str: String) {
        buffer.append(str)
        if buffer.count > maxBuffer {
            buffer = String(buffer.suffix(maxBuffer))
        }
    }

    private func expand(match: Snippet) {

        isExpanding = true
        buffer = ""

        let deleteCount = match.trigger.count

        for _ in 0..<deleteCount {
            sendKey(keyCode: 51) // backspace
        }

        switch match.insertMode {
        case .type:
            typeText(match.replacement)

        case .paste:
            pasteText(match.replacement)
        }

        isExpanding = false
    }

    private func sendKey(keyCode: CGKeyCode) {
        guard let src = CGEventSource(stateID: .hidSystemState) else { return }
        let keyDown = CGEvent(keyboardEventSource: src, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: src, virtualKey: keyCode, keyDown: false)
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }

    private func typeText(_ text: String) {
        guard let src = CGEventSource(stateID: .hidSystemState) else { return }
        for scalar in text.unicodeScalars {
            var u = UniChar(scalar.value)
            if let down = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: true),
               let up = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: false) {
                down.keyboardSetUnicodeString(stringLength: 1, unicodeString: &u)
                up.keyboardSetUnicodeString(stringLength: 1, unicodeString: &u)
                down.post(tap: .cghidEventTap)
                up.post(tap: .cghidEventTap)
            }
        }
    }
    
    private func pasteText(_ text: String) {
        let pasteboard = NSPasteboard.general

        // Save previous string contents (not items!)
        let previousString = pasteboard.string(forType: .string)

        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)

        // ⌘V
        sendKeyCombo(keyCode: 9, modifiers: .maskCommand)

        // Restore clipboard safely
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            pasteboard.clearContents()
            if let previousString {
                pasteboard.setString(previousString, forType: .string)
            }
        }
    }
    
    private func sendKeyCombo(keyCode: CGKeyCode, modifiers: CGEventFlags) {
        guard let src = CGEventSource(stateID: .hidSystemState) else { return }

        let keyDown = CGEvent(
            keyboardEventSource: src,
            virtualKey: keyCode,
            keyDown: true
        )
        keyDown?.flags = modifiers

        let keyUp = CGEvent(
            keyboardEventSource: src,
            virtualKey: keyCode,
            keyDown: false
        )
        keyUp?.flags = modifiers

        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}

private extension CGEvent {
    var keyboardString: String? {
        guard let ns = self.getUnicodeString() else { return nil }
        return ns
    }

    func getUnicodeString() -> String? {
        var length: Int = 0
        self.keyboardGetUnicodeString(maxStringLength: 0, actualStringLength: &length, unicodeString: nil)
        guard length > 0 else { return nil }
        var buffer = [UniChar](repeating: 0, count: length)
        self.keyboardGetUnicodeString(maxStringLength: length, actualStringLength: &length, unicodeString: &buffer)
        return String(utf16CodeUnits: buffer, count: length)
    }
}
