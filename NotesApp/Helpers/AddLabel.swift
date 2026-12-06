//
//  AddLabel.swift
//  m3#8
//
//  Created by Дима Люфт on 16.10.2024.
//

import UIKit

protocol SetupLabel:UILabel {
    var fontText: CGFloat {get}
    var fontW: UIFont.Weight {get}
    var colorText: UIColor {get}
}

class AddLabel: UILabel, SetupLabel {
    var fontText: CGFloat
    var fontW: UIFont.Weight
    var colorText: UIColor
    var textAlignmentLabel: NSTextAlignment
    
    init(fontText: CGFloat,fontW: UIFont.Weight,colorText: UIColor = .black, textAlignmentLabel: NSTextAlignment = .justified){
        self.fontText = fontText
        self.fontW = fontW
        self.colorText = colorText
        self.textAlignmentLabel = textAlignmentLabel

        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        textColor = colorText
        font = .systemFont(ofSize: fontText, weight: fontW)
        textAlignment = textAlignmentLabel
        numberOfLines = 0
        
    }
    
    
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}


final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)
    
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + insets.left + insets.right,
            height: size.height + insets.top + insets.bottom
        )
    }
}

final class MakeLabel: UILabel {
    var textLabel: String
    var sizeText: CGFloat
    var fontW: UIFont.Weight
    var color: UIColor
    
    init(textLabel: String, sizeText: CGFloat, fontW: UIFont.Weight, color: UIColor) {
        self.textLabel = textLabel
        self.sizeText = sizeText
        self.fontW = fontW
        self.color = color
        
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        text = textLabel
        font = .systemFont(ofSize: sizeText, weight: fontW)
        textColor = color
    }
    
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

