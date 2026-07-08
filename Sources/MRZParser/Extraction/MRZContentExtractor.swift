public struct MRZContentExtractor<T: MRZElementLabel>: Sendable {

    private struct MRZAbsoluteElement {
        let label: T?
        let range: Range<Int>
    }

    public var expectedLineCount: Int {
        elementsByLine.count
    }

    private let elementsByLine: [[MRZAbsoluteElement]]

    public init(elementsByLine: [[MRZFormatDefinition<T>.MRZElement]]) {
        self.elementsByLine = elementsByLine.map { line in
            var absoluteElements: [MRZAbsoluteElement] = []
            var offset = 0
            for element in line {
                let startOfNextElement = offset + element.length
                let absoluteElement = MRZAbsoluteElement(
                    label: element.label,
                    range: offset..<startOfNextElement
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
            guard line.count == elements.last?.range.upperBound else {
                throw MRZExtractionError.lineLengthDiffers
            }
            return elements.map { element in
                let start = line.index(line.startIndex, offsetBy: element.range.lowerBound)
                let end = line.index(line.startIndex, offsetBy: element.range.upperBound)
                return .init(text: String(line[start..<end]), label: element.label)
            }
        }
    }
}
