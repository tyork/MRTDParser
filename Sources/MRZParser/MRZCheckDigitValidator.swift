
private enum MRZCharacterASCIIValues {
    static let filler: UInt8 = 60
    static let digitRange: ClosedRange<UInt8> = 48...57
    static let letterRange: ClosedRange<UInt8> = 65...90
}

public struct MRZCheckDigitValidator<T: Equatable & Sendable & Identifiable> {

    public struct InputRange {
        public let rangesByLine: [[ClosedRange<Int>]]

        public init(rangesByLine: [[ClosedRange<Int>]]) {
            self.rangesByLine = rangesByLine
        }
    }

    private let checkDigitInputRanges: [InputRange]

    public init(checkDigitInputRanges: [InputRange]) {
        self.checkDigitInputRanges = checkDigitInputRanges
    }

    public func verifyCheckDigits(extractions: [[MRZExtraction<T>]], checkDigitLabel: T) -> Bool {

        let expectedCheckDigits: [Int?] = extractions.flatMap { extractionsOnLine in
            extractionsOnLine.map { extraction in
                guard extraction.label == checkDigitLabel else { return nil }
                return Int(extraction.text)
            }
        }

        let computedCheckDigits: [Int?] = checkDigitInputRanges.map { inputRange in
            let characters = zip(inputRange.rangesByLine, extractions).flatMap { ranges, extraction in
                let baseText = extraction.map(\.text).joined()
                return ranges.map { range in
                    let stringRange = baseText.index(baseText.startIndex, offsetBy: range.lowerBound - 1)...baseText.index(baseText.startIndex, offsetBy: range.upperBound - 1)
                    return baseText[stringRange]
                }.joined()
            }.map { $0 }
            return computeICAOCheckDigit(characters: characters)
        }
        return expectedCheckDigits == computedCheckDigits
    }

    private func computeICAOCheckDigit(characters: [Character]) -> Int? {
        let weights = [7, 3, 1]
        var result = 0
        for (index, character) in characters.enumerated() {
            guard let characterValue = characterValueInICAOCheckDigitCalculation(character) else {
                return nil
            }
            let weight = weights[index % weights.count]
            let value = weight * characterValue
            result += value
        }
        return result % 10
    }

    private func characterValueInICAOCheckDigitCalculation(_ character: Character) -> Int? {
        guard let asciiValue = character.asciiValue else { return nil }

        return switch asciiValue {
        case MRZCharacterASCIIValues.filler:
            // The filler character has a check value of zero
            0
        case MRZCharacterASCIIValues.letterRange:
            // Capital letters A-Z have a check value starting at 10 and incrementing through the alphabet
            Int(asciiValue - MRZCharacterASCIIValues.letterRange.lowerBound) + 10
        case MRZCharacterASCIIValues.digitRange:
            // Digits are their own check value
            Int(asciiValue - MRZCharacterASCIIValues.digitRange.lowerBound)
        default:
            // Anything else is not a valid MRZ character.
            nil
        }
    }
}
