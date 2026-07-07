public struct MRZFormatDefinition<T: Identifiable & Sendable>: Sendable, CustomStringConvertible {

    public struct MRZExtraction {
        public let text: String
        public let label: T?

        public init(text: String, label: T?) {
            self.text = text
            self.label = label
        }
    }

    public struct MRZElement {
        public let length: Int
        public let label: T?

        public init(length: Int, label: T?) {
            self.length = length
            self.label = label
        }
    }

    private struct MRZAbsoluteElement {
        let label: T?
        let range: Range<Int>
    }

    private let elementsByLine: [[MRZAbsoluteElement]]

    public init(elementsByLine relativeElements: [[MRZElement]]) {
        elementsByLine = relativeElements.map { line in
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

    public func extract(mrzLines: [String]) throws -> [[MRZExtraction]] {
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

    public var description: String {
        var text = ""
        for line in elementsByLine {
            for element in line {
                let length = element.range.count
                if length < 2 {
                    text += "-"
                } else {
                    text += "[" + String(repeating: ".", count: length - 2) + "]"
                }
            }
            text += "\n"
        }
        return text
    }
}
