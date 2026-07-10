public struct MRZParser<T: MRZElementLabel>: Sendable {

    private let documentCodeFilter: MRZDocumentCodeFilter
//    private let checkDigitInputs: [MRZCheckDigitInputDefinition]

    private let extractor: MRZContentExtractor<T>
    private let extractionTransformer: any MRZExtractionTransformer<T>
    private let checkDigitCalculator: MRZCheckDigitCalculator
    private let checkDigitLabel: T

    public init(
        format: MRZFormatDefinition<T>,
        transformer: any MRZExtractionTransformer<T>,
        checkDigitCalculator: MRZCheckDigitCalculator,
        checkDigitLabel: T
    ) {
        documentCodeFilter = format.documentCodeFilter
        extractor = MRZContentExtractor(
            elementsByLine: format.elementsByLine,
            checkDigits: format.checkDigits
        )
        extractionTransformer = transformer
        self.checkDigitCalculator = checkDigitCalculator
        self.checkDigitLabel = checkDigitLabel
    }

    public func isMatchingMRZ(_ mrz: [Character]) -> Bool {
        documentCodeFilter.isPrefixMatch(mrz) && extractor.isCompatibleMRZ(mrz)
    }

    public func parseMRZ<S: MRZRepresentable>(_ mrz: [Character]) throws -> S where S.T == T {
        let extractions = try extractor.extract(mrz: mrz)
        let (txExtractions, txCheckDigits) = try extractionTransformer.transform(
            extractions: extractions,
            checkDigits: checkDigitInputs
        )
        let expectedDigitValues: [Int?] = txExtractions.map { element in
            guard element.label == checkDigitLabel else { return nil }
            return Int(element.text)
        }
        guard expectedDigitValues == extractor.calculateCheckDigits(mrz: mrz, calculator: checkDigitCalculator) else {
            throw MRZParsingError.inconsistentCheckDigit
        }
        return try S(extractions: .init(extractions: txExtractions))
    }
}
