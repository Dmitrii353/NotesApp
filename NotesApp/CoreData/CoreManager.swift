//
//  CoreManager.swift
//  m3#8
//
//  Created by Дима Люфт on 16.10.2024.
//

import Foundation
import CoreData

class CoreManager {
    var tasks: [Tasks] = []
    static let shared = CoreManager()
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "CoreData")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
   
    
    // createTask
    func createTask( name: String) {
        let task = Tasks(context: persistentContainer.viewContext)
        task.date = Date()
        task.id = UUID().uuidString
        task.name = name
        saveContext()
        getFolder()
    }
    
    // getTask
    func getFolder() {
        let task = Tasks.fetchRequest()
        let result = try? persistentContainer.viewContext.fetch(task)
        self.tasks = result ?? []
        
    }
    
    // createNote
    func createNote(task: Tasks?, name: String, details: String, priority: NotePriority = .medium, dueDate: Date? = nil) {
        guard let task else { return }
        let note = Note(context: persistentContainer.viewContext)
        note.name = name
        note.details = details
        note.id = UUID().uuidString
        note.tasks = task
        note.priority = priority.rawValue
        note.dueDate = dueDate
    
        saveContext()
        getFolder()
        
        if let dueDate, let id = note.id {
            NotificationService.shared.schedule(noteId: id, title: name, body: details, date: dueDate)
        }
    }
    
    func updateNote(_ note: Note, name: String, details: String, priority: NotePriority = .notSelected, dueDate: Date?) {
        note.name = name
        note.details = details
        note.priority = priority.rawValue
        note.dueDate = dueDate
        saveContext()
        
        if let id = note.id {
            NotificationService.shared.cancel(noteId: id)
            if let dueDate, dueDate > Date() {
                NotificationService.shared.schedule(noteId: id, title: name, body: details, date: dueDate)
            }
        }
        getFolder()
    }
    
    func note(withId: String) -> Note? {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", withId)
        request.fetchLimit = 1
        return try? persistentContainer.viewContext.fetch(request).first
    }
    
    func deleteNote(note: Note) {
        persistentContainer.viewContext.delete(note)
        saveContext()
    }
    
    func deleteTask(task: Tasks) {
        persistentContainer.viewContext.delete(task)
        saveContext()
    }
    
    func toggleCheckBox(note: Note) {
        saveContext()
        getFolder()
    }
    
    
    
    func path() -> URL {
        let url = FileManager.default.urls(for: .documentDirectory, in: .allDomainsMask).first!
        return url
    }
    
    func markNoteCompleted(id: String) {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        
        request.predicate = NSPredicate(format: "id == %@", id)
        
        guard let note = try? persistentContainer.viewContext.fetch(request).first else { return }
        note.execution = true
        saveContext()
    }
    
    func deleteCompletedNotes() {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.predicate = NSPredicate(format: "execution == YES")
        
        let notes = (try? persistentContainer.viewContext.fetch(request)) ?? []
        notes.forEach { persistentContainer.viewContext.delete($0)}
        saveContext()
        getFolder()
    }
    
    func deleteAllData() {
        let noteReq: NSFetchRequest<NSFetchRequestResult> = Note.fetchRequest()
        let taskReq: NSFetchRequest<NSFetchRequestResult> = Tasks.fetchRequest()

        let noteDelete = NSBatchDeleteRequest(fetchRequest: noteReq)
        let taskDelete = NSBatchDeleteRequest(fetchRequest: taskReq)
        
        _ = try? persistentContainer.viewContext.execute(noteDelete)
        _ = try? persistentContainer.viewContext.execute(taskDelete)
        
        getFolder()
        saveContext()

    }
}


