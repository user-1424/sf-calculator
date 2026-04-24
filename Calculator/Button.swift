//
//  Button.swift
//  Calculator
//
//  Created by Сергей Яковлев on 21.08.2025.
//

import UIKit
import AudioToolbox

extension UIButton.Configuration {
    
    var titleFont: UIFont {
        get {
            let attributedString = NSAttributedString(attributedTitle!)
            let attributes = attributedString.attributes(at: 0, effectiveRange: nil)
            return attributes[.font]! as! UIFont
        }
        set {
            var attributedString = NSAttributedString(attributedTitle!)
            var attributes = attributedString.attributes(at: 0, effectiveRange: nil)
            attributes[.font] = newValue
            attributedString = NSAttributedString(string: attributedString.string, attributes: attributes)
            attributedTitle = AttributedString(attributedString)
        }
    }
    
    mutating func setTitlePreservingStartingAttributes(_ title: String) {
        var attributedString = NSAttributedString(attributedTitle!)
        let attributes = attributedString.attributes(at: 0, effectiveRange: nil)
        attributedString = NSAttributedString(string: title, attributes: attributes)
        attributedTitle = AttributedString(attributedString)
    }
    
}

fileprivate let designToDesignName: [UIFontDescriptor.SystemDesign: String] = [
    .default: "Default",
    .rounded: "Rounded",
    .monospaced: "Monospaced",
    .serif: "Serif"
]

fileprivate let designNameToDesign: [String: UIFontDescriptor.SystemDesign] = [
    "Default": .default,
    "Rounded": .rounded,
    "Monospaced": .monospaced,
    "Serif": .serif
]

class Button : UIButton {
    
    private var _fontDesign: UIFontDescriptor.SystemDesign = .default
    @IBInspectable var fontDesign: String {
        get { designToDesignName[_fontDesign]! }
        set {
            _fontDesign = designNameToDesign[newValue] ?? .default
            setNeedsUpdateConfiguration()
        }
    }
    
    private var heightRegularFontSize: Double = 12
    
    private var heightCompactFontSize: Double = 12
    @IBInspectable var hcFontSize: Double {
        get { heightCompactFontSize }
        set {
            heightCompactFontSize = newValue
            setNeedsUpdateConfiguration()
        }
    }
    
    private var heightRegularContentInsetBottom: Double = 7
    
    private var heightCompactContentInsetBottom: Double = 7
    @IBInspectable var hcBottomInset: Double {
        get { heightCompactContentInsetBottom }
        set {
            heightCompactContentInsetBottom = newValue
            setNeedsUpdateConfiguration()
        }
    }

    private var deFactoHighlighted: Bool = false
    
    private var highlightBackgroundColor: UIColor = .white
    @IBInspectable var hlBackground: UIColor {
        get { highlightBackgroundColor }
        set { highlightBackgroundColor = newValue }
    }
    
    private var highlightFadeDuration: Double = 0
    @IBInspectable var hlFadeDuration: Double {
        get { highlightFadeDuration }
        set { highlightFadeDuration = newValue }
    }
    
    private var playsKeyboardClickSound: Bool = false
    @IBInspectable var keyboardClick: Bool {
        get { playsKeyboardClickSound }
        set { playsKeyboardClickSound = newValue }
    }
        
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        
        var configuration = self.configuration!
        
        heightRegularFontSize = configuration.titleFont.pointSize
        heightRegularContentInsetBottom = configuration.contentInsets.bottom
        
        configuration.background.backgroundColorTransformer = UIConfigurationColorTransformer { color in
            if (self.isHighlighted || self.deFactoHighlighted) {
                self.deFactoHighlighted = true
                return self.highlightBackgroundColor
            } else {
                return configuration.baseBackgroundColor ?? self.tintColor
            }
        }

        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { container in
            container.merging(AttributeContainer([
                .foregroundColor: configuration.baseForegroundColor ?? .white
            ]))
        }

        self.configuration = configuration
    }
    
    override func updateConfiguration() {
        super.updateConfiguration()
        
        var configuration = self.configuration!

        var fontDescriptor = configuration.titleFont.fontDescriptor
        fontDescriptor = fontDescriptor.withDesign(self._fontDesign)!
        var fontSize: Double = 12
        if traitCollection.verticalSizeClass == .compact { fontSize = heightCompactFontSize }
        if traitCollection.verticalSizeClass == .regular { fontSize = heightRegularFontSize }
        configuration.titleFont = UIFont(descriptor: fontDescriptor, size: fontSize)
        
        var contentInsetBottom: Double = 7
        if traitCollection.verticalSizeClass == .compact { contentInsetBottom = heightCompactContentInsetBottom }
        if traitCollection.verticalSizeClass == .regular { contentInsetBottom = heightRegularContentInsetBottom }
        configuration.contentInsets.bottom = contentInsetBottom
        
        UIView.transition(with: self, duration: 0, animations: {}, completion: { _ in
            if (!self.isHighlighted && self.deFactoHighlighted) {
                UIView.transition(with: self, duration: self.highlightFadeDuration, animations: {
                    let layer = self.subviews[0].layer.sublayers![0]
                    let color = configuration.baseBackgroundColor ?? self.tintColor
                    layer.backgroundColor = color?.cgColor
                }, completion: { _ in
                    self.deFactoHighlighted = false
                })
            }
        })
        
        self.configuration = configuration
    }
    
    override func sendAction(_ action: Selector, to sender: Any?, for event: UIEvent?) {
        if playsKeyboardClickSound { AudioServicesPlaySystemSound(1104) }
        super.sendAction(action, to: sender, for: event)
    }
    
}
