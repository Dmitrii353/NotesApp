//
//  SettingsPresenter.swift
//  NotesApp
//
//  Created by Дима Люфт on 22.10.2026.
//

import Foundation
import UIKit
protocol SettingsPresenterProtocol: AnyObject {
    func sendMessageToDeveloper()
}

final class SettingsPresenter: SettingsPresenterProtocol {
    
    weak var view: SettingsViewProtocol?
    var URLOpener: URLOpenerProtocol!
    init(view: SettingsViewProtocol?) {
        self.view = view
    }
    
    func sendMessageToDeveloper() {
        URLOpener.open("mailto:lyuftdimitrii@gmail.com?subject=NotesApp")
    }
    
}
