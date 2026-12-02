//
//  AddNotePresenter.swift
//  NotesApp
//
//  Created by Дима Люфт on 18.07.2026.
//

import Foundation

protocol AddNotePresenterProtocol: AnyObject {
    var mode: NoteFormMode { get }
    func saveTapped(title: String, details: String, dueDate: Date?)
    func viewDidload()
}

final class AddNotePresenter: AddNotePresenterProtocol{
    
    weak var view: AddNoteViewProtocol?
    private var coreManager = CoreManager.shared
    let mode: NoteFormMode
    init(view: AddNoteViewProtocol?, mode: NoteFormMode) {
        self.view = view
        self.mode = mode
    }

    func saveTapped(title: String, details: String, dueDate: Date?) {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !name.isEmpty else {
            view?.alertError(title: "Ошибка", message: "Введите название ")
            return
        }
        guard !details.isEmpty else {
            view?.alertError(title: "Ошибка", message: "Добавьте описание")
            return
        }
        
        let priority = view?.selectedPriority ?? .medium
        
        switch mode {
        case .create(let task):
            coreManager.createNote(task: task,
                                   name: name,
                                   details: details,
                                   priority: priority,
                                   dueDate: dueDate)
        case .edit(let note):
            coreManager.updateNote(note,
                                   name: name,
                                   details: details,
                                   priority: priority,
                                   dueDate: dueDate)
        }
        view?.close()
    }
    
    func viewDidload() {
        switch mode {
        case .create:
            view?.setScreenTitle(title: "Новая заметка")
            view?.setSaveButtonTitle(buttonTitle: "Сохранить")
        case .edit(note: let note):
            view?.setScreenTitle(title: "Редактирование")
            view?.setSaveButtonTitle(buttonTitle: "Сохранить")
            view?.fill(title: note.name ?? "",
                       details: note.details ?? "",
                       priority: NotePriority.from(note.priority),
                       date: note.dueDate)
        }
    }
}
