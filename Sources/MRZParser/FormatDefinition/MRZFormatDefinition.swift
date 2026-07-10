
public struct MRZFormatDefinition<T: MRZElementLabel>: Sendable, Equatable, CustomStringConvertible {

    public struct DataElement: Equatable, Sendable {
        public let length: Int
        public let label: T?

        public init(length: Int, label: T?) {
            self.length = length
            self.label = label
        }
    }

    public struct CheckDigitInputDefinition: Equatable, Sendable {

        public struct InputRange: Equatable, Sendable {
            public typealias LineNumber = Int
            public typealias CharacterPosition = Int

            public let lineNumber: LineNumber
            public let range: ClosedRange<CharacterPosition>

            public init(lineNumber: LineNumber, range: ClosedRange<CharacterPosition>) {
                self.lineNumber = lineNumber
                self.range = range
            }
        }

        public let inputRanges: [InputRange]

        public init(inputRanges: [InputRange]) {
            self.inputRanges = inputRanges
        }
    }

    public let documentCodeFilter: MRZDocumentCodeFilter
    public let elementsByLine: [[DataElement]]
    public let checkDigits: [CheckDigitInputDefinition]

    public init(
        documentCodeFilter: MRZDocumentCodeFilter,
        elementsByLine: [[DataElement]],
        checkDigits: [CheckDigitInputDefinition]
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
