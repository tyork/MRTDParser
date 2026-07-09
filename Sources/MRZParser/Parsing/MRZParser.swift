public struct MRZParser<T: MRZElementLabel>: Sendable {

    private let documentCodeFilter: MRZDocumentCodeFilter
    private let checkDigitInputs: [MRZCheckDigitInputDefinition]

    private let extractor: MRZContentExtractor<T>
    private let extractionTransformer: any MRZExtractionTransformer<T>
    private let checkDigitValidator: CheckDigitValidator
    private let checkDigitLabel: T

    public init(
        format: MRZFormatDefinition<T>,
        transformer: any MRZExtractionTransformer<T>,
        checkDigitCalculator: MRZCheckDigitCalculator,
        checkDigitLabel: T
    ) {
        documentCodeFilter = format.documentCodeFilter
        checkDigitInputs = format.checkDigits
        extractor = MRZContentExtractor(elementsByLine: format.elementsByLine)
        extractionTransformer = transformer
        checkDigitValidator = .init(calculator: checkDigitCalculator)
        self.checkDigitLabel = checkDigitLabel
    }

    public func isMatchingMRZ(_ mrz: [String]) -> Bool {
        extractor.expectedLineCount == mrz.count
        && documentCodeFilter.isPrefixMatch(mrz.first ?? "")
        && mrz.allSatisfy({ $0.count == extractor.expectedLineLength })
    }

    public func parseMRZ<S: MRZRepresentable>(_ mrz: [String]) throws -> S where S.T == T {
        let extractions = try extractor.extract(mrzLines: mrz)

        let (txExtractions, txCheckDigits) = try extractionTransformer.transform(
            extractions: extractions,
            checkDigits: checkDigitInputs
        )

        let expectedDigitValues: [Int] = txExtractions.flatMap { line in
            line.compactMap { element in
                guard element.label == checkDigitLabel else { return nil }
                return Int(element.text)
            }
        }

        guard checkDigitValidator.verifyCheckDigits(
            mrzLines: mrz,
            expectedCheckDigits: expectedDigitValues,
            checkDigitInputs: txCheckDigits
        ) else {
            throw MRZParsingError.inconsistentCheckDigit
        }
        let extractionCollection = MRZExtractionCollection(extractions: txExtractions)
        return try S(extractions: extractionCollection)
    }
}
