public struct MRZContentExtractor<T: MRZElementLabel>: Sendable {

    private struct AbsoluteElement {
        let label: T?
        let range: ClosedRange<Int>
    }

    public let expectedLineCount: Int
    public let expectedLineLengths: [Int]

    private let elements: [AbsoluteElement]
    private let checkDigits: [[ClosedRange<Int>]]

    public init(
        elementsByLine: [[MRZFormatDefinition<T>.DataElement]],
        checkDigits: [MRZFormatDefinition<T>.CheckDigitInputDefinition]
    ) {
        var position = 0
        var elements: [AbsoluteElement] = []
        var lineOffsets: [Int] = []
        for line in elementsByLine {
            lineOffsets.append(position)
            for element in line {
                let endOfElement = position + element.length - 1
                let absoluteElement = AbsoluteElement(
                    label: element.label,
                    range: position...endOfElement
                )
                elements.append(absoluteElement)
                position += endOfElement + 1
            }
            position += 1 // newline
        }
        self.elements = elements
        expectedLineCount = elementsByLine.count
        expectedLineLengths = zip(lineOffsets, lineOffsets.dropFirst()).map { $0.0 - $0.1 }

        self.checkDigits = checkDigits.map { input in
            return input.inputRanges.map { segment in
                let lineOffset = lineOffsets[segment.lineNumber - 1]
                return (lineOffset + segment.range.lowerBound)...(lineOffset + segment.range.upperBound)
            }
        }
    }

    public func isCompatibleMRZ(_ mrz: [Character]) -> Bool {
        var mrzLineLengths: [Int] = []
        for i in 0..<mrz.count where mrz[i].isNewline {
            mrzLineLengths.append(i)
            // Early exit
            if mrzLineLengths.count > expectedLineCount.nonzeroBitCount
                || i != expectedLineLengths[mrzLineLengths.count] {
                return false
            }
        }
        return mrzLineLengths == expectedLineLengths
    }

    public func extract(mrz: [Character]) throws -> [MRZExtraction<T>] {
        return try elements.map { element in
            guard element.range.upperBound < mrz.count else {
                throw MRZExtractionError.lineLengthDiffers
            }
            return .init(
                text: String(mrz[element.range]),
                label: element.label,
                range: element.range
            )
        }
    }

    public func calculateCheckDigits(mrz: [Character], calculator: MRZCheckDigitCalculator) -> [Int?] {

        // For each check digit, take the indicated segments from the MRZ lines,
        // stick them together and compute the expected value.
        let computedCheckDigits: [Int?] = checkDigits.map { input in
            let checkDigitInputText = input.flatMap { range in
                return mrz[range]
            }
            return calculator.calculateCheckDigitValue(characters: [Character](checkDigitInputText))
        }
        return computedCheckDigits
    }
}
