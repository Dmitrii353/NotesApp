//
//  NetworkManager.swift
//  NotesApp
//
//  Created by Дима Люфт on 07.12.2026.
//

import Foundation
import UIKit

protocol URLOpenerProtocol: AnyObject {
    func open(_ url: String) -> Bool
}

final class URLOpener: URLOpenerProtocol {
    func open(_ url: String) -> Bool {
        guard let urlMailDeveloper = URL(string: url ) else {return false}
        guard UIApplication.shared.canOpenURL(urlMailDeveloper) else { return false}
        UIApplication.shared.open(urlMailDeveloper)
        return true
    }
    
    
    
}
