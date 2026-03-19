//
//  SnippetStore.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//


import CoreData
import Combine

@MainActor
final class SnippetStore: ObservableObject {

    @Published private(set) var snippets: [Snippet] = []

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
        load()
    }

    // MARK: - Load

    func load() {
        let request: NSFetchRequest<SnippetEntity> = SnippetEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]

        do {
            let results = try context.fetch(request)
            snippets = results.map(Snippet.init)
        } catch {
            print("Failed to load snippets:", error)
        }
    }

    // MARK: - CRUD

    func add(trigger: String, replacement: String, insertMode: InsertMode) {
        let entity = SnippetEntity(context: context)
        let snippet = Snippet(
            id: UUID(),
            trigger: trigger,
            replacement: replacement,
            insertMode: insertMode
        )

        entity.update(from: snippet)
        save()
    }

    func delete(_ snippet: Snippet) {
        let request: NSFetchRequest<SnippetEntity> = SnippetEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", snippet.id as CVarArg)

        if let entity = try? context.fetch(request).first {
            context.delete(entity)
            save()
        }
    }

    // MARK: - Save

    private func save() {
        do {
            try context.save()
            load()
        } catch {
            print("Failed to save snippets:", error)
        }
    }
}
