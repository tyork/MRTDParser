public struct MRZFormatDefinition<Label: MRZElementLabel>: Sendable, Equatable,
    CustomStringConvertible
{

    public struct DataElement: Equatable, Sendable {
        public let length: Int
        public let label: Label?

        public init(length: Int, label: Label?) {
            self.length = length
            self.label = label
        }
    }

    public let documentCodeFilter: MRZDocumentCodeFilter
    public let elementsByLine: [[DataElement]]

    public init(documentCodeFilter: MRZDocumentCodeFilter, elementsByLine: [[DataElement]]) {
        self.documentCodeFilter = documentCodeFilter
        self.elementsByLine = elementsByLine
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
