import CoreData
import Testing

@testable import NotesApp

@MainActor
struct NotesLocalDataSourceTests {
    private var coreDataManager: CoreDataManaging!
    
    init() async throws {
        let persistentContainer = try await makeInMemoryPersistentContainer(modelName: "NotesApp")
        self.coreDataManager = MockCoreDataManager(persistentContainer: persistentContainer)
    }
    
    @available(iOS 13.0, *)
    @Test("dataSource When insert a new note Should execute with no error")
    func testWhenInsertNewNoteShouldExecuteWithNoError() async throws {
        // Given
        let subject = makeSubjectUnitTest(coreDataManager: coreDataManager)
        let newNote = Note(
            title: "Title",
            content: "Description",
            createdAtMillis: 0,
            updatedAtMillis: 0
        )
        
        // When
        let generatedUuid = try subject.insertNote(note: newNote)
        let noteByUuid = try subject.getNote(by: generatedUuid)
        
        // Then
        let note = try #require(noteByUuid, "Note should not be nil")
        #expect(note.title == "Title")
        #expect(note.content == "Description")
        #expect(note.isDone == false)
    }
    
    @available(iOS 13.0, *)
    @Test("dataSource When get note by ID Should return a valid note")
    func testWhenGetNoteByIdShouldReturnValidNote() async throws {
        // Given
        let subject = makeSubjectUnitTest(coreDataManager: coreDataManager)
        let newNote: Note = .init(title: "Title", content: "Description", createdAtMillis: 0, updatedAtMillis: 0)
        let generatedUuid = try subject.insertNote(note: newNote)
        
        // When
        let noteByUuid = try subject.getNote(by: generatedUuid)
        
        // Then
        let note = try #require(noteByUuid, "Not should not be nil")
        #expect(note.title == "Title")
        #expect(note.content == "Description")
        #expect(note.createdAtMillis == 0)
        #expect(note.updatedAtMillis == 0)
        #expect(!note.isDone)
    }
    
    @available(iOS 13.0, *)
    @Test("dataSource When update note Should execute without error")
    func testWhenUpdateNoteShouldExecuteWithoutError() async throws {
        // Given
        let subject = makeSubjectUnitTest(coreDataManager: coreDataManager)
        let newNote = Note(
            title: "Title",
            content: "Description",
            createdAtMillis: 0,
            updatedAtMillis: 0
        )
        let generatedUuid = try subject.insertNote(note: newNote)
        let changedNote = Note(
            title: "New title",
            content: "New description",
            createdAtMillis: 0,
            updatedAtMillis: 1000,
            uuid: generatedUuid
        )
        
        // When
        // Then
        try subject.updateNote(note: changedNote)
    }
    
    @available(iOS 13.0, *)
    @Test("dataSource When delete note by uuid Should execute without error")
    func testWhenDeleteNoteByUuidShouldExecuteWithoutError() async throws {
        // Given
        let subject = makeSubjectUnitTest(coreDataManager: coreDataManager)
        let newNote = Note(
            title: "Title",
            content: "Description",
            createdAtMillis: 0,
            updatedAtMillis: 0
        )
        let generatedUuid = try subject.insertNote(note: newNote)
        
        // When
        try subject.deleteNote(by: generatedUuid)
        let note = try subject.getNote(by: generatedUuid)
        
        // Then
        #expect(note == nil)
    }
    
    @available(iOS 13.0, *)
    @Test("dataSource When get all notes Should return an empty array")
    func testWhenGetAllNotesShouldReturnAnEmptyArray() async throws {
        // Given
        let subject = makeSubjectUnitTest(coreDataManager: coreDataManager)
        
        // When
        let notes = try subject.getAllNotes()
        
        // Then
        #expect(notes.isEmpty)
    }
}

private extension NotesLocalDataSourceTests {
    func makeSubjectUnitTest(coreDataManager: CoreDataManaging) -> NotesLocalDataSourcing {
        return NotesLocalDataSource(coreDataManager: coreDataManager)
    }
    
    func makeInMemoryPersistentContainer(modelName: String) async throws -> NSPersistentContainer {
        let container = NSPersistentContainer(name: modelName)
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]

        container.loadPersistentStores { _, error in
            if let error = error {
                print("Erro ao carregar Core Data: \(error)")
            }
        }
        return container
    }
}
