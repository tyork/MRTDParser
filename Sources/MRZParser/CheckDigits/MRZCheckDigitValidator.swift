public protocol MRZCheckDigitCalculator: Sendable {
    func calculateCheckDigitValue(characters: [Character]) -> Int?
}

public struct MRZCheckDigitValidator<T: Equatable & Sendable & Identifiable>: Sendable {

    /// Indicates all the areas of the MRZ that will be used in a single check digit's calculation.
    public struct CheckDigitCalcInputDefinition: Sendable {

        /// Counting from 1 as the first character, as MRZ specs usually do.
        public typealias CharacterPosition = Int

        /// Defines the parts of the line in the MRZ contributing to this check digit calculation, if any.
        public enum Line: Sendable {
            case notUsed
            case `in`([ClosedRange<CharacterPosition>])

            var asIndexRanges: [ClosedRange<Int>] {
                return switch self {
                case .notUsed: []
                case .in(let ranges):
                    ranges.map { ($0.lowerBound - 1)...($0.upperBound - 1) }
                }
            }
        }

        public let segmentsByLine: [Line]

        public init(segmentsByLine: [Line]) {
            self.segmentsByLine = segmentsByLine
        }
    }

    private let checkDigitInputs: [CheckDigitCalcInputDefinition]
    private let calculator: MRZCheckDigitCalculator

    public init(checkDigitInputs: [CheckDigitCalcInputDefinition], calculator: MRZCheckDigitCalculator) {
        self.checkDigitInputs = checkDigitInputs
        self.calculator = calculator
    }

    public func verifyCheckDigits(extractions: [[MRZExtraction<T>]], checkDigitLabel: T) -> Bool {

        // Get all the check digit values recorded in the MRZ
        let expectedCheckDigits: [Int] = extractions.flatMap { extractionsOnLine in
            extractionsOnLine.compactMap { extraction in
                guard extraction.label == checkDigitLabel else { return nil }
                return Int(extraction.text)
            }
        }

        // Temporary rebuild all the input line strings in the MRZ.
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
