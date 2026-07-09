struct CheckDigitValidator: Sendable {
    private let calculator: MRZCheckDigitCalculator

    init(calculator: MRZCheckDigitCalculator) {
        self.calculator = calculator
    }

    func verifyCheckDigits(
        mrzLines: [String],
        expectedCheckDigits: [Int],
        checkDigitInputs: [MRZCheckDigitInputDefinition]
    ) -> Bool {

        // For each check digit, take the indicated segments from the MRZ lines,
        // stick them together and compute the expected value.
        let computedCheckDigits: [Int?] = checkDigitInputs.map { input in
            let checkDigitInputText = input.segmentsByLine.enumerated().flatMap { lineIndex, segment in
                let baseText = mrzLines[lineIndex]
                return segment.asIndexRanges.map { range in
                    return baseText.substringInRange(range)
                }.joined()
            }
            return calculator.calculateCheckDigitValue(characters: [Character](checkDigitInputText))
        }
        return expectedCheckDigits == computedCheckDigits
    }
}

private extension String {

    func substringInRange(_ range: ClosedRange<Int>) -> Substring {
        let stringRange = index(startIndex, offsetBy: range.lowerBound)...index(startIndex, offsetBy: range.upperBound)
        return self[stringRange]
    }
}
