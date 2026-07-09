public struct MRZParser<T: MRZElementLabel>: Sendable {

    private let documentCodeFilter: MRZDocumentCodeFilter
    private let checkDigitInputs: [MRZCheckDigitInputDefinition]

    private let extractor: MRZContentExtractor<T>
    private let extractionTransformer: any MRZExtractionTransformer<T>
    private let checkDigitValidator: MRZCheckDigitValidator<T>

    public init(format: MRZFormatDefinition<T>,
                transformer: any MRZExtractionTransformer<T>,
                validator: MRZCheckDigitValidator<T>) {
        documentCodeFilter = format.documentCodeFilter
        checkDigitInputs = format.checkDigits
        extractor = MRZContentExtractor(elementsByLine: format.elementsByLine)
        checkDigitValidator = validator
        extractionTransformer = transformer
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

        guard checkDigitValidator.verifyCheckDigits(extractions: txExtractions, checkDigitInputs: txCheckDigits) else {
            throw MRZParsingError.inconsistentCheckDigit
        }
        let extractionCollection = MRZExtractionCollection(extractions: txExtractions)
        return try S(extractions: extractionCollection)
    }
}
