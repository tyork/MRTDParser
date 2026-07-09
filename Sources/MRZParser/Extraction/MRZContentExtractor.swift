public struct MRZContentExtractor<T: MRZElementLabel>: Sendable {

    private struct MRZAbsoluteElement {
        let label: T?
        let range: ClosedRange<Int>
    }

    public var expectedLineCount: Int {
        elementsByLine.count
    }

    public var expectedLineLength: Int {
        (elementsByLine.last?.last?.range.upperBound ?? 0) + 1
    }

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
    }

    public func extract(mrzLines: [String]) throws -> [[MRZExtraction<T>]] {
        guard mrzLines.count == elementsByLine.count else {
            throw MRZExtractionError.lineCountDiffers
        }
        return try zip(mrzLines, elementsByLine).map { line, elements in
            guard line.count == (elements.last?.range.upperBound ?? 0) + 1 else {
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
