//
//  OneNoteView.swift
//  m3#8
//
//  Created by Дима Люфт on 25.10.2024.
//

import UIKit

protocol OneNoteViewProtocol: AnyObject {
    func configurate()
}


final class OneNoteView: UIViewController,OneNoteViewProtocol {
    
    var presenter: OneNotePresenterProtocol!
    
    private lazy var scrollView: UIScrollView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.showsVerticalScrollIndicator = false
        $0.alwaysBounceVertical = true
        return $0
    }(UIScrollView())
    
    private lazy var contentView: UIView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        return $0
    }(UIView())
    
    private lazy var titleNote: UILabel = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.numberOfLines = 0
        $0.textColor = .black
        $0.adjustsFontForContentSizeCategory = true
        $0.font = .preferredFont(forTextStyle: .title2)
        return $0
    }(UILabel())
    
    
    private lazy var categoryLabel: PaddingLabel = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .systemFont(ofSize: 12, weight: .medium)
        $0.textAlignment = .center
        $0.numberOfLines = 1
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 12
        return $0
    }(PaddingLabel())
    
    private lazy var priorityLabel: PaddingLabel = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .systemFont(ofSize: 12, weight: .medium)
        $0.numberOfLines = 1
        $0.textAlignment = .center
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 12
        return $0
    }(PaddingLabel())
    
    private lazy var dateLabel: UILabel = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.numberOfLines = 1
        $0.textColor = .colorDescriptionLabel
        $0.textAlignment = .center
        $0.font = .systemFont(ofSize: 12, weight: .medium)
        return $0
    }(UILabel())
    
    private lazy var descriptionNoteStack: UIStackView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.distribution = .fill
        $0.axis = .horizontal
        $0.spacing = 20
        $0.alignment = .center
        return $0
    }(UIStackView())
    
    private lazy var descriptionCard: UIView = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.backgroundColor = .white
        $0.layer.masksToBounds = false
        $0.layer.cornerRadius = 20
        $0.layer.shadowColor = UIColor.black.cgColor
        $0.layer.shadowOffset = CGSize(width: 0, height: 2)
        $0.layer.shadowOpacity = 0.12
        $0.layer.shadowRadius = 8
        return $0
    }(UIView())
    
    private lazy var detailsNote: UILabel = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.textColor = .secondaryLabel
        $0.font = .systemFont(ofSize: 16, weight: .regular)
        $0.numberOfLines = 0
        $0.adjustsFontForContentSizeCategory = true
        
        return $0
    }(UILabel())
    private lazy var updateButton: UIButton = {
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.backgroundColor = .colorButton
        let appConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        $0.setImage(UIImage(systemName: "checkmark.circle.fill",withConfiguration: appConfig), for: .normal)
        $0.tintColor = .white
        $0.layer.cornerRadius = 15
        $0.layer.masksToBounds = false
        $0.layer.shadowColor = UIColor.black.cgColor
        $0.layer.shadowOffset = CGSize(width: 0, height: 2)
        $0.layer.shadowOpacity = 0.12
        $0.addTarget(self, action: #selector(markCompletedNote), for: .touchUpInside)
        $0.layer.shadowRadius = 8
        return $0
    }(UIButton())
    
    @objc func markCompletedNote() {
        print("button tapped")
        presenter.markCompletedTapped()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presenter.updateNotes()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .colorBackgroundView
        setupElements()
        navigationItem.largeTitleDisplayMode = .never
        let editingButton = UIBarButtonItem(title: "Изменить", style: .plain, target: self, action: #selector(updateNote))
        editingButton.tintColor = .colorButton
        navigationItem.rightBarButtonItem = editingButton
    }
    
    @objc func updateNote() {
        presenter.editNoteTapped()
    }
    
    private func setupElements() {
        view.addSubview(scrollView)
        view.addSubview(updateButton)
        scrollView.addSubview(contentView)
        contentView.addSubViews(titleNote,descriptionNoteStack,descriptionCard)
        descriptionNoteStack.addArrangesViews(categoryLabel,priorityLabel,dateLabel)
        descriptionCard.addSubview(detailsNote)
        setupConstraints()
        configurate()
    }
    
    
    
    func configurate() {
        guard let note = presenter.currentNotes else { return }
        let priority = NotePriority.from(note.priority)
        let category = note.tasks?.name ?? ""
        titleNote.text = note.name
        detailsNote.text = note.details
        categoryLabel.text = category
        categoryLabel.textColor = CategoryTask.colorIcon(for: category)
        categoryLabel.backgroundColor = CategoryTask.color(for: category)
        priorityLabel.textColor = priority.color
        priorityLabel.text = priority.title
        
        if note.execution {
            updateButton.setTitle(" Отменить выполнение", for: .normal)
        } else {
            updateButton.setTitle(" Отметить выполненной", for: .normal)
        }

        if let due = note.dueDate {
            dateLabel.text = due.formatForNoteCell()
        } else {
            dateLabel.text = "Без срока"
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            titleNote.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleNote.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleNote.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            descriptionNoteStack.topAnchor.constraint(equalTo: titleNote.bottomAnchor, constant: 12),
            descriptionNoteStack.leadingAnchor.constraint(equalTo: titleNote.leadingAnchor),
            descriptionNoteStack.trailingAnchor.constraint(lessThanOrEqualTo: titleNote.trailingAnchor),

            descriptionCard.topAnchor.constraint(equalTo: descriptionNoteStack.bottomAnchor, constant: 40),
            descriptionCard.leadingAnchor.constraint(equalTo: titleNote.leadingAnchor),
            descriptionCard.trailingAnchor.constraint(equalTo: titleNote.trailingAnchor),
            descriptionCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),

            detailsNote.topAnchor.constraint(equalTo: descriptionCard.topAnchor, constant: 16),
            detailsNote.leadingAnchor.constraint(equalTo: descriptionCard.leadingAnchor, constant: 16),
            detailsNote.trailingAnchor.constraint(equalTo: descriptionCard.trailingAnchor, constant: -16),
            detailsNote.bottomAnchor.constraint(equalTo: descriptionCard.bottomAnchor, constant: -16),

            
            updateButton.leadingAnchor.constraint(equalTo: titleNote.leadingAnchor),
            updateButton.trailingAnchor.constraint(equalTo: titleNote.trailingAnchor),
            updateButton.heightAnchor.constraint(equalToConstant: 60),
            updateButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -40)
            
            
        ])
    }
}
