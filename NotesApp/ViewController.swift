//
//  ViewController.swift
//  NotesApp
//
//  Created by Jonathan Giorgi Silveira on 29/07/25.
//
import Dispatch
import UIKit

class ViewController: UIViewController {
    private let dataSource: NotesLocalDataSourcing = NotesLocalDataSource(coreDataManager: CoreDataManager.shared)

    @IBAction func addTenNotesDidTouch(_ sender: Any) {
        addNotes(count: 10)
    }
    
    @IBAction func refreshDidTouch(_ sender: Any) {
        getAllNotes()
    }
    
    @IBAction func deleteAllNotesDidTouch(_ sender: Any) {
        deleteAllNotes()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    func addNotes(count: Int) {
        Task {
            do {
                for i in 0..<count {
                    let nowMillis = Int64(Date().timeIntervalSince1970) * 1000
                    let note: Note = .init(title: "Title #\(i)", content: "Description #\(i)", createdAtMillis: nowMillis, updatedAtMillis: nowMillis)
                    _ = try dataSource.insertNote(note: note)
                }
                await MainActor.run { showAlert("\(count) notes added!") }
            } catch(let error) {
                await MainActor.run { showAlert(error.localizedDescription) }
            }
        }
    }
    
    func getAllNotes() {
        Task {
            do {
                let notes = try dataSource.getAllNotes()
                await MainActor.run {
                    notes.forEach { note in
                        print("Title \(note.title) with content \(note.content ?? "empty")")
                        print("Created at \(note.createdAtMillis) ms")
                    }
                }
            } catch(let error) {
                await MainActor.run { showAlert(error.localizedDescription) }
            }
        }
    }
    
    func deleteAllNotes() {
        
    }
    
    private func showAlert(_ message: String) {
        print(message)
    }
}

