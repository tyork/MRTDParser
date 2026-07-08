public struct MRZParser<T: MRZElementLabel> {

    private let format: MRZFormatDefinition<T>
    private let extractor: MRZContentExtractor<T>
    private let validator: MRZCheckDigitValidator<T>?

    public init(format: MRZFormatDefinition<T>, validator: MRZCheckDigitValidator<T>?) {
        self.format = format
        self.validator = validator
        extractor = MRZContentExtractor(format: format)
    }

    public func isMatchingMRZ(_ mrz: [String]) -> Bool {
        return format.elementsByLine.count == mrz.count && format.documentCodeFilter.isPrefixMatch(mrz.first ?? "")
    }

    public func parseMRZ<S: MRZRepresentable>(_ mrz: [String]) throws -> S where S.T == T {
        let extractions = try extractor.extract(mrzLines: mrz)
        if let validator, !validator.verifyCheckDigits(extractions: extractions) {
            throw MRZParsingError.inconsistentCheckDigit
        }
        let extractionCollection = MRZExtractionCollection(extractions: extractions)
        return try S(extractions: extractionCollection)
    }
}
