//
//  Calculator.swift
//  Calculator
//
//  Created by Сергей Яковлев on 01.09.2025.
//

import Foundation

class Calculator {
    
    private func format(_ number: Double, maximumSignificantDigits: Int = 16, maximumLeadingZeroes: Int = 4) -> String {
        let formatStyle = FloatingPointFormatStyle<Double>.number.locale(Locale(identifier: "en-US")).grouping(.never).precision(.significantDigits(0...maximumSignificantDigits))
        let scientificFormatStyle = formatStyle.notation(.scientific)

        var result = number.formatted(formatStyle)
        if result == "∞" { return "inf" }
        if result == "-∞" { return "-inf" }
        if result == "NaN" { return "nan" }
        let digitsCount = result
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: ".", with: "")
            .count
        if digitsCount > (result.contains(".") ? maximumLeadingZeroes : 0) + maximumSignificantDigits {
            result = number.formatted(scientificFormatStyle)
                .replacingOccurrences(of: "E", with: "e")
                .replacingOccurrences(of: "e+", with: "e")
        }
        return result
    }
    
    private var _value: String = ""
    private var _shortValue: String = ""
    private var value: String {
        get { _value }
        set {
            _value = newValue
            _shortValue = newValue
        }
    }

    private var operation: Character? = nil

    private var _savedValue: String = ""
    private var _shortSavedValue: String = ""
    private var savedValue: String {
        get { _savedValue }
        set {
            _savedValue = newValue
            _shortSavedValue = newValue
        }
    }

    private var valueIsResult: Bool = false
    
    var display: String {
        get {
            if value != "" { return value }
            if savedValue != "" { return savedValue + String(operation!) }
            return "0"
        }
    }
    
    var shortDisplay: String {
        get {
            if _shortValue != "" { return _shortValue }
            if _shortSavedValue != "" { return _shortSavedValue + String(operation!) }
            return "0"
        }
    }
    
    func digit(_ digit: Character) {
        if value.hasSuffix("%") || valueIsResult { clear() }
        if value == "0" { value = "" }
        value += String(digit)
    }
    
    func point() {
        if value.hasSuffix("%") || valueIsResult { clear() }
        if value.contains(".") { return }
        if value == "" || value == "-" { value += "0" }
        value += "."
    }
    
    private func simplifyValue() {
        if value.hasSuffix(".") { _value.removeLast(1); _shortValue.removeLast(1) }
        if value.allSatisfy({$0 == "0" || $0 == "." || $0 == "-"}) { value = "0" }
    }
    
    func operation(_ operation: Character) {
        if value == "" {
            if operation == "-" && (self.operation == nil || self.operation == "*" || self.operation == "/") {
                value = "-"
                return
            }
            if savedValue == "" { savedValue = "0" }
        } else if value == "-" {
            if operation == "-" { return }
            if savedValue == "" { savedValue = "0" }
        } else {
            simplifyValue()
            if savedValue != "" {
                if !valueIsResult { equals() }
                valueIsResult = false
            }
            _savedValue = value
            _shortSavedValue = _shortValue
        }
        value = ""
        self.operation = operation
    }
    
    private func cancelOperationAndRepeatingCalculation() {
        if operation != nil && (value == "" || value == "-") {
            _value = savedValue
            _shortValue = _shortSavedValue
            savedValue = ""
            operation = nil
        }
        if valueIsResult {
            savedValue = ""
            operation = nil
            valueIsResult = false
        }
    }
    
    func toggleSign() {
        cancelOperationAndRepeatingCalculation()
        if value == "-" || value.hasPrefix("nan") || value.allSatisfy({ $0 == "0" || $0 == "." }) { return }
        if value.hasPrefix("-") {
            _value.removeFirst(1)
            _shortValue.removeFirst(1)
        } else {
            _value = "-" + _value
            _shortValue = "-" + _shortValue
        }
    }
    
    func percent() {
        cancelOperationAndRepeatingCalculation()
        simplifyValue()
        _value += "%"
        _shortValue += "%"
    }
        
    func equals() {
        var c: Double
        if operation != nil {
            if (value == "" || value == "-") { return } else {
                
                if !valueIsResult { (_value, _savedValue) = (savedValue, value); (_shortValue, _shortSavedValue) = (_shortSavedValue, _shortValue) }
                
                let (a, aIsPercentage) = value.hasSuffix("%") ?
                    (Double(value.dropLast(1))! / 100, true) :
                    (Double(value)!, false)
                
                let (b, bIsPercentage) = savedValue.hasSuffix("%") ?
                    (Double(savedValue.dropLast(1))! / 100, true) :
                    (Double(savedValue)!, false)
                
                c = switch (operation!, !aIsPercentage && bIsPercentage) {
                case ("+", false): a + b
                case ("-", false): a - b
                case ("/", _): a / b
                case ("*", _): a * b
                case ("+", true): a + a * b
                case ("-", true): a - a * b
                default: fatalError()
                }
            }
        } else {
            if value.hasSuffix("%") {
                c = Double(value.dropLast(1))! / 100
            } else { return }
        }
        _value = format(c)
        _shortValue = format(c, maximumSignificantDigits: 9)
        valueIsResult = true
    }
    
    func clear() {
        value = ""
        operation = nil
        savedValue = ""
        valueIsResult = false
    }
    
}
