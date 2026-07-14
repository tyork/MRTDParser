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
        guard try evaluateCompositeCheckDigit(mrzCharacters, format: format) else {
            throw MRTDParserError.inconsistentCompositeCheckDigit
        }
        let extractions = try format.layout.extract(mrz: mrzCharacters)
        // TODO: transform long doc number
        guard try evaluateElementCheckDigits(extractions: extractions) else {
            throw MRTDParserError.inconsistentCheckDigits
        }
        return try .init(extractions: extractions)
    }

    private func getFormat(_ mrzCharacters: [Character]) throws -> MRTDFormatDefinition {
        guard let format = formats.first(where: { $0.layout.isCompatibleMRZ(mrzCharacters) }) else {
            throw MRTDParserError.noMatchingMRTDFormat
        }
        return format
    }

    private func evaluateElementCheckDigits(extractions: MRZExtractionCollection<MRTDElementLabel>) throws -> Bool {
        for (checkedElementLabel, checkDigitLabel) in MRTDElementLabel.checkedElements {
            guard
                let checkedElement = try extractions.getZeroOrOneOf(checkedElementLabel),
                let checkDigit = try extractions.getZeroOrOneOf(checkDigitLabel)
            else {
                continue
            }
            // TODO: accept zero digits for optional fields
            let calculatedValue = calculator.calculateCheckDigitValue(characters: checkedElement)
            let parsedValue = Int(String(checkDigit))
            guard parsedValue == calculatedValue else {
                return false
            }
        }
        return true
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
