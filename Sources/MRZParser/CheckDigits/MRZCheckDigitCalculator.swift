public protocol MRZCheckDigitCalculator: Sendable {
    func calculateCheckDigitValue(characters: [Character]) -> Int?
}
