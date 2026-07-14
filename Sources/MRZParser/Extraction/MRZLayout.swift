/// Describes the layout of elements in the MRZ using a single line coordinate system.
public struct MRZLayout<Label: MRZElementLabel>: Sendable, Equatable {

    /// Represents an element's location within the layout.
    public struct Element: Sendable, Equatable {
        public let label: Label
        public let range: ClosedRange<Int>

        public init(label: Label, range: ClosedRange<Int>) {
            self.label = label
            self.range = range
        }
    }

    public let documentCodeFilter: MRZDocumentCodeFilter
    public let elements: [Element]
    public let expectedLineLengths: [Int]

    public init(documentCodeFilter: MRZDocumentCodeFilter, elementsByLine: [[MRZFormatDefinition<Label>.DataElement]]) {
        var position = 0
        var elements: [Element] = []
        var lineOffsets: [Int] = []
        for line in elementsByLine {
            lineOffsets.append(position)
            for element in line {
                let endOfElement = position + element.length - 1
                if let label = element.label {
                    let absoluteElement = Element(label: label, range: position...endOfElement)
                    elements.append(absoluteElement)
                }
                position += element.length
            }
            position += 1 // newline
        }
        lineOffsets.append(position)
        let expectedLineLengths = zip(lineOffsets, lineOffsets.dropFirst()).map { $0.1 - $0.0 - 1 }
        self.init(documentCodeFilter: documentCodeFilter, elements: elements, expectedLineLengths: expectedLineLengths)
    }

    public init(documentCodeFilter: MRZDocumentCodeFilter, elements: [Element], expectedLineLengths: [Int]) {
        self.documentCodeFilter = documentCodeFilter
        self.expectedLineLengths = expectedLineLengths
        self.elements = elements
    }

    public func isCompatibleMRZ(_ mrz: [Character]) -> Bool {
        guard documentCodeFilter.isPrefixMatch(mrz) else { return false }
        let mrzLineLengths = mrz.split(separator: "\n").map(\.count)
        return mrzLineLengths == expectedLineLengths
    }

    public func extract(mrz: [Character]) throws -> MRZExtractionCollection<Label> {

        var textByLabel: [Label: [[Character]]] = [:]
        for element in elements {
            guard element.range.upperBound < mrz.count else {
                throw MRZExtractionError.tooShort
            }
            let text = Array(mrz[element.range])
            textByLabel[element.label, default: []] += [text]
        }
        return .init(textByLabel: textByLabel)
    }
}
