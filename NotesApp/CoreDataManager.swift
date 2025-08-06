import Foundation
import CoreData

public protocol CoreDataManaging {
    var viewContext: NSManagedObjectContext { get }
}

public final class CoreDataManager: CoreDataManaging {
    private let persistentContainer: NSPersistentContainer
    
    public static let shared = CoreDataManager()
    
    public var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    private init() {
        persistentContainer = NSPersistentContainer(name: "NotesApp")
        persistentContainer.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Erro ao carregar Core Data: \(error)")
            }
        }
    }
}
