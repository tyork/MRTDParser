import MRZParser

public struct MRTDParser {

    private let formatParsers: [MRZParser<MRTDElementLabel>]

    public init() {
        let formats: [MRZFormatDefinition<MRTDElementLabel>] = [
            MRTDFormats.makeTD1(),
            MRTDFormats.makeTD2(),
            MRTDFormats.makeTD3(),
            MRTDFormats.makeMRVA(),
            MRTDFormats.makeMRVB()
        ]

        let calculator = ICAOCheckDigitCalculator()
        formatParsers = formats.map { format in
            let validator = MRZCheckDigitValidator(
                calculator: calculator,
                checkDigitLabel: MRTDElementLabel.checkDigit
            )
            return .init(
                format: format,
                transformer: MRTDLongDocumentNumberTransformer(),
                validator: validator
            )
        }
    }

    public func parse(_ mrz: String) throws -> TravelDocumentSummary {

        let lines = mrz.components(separatedBy: .newlines)

        guard let parser = formatParsers.first(where: { $0.isMatchingMRZ(lines) }) else {
            throw MRZParsingError.noMatchingFormat
        }
        return try parser.parseMRZ(lines)
    }
}
