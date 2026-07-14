import MRZParser

public enum MRTDParserError: Error {
    case inconsistentCheckDigits
    case inconsistentCompositeCheckDigit
    case noMatchingMRTDFormat
}

public struct MRTDParser {

    private let formats: [MRTDFormatDefinition]
    private let calculator: ICAOCheckDigitCalculator

    public init(formats: [MRTDFormatDefinition] = MRTDFormatDefinition.makeAllICAOFormats()) {
        calculator = ICAOCheckDigitCalculator()
        self.formats = formats
    }

    public func parse(_ mrz: String) throws -> TravelDocumentSummary {
        let mrzCharacters = [Character](mrz)
        let format = try getFormat(mrzCharacters)
        let elementCheckDigitsByLabel = getElementCheckDigitsByLabel(mrzCharacters, format: format)
        // TODO: transform long doc number
        // TODO: accept zero digits for optional fields
        guard evaluateElementCheckDigits(mrzCharacters, format: format) else {
            throw MRTDParserError.inconsistentCheckDigits
        }
        guard try evaluateCompositeCheckDigit(mrzCharacters, format: format) else {
            throw MRTDParserError.inconsistentCompositeCheckDigit
        }
        let extractions = try format.layout.extract(mrz: mrzCharacters)
        return try .init(extractions: extractions, elementCheckDigits: elementCheckDigitsByLabel)
    }

    private func getFormat(_ mrzCharacters: [Character]) throws -> MRTDFormatDefinition {
        guard let format = formats.first(where: { $0.layout.isCompatibleMRZ(mrzCharacters) }) else {
            throw MRTDParserError.noMatchingMRTDFormat
        }
        return format
    }

    private func evaluateElementCheckDigits(_ mrzCharacters: [Character], format: MRTDFormatDefinition) -> Bool {
        let expressedValues = format.layout.elements.compactMap {
            $0.label == .checkDigit ? Int(String(mrzCharacters[$0.range])) : nil
        }
        let calculatedValues = calculateElementCheckDigits(mrzCharacters, format: format)
        return expressedValues == calculatedValues
    }

    private func calculateElementCheckDigits(_ mrzCharacters: [Character], format: MRTDFormatDefinition) -> [Int] {
        let indexesOfCheckDigits = format.layout.elements.indices(where: { $0.label == .checkDigit })
        // In all valid ICAO formats, a check digit immediately follows the field it's checking.
        let indexesOfCheckedElements: [Int] = indexesOfCheckDigits.ranges.flatMap { $0.map { $0.advanced(by: -1) } }
        let checkedContents = indexesOfCheckedElements.map {
            Array(mrzCharacters[format.layout.elements[$0].range])
        }
        return checkedContents.compactMap {
            calculator.calculateCheckDigitValue(characters: $0)
        }
    }

    private func getElementCheckDigitsByLabel(_ mrzCharacters: [Character], format: MRTDFormatDefinition) -> [MRTDElementLabel: [Character]] {
        // In all valid ICAO formats, a check digit immediately follows the field it's checking.
        let matches: [(MRTDElementLabel, [Character])] = format.layout.elements.enumerated().compactMap { index, element in
            guard index > 0, element.label == .checkDigit else {
                return nil
            }
            let checkedElement = format.layout.elements[index - 1]
            return (checkedElement.label, Array(mrzCharacters[element.range]))
        }
        return .init(uniqueKeysWithValues: matches)
    }

    private func evaluateCompositeCheckDigit(_ mrzCharacters: [Character], format: MRTDFormatDefinition) throws -> Bool {
        guard
            let expressedValue = format
                .layout
                .elements
                .compactMap({$0.label == .compositeCheckDigit ? Int(String(mrzCharacters[$0.range])) : nil
        }).first
        else {
            return true
        }
        let calculatedValue = try calculateCompositeCheckDigit(mrzCharacters, format: format)
        return expressedValue == calculatedValue
    }

    private func calculateCompositeCheckDigit(_ mrzCharacters: [Character], format: MRTDFormatDefinition) throws -> Int {
        let checkContent = format.compositeCheckDigitRanges.flatMap {
            mrzCharacters[$0]
        }
        guard let checkDigit = calculator.calculateCheckDigitValue(characters: checkContent) else {
            throw MRZParsingError.invalidElementContent(checkContent)
        }
        return checkDigit
    }
}
