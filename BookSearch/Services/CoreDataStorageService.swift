//
//  CoreDataStorageService.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import Foundation
import CoreData

// MARK: - BookEntity

/// manual NSManagedObject subclass for the BookEntity Core Data entity
@objc(BookEntity)
public class BookEntity: NSManagedObject {
    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var authors: String?
    @NSManaged public var publisher: String?
    @NSManaged public var coverURL: String?
    @NSManaged public var bookDescription: String?
    @NSManaged public var firstPublishYear: Int32
    @NSManaged public var pageCount: Int32
    @NSManaged public var dateAdded: Date?
}

extension BookEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<BookEntity> {
        return NSFetchRequest<BookEntity>(entityName: "BookEntity")
    }
}

// MARK: - Core Data Storage Service

/// all Core Data operations for managing favorite books.
/// methods to fetch, save, delete, and check for favorite books.
final class CoreDataStorageService {

    static let shared = CoreDataStorageService()

    private let context: NSManagedObjectContext

    private init(context: NSManagedObjectContext = PersistenceController.shared.viewContext) {
        self.context = context
    }

    // MARK: - Fetch

    /// fetches all saved favorite books, ordered by date added
    func fetchFavorites() -> [Book] {
        let request: NSFetchRequest<BookEntity> = BookEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "dateAdded", ascending: false)
        ]

        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toBook() }
        } catch {
            print("Failed to fetch favorites: \(error)")
            return []
        }
    }

    // MARK: - Save

    /// saves a book as a favorite, does nothing if already saved
    func saveFavorite(_ book: Book) {
        guard !isFavorite(id: book.id) else { return }

        let entity = BookEntity(context: context)
        entity.id               = book.id
        entity.title            = book.title
        entity.authors          = book.authors.joined(separator: "|||")
        entity.publisher        = book.publisher
        entity.coverURL         = book.coverURL?.absoluteString
        entity.bookDescription  = book.description
        entity.firstPublishYear = Int32(book.firstPublishYear ?? 0)
        entity.pageCount        = Int32(book.pageCount ?? 0)
        entity.dateAdded        = Date()

        PersistenceController.shared.save()
    }

    // MARK: - Delete

    /// removes a book from favorites by its identifier
    func deleteFavorite(id: String) {
        let request: NSFetchRequest<BookEntity> = BookEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)

        do {
            let results = try context.fetch(request)
            for entity in results {
                context.delete(entity)
            }
            PersistenceController.shared.save()
        } catch {
            print("Failed to delete favorite: \(error)")
        }
    }

    // MARK: - Check

    /// returns true if a book with the given ID exists in favorites.
    func isFavorite(id: String) -> Bool {
        let request: NSFetchRequest<BookEntity> = BookEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1

        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            print("Failed to check favorite: \(error)")
            return false
        }
    }
}

// MARK: BookEntity / Book Conversion

extension BookEntity {

    /// converts a Core Data into the app's domain book model.
    func toBook() -> Book {
        Book(
            id: self.id ?? UUID().uuidString,
            title: self.title ?? "Untitled",
            authors: self.authors?.components(separatedBy: "|||") ?? ["Unknown Author"],
            publisher: self.publisher ?? "Unknown Publisher",
            coverURL: {
                guard let urlString = self.coverURL else { return nil }
                return URL(string: urlString)
            }(),
            description: self.bookDescription,
            firstPublishYear: self.firstPublishYear == 0 ? nil : Int(self.firstPublishYear),
            pageCount: self.pageCount == 0 ? nil : Int(self.pageCount)
        )
    }
}
