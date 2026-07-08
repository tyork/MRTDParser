public protocol MRZExtractionTransformer<T>: Sendable {
    associatedtype T: MRZElementLabel
    func transform(extractions: [[MRZExtraction<T>]], checkDigits: [MRZCheckDigitInputDefinition]) throws -> ([[MRZExtraction<T>]], [MRZCheckDigitInputDefinition])
}
