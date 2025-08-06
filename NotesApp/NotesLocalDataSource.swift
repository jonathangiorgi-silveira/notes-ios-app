import Foundation
import CoreData

final class NotesLocalDataSource: NotesLocalDataSourcing {
    private let coreDataManager: CoreDataManaging
    
    init(coreDataManager: CoreDataManaging = CoreDataManager.shared) {
        self.coreDataManager = coreDataManager
    }
    
    func getNote(by uuid: String) throws -> Note? {
        guard let entity = try fetchNote(by: uuid) else {
            return nil
        }
        return Note(title: entity.title ?? "",
                    content: entity.content,
                    createdAtMillis: entity.created_at_millis,
                    updatedAtMillis: entity.updated_at_millis,
                    uuid: entity.uuid ?? "",
                    id: entity.id,
                    isDone: entity.is_done)
    }
    
    func getAllNotes() throws -> [Note] {
        let fetchRequest = NSFetchRequest<NoteEntity>(entityName: "NoteEntity")
        let results = try coreDataManager.viewContext.fetch(fetchRequest)
        return results.map { entity in
            Note(title: entity.title ?? "",
                 content: entity.content,
                 createdAtMillis: entity.created_at_millis,
                 updatedAtMillis: entity.updated_at_millis,
                 uuid: entity.uuid ?? "",
                 id: entity.id,
                 isDone: entity.is_done)
        }
    }
    
    func insertNote(note: Note) throws -> String {
        let uuid = UUID().uuidString
        let entity = NoteEntity(context: coreDataManager.viewContext)
        entity.uuid = uuid
        entity.id = note.id
        entity.title = note.title
        entity.content = note.content
        entity.is_done = note.isDone
        entity.created_at_millis = note.createdAtMillis
        entity.updated_at_millis = note.updatedAtMillis
        coreDataManager.viewContext.insert(entity)
        try saveIfNeeded()
        return uuid
    }
    
    func updateNote(note: Note) throws {
        guard let entity = try fetchNote(by: note.uuid) else {
            return
        }
        entity.id = note.id
        entity.title = note.title
        entity.content = note.content
        entity.is_done = note.isDone
        entity.created_at_millis = note.createdAtMillis
        entity.updated_at_millis = note.updatedAtMillis
        try saveIfNeeded()
    }
    
    func deleteNote(by uuid: String) throws {
        guard let entity = try fetchNote(by: uuid) else {
            return
        }
        coreDataManager.viewContext.delete(entity)
        try saveIfNeeded()
    }
        
    private func fetchNote(by uuid: String) throws -> NoteEntity? {
        let request = NSFetchRequest<NoteEntity>(entityName: "NoteEntity")
        request.predicate = NSPredicate(format: "uuid == %@", uuid as CVarArg)
        request.fetchLimit = 1

        let result = try coreDataManager.viewContext.fetch(request)
        return result.first
    }
    
    private func saveIfNeeded() throws {
        do {
            guard coreDataManager.viewContext.hasChanges else {
                return
            }
            _ = try coreDataManager.viewContext.save()
        } catch {
            coreDataManager.viewContext.rollback()
        }
    }
}
