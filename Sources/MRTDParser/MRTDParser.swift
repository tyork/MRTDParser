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
            return .init(
                format: format,
                transformer: MRTDLongDocumentNumberTransformer(),
                checkDigitCalculator: calculator,
                checkDigitLabel: .checkDigit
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
