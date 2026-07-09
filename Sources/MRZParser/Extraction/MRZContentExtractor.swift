public struct MRZContentExtractor<T: MRZElementLabel>: Sendable {

    private struct MRZAbsoluteElement {
        let label: T?
        let range: ClosedRange<Int>
    }

    public let expectedLineCount: Int
    public let expectedLineLength: Int

    private let elementsByLine: [[MRZAbsoluteElement]]

    public init(elementsByLine: [[MRZFormatDefinition<T>.DataElement]]) {
        self.elementsByLine = elementsByLine.map { line in
            var absoluteElements: [MRZAbsoluteElement] = []
            var offset = 0
            for element in line {
                let startOfNextElement = offset + element.length
                let absoluteElement = MRZAbsoluteElement(
                    label: element.label,
                    range: offset...(startOfNextElement - 1)
                )
                absoluteElements.append(absoluteElement)
                offset = startOfNextElement
            }
            return absoluteElements
        }
        expectedLineCount = self.elementsByLine.count
        expectedLineLength = (self.elementsByLine.last?.last?.range.upperBound ?? 0) + 1
    }

    public func extract(mrzLines: [String]) throws -> [[MRZExtraction<T>]] {
        guard mrzLines.count == expectedLineCount else {
            throw MRZExtractionError.lineCountDiffers
        }
        return try zip(mrzLines, elementsByLine).map { line, elements in
            guard line.count == expectedLineLength else {
                throw MRZExtractionError.lineLengthDiffers
            }
            return elements.map { element in
                let start = line.index(line.startIndex, offsetBy: element.range.lowerBound)
                let end = line.index(line.startIndex, offsetBy: element.range.upperBound)
                return .init(text: String(line[start...end]), label: element.label, range: element.range)
            }
        }
    }
}
