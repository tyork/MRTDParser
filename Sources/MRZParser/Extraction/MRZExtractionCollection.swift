public struct MRZExtractionCollection<Label: MRZElementLabel>: Sendable, Equatable {

    public typealias Content = [Character]

    private let textByLabel: [Label: [Content]]

    public init(textByLabel: [Label: [Content]]) {
        self.textByLabel = textByLabel
    }

    public func getExactlyOneOf(_ label: Label) throws -> Content {
        let elements = textByLabel[label, default: []]
        guard elements.count == 1, let element = elements.first else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return element
    }

    public func getZeroOrOneOf(_ label: Label) throws -> Content? {
        let elements = textByLabel[label, default: []]
        guard elements.count <= 1 else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return elements.first
    }

    public func getOneOrMoreOf(_ label: Label) throws -> [Content] {
        let elements = textByLabel[label, default: []]
        guard !elements.isEmpty else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return elements
    }

    public func getAllOf(_ label: Label) -> [Content] {
        return textByLabel[label, default: []]
    }
}
