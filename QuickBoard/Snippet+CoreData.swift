//
//  Snippet+CoreData.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//

import CoreData

extension Snippet {
    init(entity: SnippetEntity) {
        self.id = entity.id!
        self.trigger = entity.trigger!
        self.replacement = entity.replacement!
        self.insertMode = InsertMode(rawValue: entity.insertMode!) ?? .type
    }
}

extension SnippetEntity {
    func update(from snippet: Snippet) {
        id = snippet.id
        trigger = snippet.trigger
        replacement = snippet.replacement
        insertMode = snippet.insertMode.rawValue
        createdAt = Date()
    }
}
