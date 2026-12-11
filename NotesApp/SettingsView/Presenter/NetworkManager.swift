//
//  NetworkManager.swift
//  NotesApp
//
//  Created by Дима Люфт on 07.12.2026.
//

import Foundation
import UIKit

protocol URLOpenerProtocol: AnyObject {
    func open(_ url: String)
}

final class URLOpener: URLOpenerProtocol {
    func open(_ url: String) {
        guard let urlMailDeveloper = URL(string: url ) else {return}
        guard UIApplication.shared.canOpenURL(urlMailDeveloper) else { return }
        
    }
    
    
    
}
