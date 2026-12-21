//
//  MainTaskPresenter.swift
//  NotesApp
//
//  Created by Дима Люфт on 18.07.2026.
//

import Foundation

protocol MainTaskPresenterProtocol: AnyObject  {
    var tasks : [Tasks] { get }
    func updateCollectionCoreManager()
    func createNewTaskCoreManager(_ category: String)
    func deleteTask(with id: String, category: String)
    func generatingMotivationPhrases() -> String
    func countOfCompletedTasks() -> String
    func countProgressAllNotes() -> Float
    var notes: [Note] { get }
    func updateToggleNote(with id: String,isCompleted: Bool)
}

class MainTaskPresenter: MainTaskPresenterProtocol {
    weak var view: TaskViewProtocol?
    var tasks : [Tasks] = []
    var notes: [Note] = []
    private let coreManager = CoreManager.shared
    init(view: TaskViewProtocol?) {
        self.view = view
    }
    
    func createNewTaskCoreManager(_ category: String) {
        coreManager.createTask(name: category)
        coreManager.saveContext()
        updateCollectionCoreManager()
        view?.createNewTask("Категория \(category) создана")
    }
    
    func deleteTask(with id: String, category: String) {
        if let taskToDelete = tasks.first(where: {$0.id == id }) {
            coreManager.deleteTask(task: taskToDelete)
        }
        updateCollectionCoreManager()
        view?.deleteTaskCategory(category: "Категория \(category) удалена")
    }
    
    func updateCollectionCoreManager() {
        coreManager.getFolder()
        self.tasks = coreManager.tasks
        updateUpcomingNotes()
        view?.reloadData()
    }
    
    func updateToggleNote(with id: String,isCompleted: Bool) {
        guard let note = notes.first(where: {$0.id == id}) else { return }
        note.execution.toggle()
        coreManager.saveContext()
        if note.execution {
            NotificationService.shared.cancel(noteId: id)
        }
        updateUpcomingNotes()
        view?.reloadData()
    }
    
    func generatingMotivationPhrases() -> String {
        return TaskModel.mockPhrases().randomElement()?.phrases.description ?? "Ты все сможешь"
    }
    
    func countProgressAllNotes() -> Float {
        let countNotes = tasks.flatMap { task -> [Note] in
            (task.notes?.allObjects as? [Note]) ?? []
        }
        guard !countNotes.isEmpty else { return 0 }
        let completedCount = countNotes.filter {$0.execution}.count
        return  Float(completedCount) / Float(countNotes.count)
    }
    
    func countOfCompletedTasks() -> String {
        let allNotes = tasks.flatMap { task -> [Note] in
            (task.notes?.allObjects as? [Note]) ?? []
        }
        guard !allNotes.isEmpty else { return "Нет задач"}
        let completed = allNotes.filter {$0.execution}.count
        return "\(completed) из \(allNotes.count)"
    }
    
    func updateUpcomingNotes() {
        let allNotes = tasks.flatMap { task -> [Note] in
            (task.notes?.allObjects as? [Note]) ?? []
        }
        notes = allNotes.filter{ note in
            guard let name = note.name else { return false}
            return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        .filter{!$0.execution}
        .sorted {($0.dueDate ?? Date.distantPast) > ($1.dueDate ?? Date.distantPast)}
        .prefix(5)
        .map{$0}
    }
}

