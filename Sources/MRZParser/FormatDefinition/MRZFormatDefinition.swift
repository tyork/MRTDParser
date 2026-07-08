
public struct MRZFormatDefinition<T: Identifiable & Sendable & Equatable>: Sendable, Equatable, CustomStringConvertible {

    public struct MRZElement: Equatable, Sendable {
        public let length: Int
        public let label: T?

        public init(length: Int, label: T?) {
            self.length = length
            self.label = label
        }
    }

    public let documentCodeFilter: MRZDocumentCodeFilter
    public let elementsByLine: [[MRZElement]]
    public let checkDigits: [MRZCheckDigitInputDefinition]

    public init(
        documentCodeFilter: MRZDocumentCodeFilter,
        elementsByLine: [[MRZElement]],
        checkDigits: [MRZCheckDigitInputDefinition]
    ) {
        self.documentCodeFilter = documentCodeFilter
        self.elementsByLine = elementsByLine
        self.checkDigits = checkDigits
    }

    public var description: String {
        var text = ""
        for line in elementsByLine {
            for element in line {
                if element.length < 2 {
                    text += "-"
                } else {
                    text += "[" + String(repeating: ".", count: element.length - 2) + "]"
                }
            }
            text += "\n"
        }
        return text
    }
}
