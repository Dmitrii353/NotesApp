//
//  SettingsView.swift
//  NotesApp
//
//  Created by Дима Люфт on 21.10.2026.
//

import UIKit

protocol SettingsViewProtocol: AnyObject {
    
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
    private lazy var notificationCard = makeCard()
    private lazy var notificationIcon = makeIcon(systemName: "bell.fill", background: UIColor.systemIndigo.withAlphaComponent(0.15), tintColor: .systemIndigo)
    private lazy var notificationSectionLabel: UILabel = MakeLabel(textLabel: "Уведомления", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var notificationTitle: UILabel = MakeLabel(textLabel: "Уведомления", sizeText: 16, fontW: .semibold, color: .black)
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
    
    //Data card
    private lazy var dataCard = makeCard()
    private lazy var dataSectionLabel: UILabel = MakeLabel(textLabel: "Данные", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var clearCompletedRow = makeActionRow(icon: "checkmark.circle",
                                                       iconBackground: UIColor.systemGreen.withAlphaComponent(0.15),
                                                       iconTint: .systemGreen,
                                                       title: "Очистить выполненные",
                                                       action: #selector(notificationsChanged))
    private lazy var deleteAllRow = makeActionRow(icon: "trash",
                                                  iconBackground: UIColor.systemRed.withAlphaComponent(0.15),
                                                  iconTint: .systemRed,
                                                  title: "Удалить все данные",
                                                  action: #selector(notificationsChanged))
    
    private lazy var dataStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.spacing = 0
        $0.addArrangesViews(clearCompletedRow,makeSeparator(),deleteAllRow)
        return $0
    }(UIStackView())
    
    
    //About card
    private lazy var aboutCard = makeCard()
    private lazy var infoRow = makeInfoRow(title: "Версия", value: appVersion)
    private lazy var aboutSectionLabel: UILabel = MakeLabel(textLabel: "О приложении", sizeText: 13, fontW: .semibold, color: .secondaryLabel)
    private lazy var mailRow = makeActionRow(icon: "envelope.fill", iconBackground: UIColor.systemBlue.withAlphaComponent(0.15), iconTint: .systemBlue, title: "Написать разработчику", action: #selector(sendMessageDeveloper))
    private lazy var aboutStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.axis = .vertical
        $0.addArrangesViews(infoRow,makeSeparator(),mailRow)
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
        pin(child: dataStack, parent: dataCard)
        aboutCard.addSubview(aboutStack)
        pin(child: aboutStack, parent: aboutCard)
        contentStack.addArrangesViews(notificationSectionLabel,notificationCard,dataSectionLabel,dataCard,aboutSectionLabel,aboutCard)
    }
    
    @objc func notificationsChanged() {
        
    }
    
    @objc func sendMessageDeveloper() {
        presenter.sendMessageToDeveloper()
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
    
    
    
    private func makeCard() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.masksToBounds = false
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 8
        view.layer.cornerRadius = 18
        return view
    }
    
    private func makeIcon(systemName: String, background: UIColor, tintColor: UIColor) -> UIView {
        let container = UIView()
        container.backgroundColor = background
        container.translatesAutoresizingMaskIntoConstraints = false
        container.layer.cornerRadius = 18
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 36),
            container.widthAnchor.constraint(equalToConstant: 36)
        ])
        
        let image = UIImageView(image: UIImage(systemName: systemName))
        image.translatesAutoresizingMaskIntoConstraints = false
        image.tintColor = tintColor
        image.contentMode = .scaleAspectFit
        container.addSubview(image)
        NSLayoutConstraint.activate([
            image.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            image.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            image.widthAnchor.constraint(equalToConstant: 18),
            image.heightAnchor.constraint(equalToConstant: 18)
        ])
        return container
    }
    
    private func makeSeparator() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.separator.withAlphaComponent(0.4)
        view.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale).isActive = true
        let wrapper = UIView()
        wrapper.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: wrapper.topAnchor),
            view.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 62),
            view.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),
            wrapper.heightAnchor.constraint(equalToConstant: 1)
        ])
        return wrapper
    }
    
    private func makeActionRow(icon: String, iconBackground: UIColor, iconTint: UIColor, title: String, action: Selector) -> UIView {
        let row = UIButton(type: .system)
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addTarget(self, action: action, for: .touchUpInside)
        
        let iconView = makeIcon(systemName: icon, background: iconBackground, tintColor: iconTint)
        let titleLabel: UILabel = MakeLabel(textLabel: title, sizeText: 16, fontW: .semibold, color: .secondaryLabel)
        
        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.translatesAutoresizingMaskIntoConstraints = false
        chevron.tintColor = .tertiaryLabel
        chevron.contentMode = .scaleAspectFit
        
        row.addSubViews(iconView, titleLabel, chevron)
        
        NSLayoutConstraint.activate([
            row.heightAnchor.constraint(equalToConstant: 56),
            
            iconView.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14),
            iconView.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            
            chevron.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            chevron.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 12)
        ])
        return row
    }
    
    private func makeInfoRow(title: String, value: String) -> UIView {
        let row = UIView()
        row.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel: UILabel = MakeLabel(textLabel: title, sizeText: 16, fontW: .semibold, color: .label)
        let valueLabel: UILabel = MakeLabel(textLabel: value, sizeText: 15, fontW: .medium, color: .secondaryLabel)
        
        row.addSubViews(titleLabel,valueLabel)
        
        NSLayoutConstraint.activate([
            row.heightAnchor.constraint(equalToConstant: 52),
            titleLabel.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            
            valueLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            valueLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16)
        ])
        
        return row
    }
    
    private func pin(child: UIView, parent: UIView) {
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ])
    }
    
}
