//
//  PersistenceController.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import CoreData

// MARK: - Core Data Stack

/// sets up and manages the Core Data persistent container
/// provides shared instance and view context for the main queue
struct PersistenceController {

    static let shared = PersistenceController()

    /// an in memory store used for SwiftUI previews and unit tests
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BookSearchModel")

        if inMemory {
            container.persistentStoreDescriptions.first?.url =
                URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Core Data failed to load: \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    /// main-queue managed object context
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    /// saves view context if there are pending changes
    func save() {
        let context = viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Core Data save error: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}
