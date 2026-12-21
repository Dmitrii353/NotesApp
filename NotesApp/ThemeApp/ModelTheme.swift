//
//  ModelTheme.swift
//  NotesApp
//
//  Created by Дима Люфт on 11.12.2026.
//

import UIKit

enum ModelThemeApp: Int, CaseIterable {
    case system
    case light
    case dark
    
    var title: String {
        switch self {
        case .system:
           return "Системная"
        case .light:
           return "Светлая"
        case .dark:
           return "Тёмная"
        }
    }
    
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system:
            return .unspecified
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}
