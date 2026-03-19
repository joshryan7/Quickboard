//
//  Snippet.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//

import Foundation

enum InsertMode: String, Codable, CaseIterable {
    case type
    case paste
}

struct Snippet: Identifiable, Equatable {
    let id: UUID
    var trigger: String
    var replacement: String
    var insertMode: InsertMode
}
