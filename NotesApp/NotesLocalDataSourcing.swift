import Foundation

protocol NotesLocalDataSourcing {
    func getNote(by uuid: String) throws -> Note?
    func getAllNotes() throws -> [Note]
    func insertNote(note: Note) throws -> String
    func updateNote(note: Note) throws
    func deleteNote(by uuid: String) throws
}
