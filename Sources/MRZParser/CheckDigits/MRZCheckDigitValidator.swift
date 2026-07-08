public struct MRZCheckDigitValidator<T: MRZElementLabel>: Sendable {
    private let calculator: MRZCheckDigitCalculator
    private let checkDigitLabel: T

    public init(
        calculator: MRZCheckDigitCalculator,
        checkDigitLabel: T
    ) {
        self.calculator = calculator
        self.checkDigitLabel = checkDigitLabel
    }

    public func verifyCheckDigits(
        extractions: [[MRZExtraction<T>]],
        checkDigitInputs: [MRZCheckDigitInputDefinition]
    ) -> Bool {

        // Get all the check digit values recorded in the MRZ
        let expectedCheckDigits: [Int] = extractions.flatMap { extractionsOnLine in
            extractionsOnLine.compactMap { extraction in
                guard extraction.label == checkDigitLabel else { return nil }
                return Int(extraction.text)
            }
        }

        // Temporarily rebuild all the input line strings in the MRZ.
        let lineTexts: [String] = extractions.map { extraction in
            extraction.map(\.text).joined()
        }

        // For each check digit, take the indicated segments from the MRZ lines,
        // stick them together and compute the expected value.
        let computedCheckDigits: [Int?] = checkDigitInputs.map { input in
            let checkDigitInputText = input.segmentsByLine.enumerated().flatMap { lineIndex, segment in
                let baseText = lineTexts[lineIndex]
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
