//
//  SettingsView.swift
//  NotesApp
//
//  Created by Дима Люфт on 21.10.2026.
//

import UIKit

protocol SettingsViewProtocol: AnyObject {
    func showAlert(title: String, message: String, confirmTitle: String, isDestructive: Bool, onConfirm: @escaping () -> Void)
    func updateNotifications(isOn: Bool, subTitle: String)
    func showMessage(title: String, message: String)
    func updateTheme(_ theme: ModelThemeApp)
}

final class SettingsView: UIViewController, SettingsViewProtocol {
    
    var presenter: SettingsPresenterProtocol!
    
    private lazy var scrollView: UIScrollView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.alwaysBounceVertical = true
        $0.showsVerticalScrollIndicator = false
        return $0
    }(UIScrollView())
    
    private lazy var contentStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.spacing = 14
        return $0
    }(UIStackView())
    
    // Notification card
    private lazy var notificationCard = SettingsUIView.makeCard()
    private lazy var notificationIcon = SettingsUIView.makeIcon(systemName: "bell.fill", background: UIColor.systemIndigo.withAlphaComponent(0.15), tintColor: .systemIndigo)
    private lazy var notificationSectionLabel: UILabel = MakeLabel(textLabel: "Уведомления", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var notificationTitle: UILabel = MakeLabel(textLabel: "Уведомления", sizeText: 16, fontW: .semibold, color: .colorLabel)
    private lazy var notificationSubTitle: UILabel = MakeLabel(textLabel: "-", sizeText: 13, fontW: .medium, color: .secondaryLabel)
    private lazy var notificationSwitch: UISwitch = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.onTintColor = .colorButton
        $0.addTarget(self, action: #selector(notificationsChanged), for: .valueChanged)
        return $0
    }(UISwitch())
    
    private lazy var notifTextStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.spacing = 2
        $0.addArrangesViews(notificationTitle,notificationSubTitle)
        return $0
    }(UIStackView())
    
    private lazy var notifRow: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .horizontal
        $0.spacing = 12
        $0.alignment = .center
        $0.addArrangesViews(notificationIcon, notifTextStack, notificationSwitch)
        return $0
    }(UIStackView())
    
    
    //ThemeApp
    
    private lazy var themeCard = SettingsUIView.makeCard()
    private lazy var themeLabel: UILabel = MakeLabel(textLabel: "Тема приложения", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var themeControl: UISegmentedControl = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.selectedSegmentIndex = ThemeManager.shared.current.rawValue
        $0.selectedSegmentTintColor = .colorButton
        $0.layer.masksToBounds = false
        $0.tintColor = .systemGroupedBackground
        $0.layer.shadowColor = UIColor.black.cgColor
        $0.layer.shadowOffset = CGSize(width: 0, height: 1)
        $0.layer.shadowOpacity = 0.12
        $0.layer.shadowRadius = 4
        $0.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
        return $0
    }(UISegmentedControl(items: ModelThemeApp.allCases.map(\.title)))
    
    @objc private func themeChanged() {
        let index = themeControl.selectedSegmentIndex
        print("theme index: \(index)")
        guard let theme = ModelThemeApp(rawValue: index) else { return }
        presenter.themeSelected(theme: theme)
    }
    
    func updateTheme(_ theme: ModelThemeApp) {
        themeControl.selectedSegmentIndex = theme.rawValue
    }
    //Data card
    private lazy var dataCard = SettingsUIView.makeCard()
    private lazy var dataSectionLabel: UILabel = MakeLabel(textLabel: "Данные", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var clearCompletedRow = SettingsUIView.makeActionRow(icon: "checkmark.circle",
                                                       iconBackground: UIColor.systemGreen.withAlphaComponent(0.15),
                                                       iconTint: .systemGreen,
                                                       title: "Очистить выполненные",
                                                       action: #selector(deleteCompletedNotesTapped))
    private lazy var deleteAllRow = SettingsUIView.makeActionRow(icon: "trash",
                                                  iconBackground: UIColor.systemRed.withAlphaComponent(0.15),
                                                  iconTint: .systemRed,
                                                  title: "Удалить все данные",
                                                  action: #selector(deleteAllTapped))
    
    private lazy var dataStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.spacing = 0
        $0.addArrangesViews(clearCompletedRow,SettingsUIView.makeSeparator(),deleteAllRow)
        return $0
    }(UIStackView())
    
    
    //About card
    private lazy var aboutCard = SettingsUIView.makeCard()
    private lazy var infoRow = SettingsUIView.makeInfoRow(title: "Версия", value: appVersion)
    private lazy var aboutSectionLabel: UILabel = MakeLabel(textLabel: "О приложении", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var mailRow = SettingsUIView.makeActionRow(icon: "envelope.fill", iconBackground: UIColor.systemBlue.withAlphaComponent(0.15), iconTint: .systemBlue, title: "Cообщить о проблеме", action: #selector(sendMessageDeveloper))
    private lazy var aboutStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.addArrangesViews(infoRow,SettingsUIView.makeSeparator(),mailRow)
        return $0
    }(UIStackView())
    
    //Версия приложения
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let bundle = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version).\(bundle)"
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presenter.updateNotification()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .colorBackgroundView
        title = "Настройки"
        navigationController?.navigationBar.prefersLargeTitles = true
        setupElements()
        setupConstraints()
    }
    
    private func setupElements() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        notificationCard.addSubview(notifRow)
        dataCard.addSubview(dataStack)
        SettingsUIView.pin(child: dataStack, parent: dataCard)
        aboutCard.addSubview(aboutStack)
        themeCard.addSubview(themeControl)
        SettingsUIView.pin(child: themeControl, parent: themeCard)
        SettingsUIView.pin(child: aboutStack, parent: aboutCard)
        contentStack.addArrangesViews(notificationSectionLabel,notificationCard,dataSectionLabel,dataCard,aboutSectionLabel,aboutCard,themeLabel,themeCard)
    }
    
    func showContactsOptions() {
        let alert = UIAlertController(title: "Сообщить о проблеме", message: "Выберите удобный способ", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Telegram", style: .default) { [weak self] _ in
            self?.presenter.didChooseTelegram()
        })
        
        alert.addAction(UIAlertAction(title: "Эл.почта", style: .default) { [weak self] _ in
            self? .presenter.didChooseEmail()
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .destructive))
        
        present(alert, animated: true)
    }
    
    @objc func notificationsChanged() {
        presenter.notificationsToggled(isOn: notificationSwitch.isOn)
    }
    
    @objc func deleteCompletedNotesTapped() {
        presenter.clearCompletedTapped()
    }
    
    @objc func deleteAllTapped() {
        presenter.deleteAllTapped()
    }
    
    @objc func sendMessageDeveloper() {
         showContactsOptions()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 8),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40),
            
            notifRow.topAnchor.constraint(equalTo: notificationCard.topAnchor, constant: 14),
            notifRow.leadingAnchor.constraint(equalTo: notificationCard.leadingAnchor, constant: 14),
            notifRow.trailingAnchor.constraint(equalTo: notificationCard.trailingAnchor, constant: -14),
            notifRow.bottomAnchor.constraint(equalTo: notificationCard.bottomAnchor, constant: -14),
            
        ])
    }
    
    
    func showAlert(title: String, message: String, confirmTitle: String, isDestructive: Bool, onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: isDestructive ? .destructive: .default) { _ in
            onConfirm()
        })
        present(alert, animated: true)
    }
    
    func updateNotifications(isOn: Bool, subTitle: String) {
        notificationSwitch.isOn = isOn
        notificationTitle.text = subTitle
    }
    
    func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Ок", style: .default))
        present(alert, animated: true)
    }
}
