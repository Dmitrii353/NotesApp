//
//  ThemeManager.swift
//  NotesApp
//
//  Created by Дима Люфт on 11.12.2026.
//

import UIKit

final class ThemeManager {
    static let shared = ThemeManager()
    private let key: String = "setting.AppTheme"
    private let defaults = UserDefaults.standard
    
    var current: ModelThemeApp {
        get { ModelThemeApp(rawValue: defaults.integer(forKey: key)) ?? .system}
        set { defaults.setValue(newValue.rawValue, forKey: key)
        apply(newValue)
        }
    }
    
    func apply(_ theme: ModelThemeApp? = nil) {
        let theme = theme ?? current
        let style = theme.interfaceStyle
        
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap{$0.windows}
            .forEach{$0.overrideUserInterfaceStyle = style}
    }
}
