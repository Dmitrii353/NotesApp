//
//  OneNotePresenter.swift
//  NotesApp
//
//  Created by Дима Люфт on 25.11.2026.
//

import Foundation

protocol OneNotePresenterProtocol: AnyObject {
    func updateNotes()
    var currentNotes: Note? {get}
    func editNoteTapped()
    func markCompletedTapped()
}

final class OneNotePresenter: OneNotePresenterProtocol {
    private var coreManager = CoreManager.shared
    weak var view: OneNoteViewProtocol?
   private(set) var currentNotes: Note?
    var onEdit: ((Note) -> Void)?
    init(view: OneNoteViewProtocol?, currentNotes: Note?) {
        self.view = view
        self.currentNotes = currentNotes
    }
    
    func updateNotes() {
        if let id = currentNotes?.id {
            currentNotes = coreManager.note(withId: id)
        }
        view?.configurate()
    }
    
    func editNoteTapped() {
        guard let note = currentNotes else { return }
        onEdit?(note)
    }
    
    func markCompletedTapped() {
        guard let notes = currentNotes else { return }
        notes.execution.toggle()
        coreManager.saveContext()
        if let id = notes.id {
            NotificationService.shared.cancel(noteId: id)
        }
        coreManager.getFolder()
        view?.configurate()
    }
}
