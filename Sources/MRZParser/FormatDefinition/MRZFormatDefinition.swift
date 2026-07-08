
public struct MRZFormatDefinition<T: Identifiable & Sendable & Equatable>: Sendable, CustomStringConvertible, Equatable {

    public struct MRZElement: Equatable, Sendable {
        public let length: Int
        public let label: T?

        public init(length: Int, label: T?) {
            self.length = length
            self.label = label
        }
    }

    public let elementsByLine: [[MRZElement]]

    public init(elementsByLine: [[MRZElement]]) {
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
