//
//  ViewController.swift
//  Calculator
//
//  Created by Сергей Яковлев on 16.08.2025.
//

import UIKit

extension String {
    
    func splitFromEnd(by size: Int) -> [Substring] {  // написано Google Gemini
        guard size > 0 else { return [] }
        var chunks: [Substring] = []
        var currentIndex = self.endIndex
        while currentIndex > self.startIndex {
            let endIndex = currentIndex
            let startIndex = self.index(currentIndex, offsetBy: -size, limitedBy: self.startIndex) ?? self.startIndex
            let chunk = self[startIndex..<endIndex]
            chunks.insert(chunk, at: 0)
            currentIndex = startIndex
        }
        return chunks
    }
    
}

class ViewController: UIViewController {

    var calculator = Calculator()

    @IBOutlet weak var decimalSeparatorButton: Button!
    @IBOutlet weak var displayLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        var configuration = decimalSeparatorButton.configuration!
        configuration.setTitlePreservingStartingAttributes(Locale.current.decimalSeparator!)
        decimalSeparatorButton.configuration = configuration
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        self.updateDisplayLabel(size: size)
    }
    
    func updateDisplayLabel(size: CGSize) {
        var text = (size.width < size.height) ? calculator.shortDisplay : calculator.display
        
        var operationPart = ""
        if text.hasSuffix("+") || text.hasSuffix("-") && text.count > 1 || text.hasSuffix("*") || text.hasSuffix("/") {
            operationPart = String(text.last!)
            text.removeLast(1)
        }
        
        var percentPart = ""
        if text.hasSuffix("%") {
            percentPart = "%"
            text.removeLast(1)
        }
        
        var exponentPart = ""
        if let index = text.firstIndex(of: "e") {
            exponentPart = String(text[index...])
            text = String(text[..<index])
        }
        
        var fractionalPart = ""
        if let index = text.firstIndex(of: ".") {
            fractionalPart = String(text[index...])
            text = String(text[..<index])
        }
        
        var signPart = ""
        if text.hasPrefix("-") {
            signPart = "-"
            text.removeFirst(1)
        }
        
        let integerPart = text
                
        text =
            signPart
                .replacingOccurrences(of: "-", with: "−") +  // MINUS SIGN
            integerPart
                .splitFromEnd(by: 3).joined(separator: Locale.current.groupingSeparator!)
                .replacingOccurrences(of: "inf", with: "∞")
                .replacingOccurrences(of: "nan", with: "NaN") +
            fractionalPart
                .replacingOccurrences(of: ".", with: Locale.current.decimalSeparator!) +
            exponentPart
                .replacingOccurrences(of: "0", with: "⁰")
                .replacingOccurrences(of: "1", with: "¹")
                .replacingOccurrences(of: "2", with: "²")
                .replacingOccurrences(of: "3", with: "³")
                .replacingOccurrences(of: "4", with: "⁴")
                .replacingOccurrences(of: "5", with: "⁵")
                .replacingOccurrences(of: "6", with: "⁶")
                .replacingOccurrences(of: "7", with: "⁷")
                .replacingOccurrences(of: "8", with: "⁸")
                .replacingOccurrences(of: "9", with: "⁹")
                .replacingOccurrences(of: "-", with: "⁻")
                .replacingOccurrences(of: "e", with: " × 10") +  // SIX-PER-EM SPACE, SIX-PER-EM SPACE
            percentPart +
            operationPart
                .replacingOccurrences(of: "+", with: " +")  // SIX-PER-EM SPACE
                .replacingOccurrences(of: "-", with: " −")  // SIX-PER-EM SPACE, MINUS SIGN
                .replacingOccurrences(of: "*", with: " ×")  // SIX-PER-EM SPACE
                .replacingOccurrences(of: "/", with: " ÷")  // SIX-PER-EM SPACE
        
        displayLabel.text = text
    }
    
    @IBAction func action(_ sender: UIButton) {
        let buttonText = sender.titleLabel!.text!
        switch buttonText {
        case "0"..."9": calculator.digit(buttonText.first!)
        case ".", ",": calculator.point()
        case "+": calculator.operation("+")
        case "−": calculator.operation("-")  // case is MINUS SIGN
        case "×": calculator.operation("*")
        case "÷": calculator.operation("/")
        case "⁺⁄₋": calculator.toggleSign()
        case "%": calculator.percent()
        case "=": calculator.equals()
        case "AC": calculator.clear()
        default: fatalError()
        }
        updateDisplayLabel(size: view.bounds.size)
    }
    
}
