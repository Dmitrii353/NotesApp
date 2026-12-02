//
//  NoteFormMode.swift
//  NotesApp
//
//  Created by Дима Люфт on 29.11.2026.
//

import Foundation

enum NoteFormMode {
    case create (task: Tasks)
    case edit (note: Note)
}
