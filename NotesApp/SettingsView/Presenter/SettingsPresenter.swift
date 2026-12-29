//
//  SettingsPresenter.swift
//  NotesApp
//
//  Created by Дима Люфт on 22.10.2026.
//

import Foundation
import UserNotifications

protocol SettingsPresenterProtocol: AnyObject {
    func didChooseEmail()
    func didChooseTelegram()
    func deleteAllTapped()
    func notificationsToggled(isOn: Bool)
    func clearCompletedTapped()
    func updateNotification()
    func themeSelected(theme: ModelThemeApp)
}

final class SettingsPresenter: SettingsPresenterProtocol {
    
    weak var view: SettingsViewProtocol?
    var urlOpener: URLOpenerProtocol
    private let coreManager = CoreManager.shared
    private let telegramURL: String = "https://t.me/lyuftd"
    private let emailURL = "mailto:lyuftdimitrii@gmail.com?subject=NotesApp"
    private let defaults = UserDefaults.standard
    private let notificationsKey: String = "settings.notificationsEnabled"
    
    init(view: SettingsViewProtocol?, urlOpener: URLOpenerProtocol = URLOpener()) {
        self.view = view
        self.urlOpener = urlOpener
    }
    
    func updateNotification() {
        refreshNotificationStatus()
        view?.updateTheme(ThemeManager.shared.current)
    }
    
    func themeSelected(theme: ModelThemeApp) {
        ThemeManager.shared.current = theme
        view?.updateTheme(theme)
    }
    
    func notificationsToggled(isOn: Bool) {
        if isOn {
            NotificationService.shared.requestPermission { [weak self] granted in
                DispatchQueue.main.async {
                    self?.defaults.set(granted, forKey: self?.notificationsKey ?? "")
                    
                    if !granted {
                        self?.view?.showMessage(title: "Уведомления выключены", message: "Разрешите уведомления в Настройках → NotesApp")
                    }
                    self?.refreshNotificationStatus()
                }
            }
        } else {
            defaults.set(false, forKey: notificationsKey)
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            refreshNotificationStatus()
        }
    }
    
    private func refreshNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                let systemAllowed = settings.authorizationStatus == .authorized
                let userEnabled = self?.defaults.object(forKey: self?.notificationsKey ?? "") as? Bool ?? true
                let isOn = systemAllowed && userEnabled
                
                let subTitle: String
                switch settings.authorizationStatus {
                case .authorized: subTitle = userEnabled ? "Включены":"Выключены в приложении"
                case .denied: subTitle = "Запрещены в Настройках"
                case .notDetermined: subTitle = "Не запрашивались"
                default: subTitle = "Ограничены"
                }
                self?.view?.updateNotifications(isOn: isOn, subTitle: subTitle)
            }
        }
    }
    
    func clearCompletedTapped() {
        view?.showAlert(title: "Очистить выполненные?",
                        message: "Удалятся все заметки со статусом «Выполнено»",
                        confirmTitle: "Очистить",
                        isDestructive: true) { [weak self] in
            self?.coreManager.deleteCompletedNotes()
            self?.view?.showMessage(title: "Готово", message: "Выполенные заметки удалены.")
        }
    }
    
    func deleteAllTapped() {
        view?.showAlert(title: "Удалить все данные?",
                        message: "Категории и заметки будут удалены без возможности восстановления.",
                        confirmTitle: "Удалить",
                        isDestructive: true) { [weak self] in
            self?.coreManager.deleteAllData()
            self?.view?.showMessage(title: "Готово", message: "Все данные удалены.")
        }
    }
    
    func didChooseEmail() {
        if !urlOpener.open(emailURL) {
            view?.showMessage(title: "Почта", message: "Иногда почта бывает недоступна к открытию, напишите \nНапишите: lyuftdimitrii@gmail.com")
        }
    }
    
    func didChooseTelegram() {
        if !urlOpener.open(telegramURL) {
            view?.showMessage(title: "Telegram", message: "Не удалось открыть ссылку \nНапишие @lyuftd")
        }
    }
}
