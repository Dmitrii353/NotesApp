//
//  File.swift
//  m3#8
//
//  Created by Дима Люфт on 16.10.2024.
//

import UIKit

extension UIView {
    func addSubViews(_ views: UIView...) {
        views.forEach {
            self.addSubview($0)
        }
    }
}

enum SettingsUIView {
    
    static func makeCard() -> UIView {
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
    
    static func makeIcon(systemName: String, background: UIColor, tintColor: UIColor) -> UIView {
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
    
    static func makeSeparator() -> UIView {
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
    
    static func makeActionRow(icon: String, iconBackground: UIColor, iconTint: UIColor, title: String, action: Selector) -> UIView {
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
    
    static func makeInfoRow(title: String, value: String) -> UIView {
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
    
    static func pin(child: UIView, parent: UIView) {
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ])
    }
}
