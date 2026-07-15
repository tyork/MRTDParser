/// The extracted contents of an MRZ.
///
/// The contents are organised by label. Elements with the same label are stored in order of appearance in the MRZ.
/// > The contents returned by the methods on this type have not had padding removed, nor have they been scanned to
/// > ensure they only contain valid MRZ characters.
public struct MRZExtractionCollection<Label: MRZElementLabel>: Sendable, Equatable {

    public typealias Content = [Character]

    public let textByLabel: [Label: [Content]]

    public init(textByLabel: [Label: [Content]]) {
        self.textByLabel = textByLabel
    }

    /// Returns exactly one element with the given label; throws if no such element exists,
    /// and if too many elements of this label exist.
    public func getExactlyOneOf(_ label: Label) throws -> Content {
        let elements = textByLabel[label, default: []]
        guard elements.count == 1, let element = elements.first else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return element
    }

    /// Returns zero or one element with the given label, represented as an optional. If more
    /// than one elements exist with the same label, then the method throws.
    public func getZeroOrOneOf(_ label: Label) throws -> Content? {
        let elements = textByLabel[label, default: []]
        guard elements.count <= 1 else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return elements.first
    }

    /// Returns at least one element with the given label. Throws if no such elements exist.
    public func getOneOrMoreOf(_ label: Label) throws -> [Content] {
        let elements = textByLabel[label, default: []]
        guard !elements.isEmpty else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: label))
        }
        return elements
    }

    /// Returns all elements available with the given label, or an empty array.
    public func getAllOf(_ label: Label) -> [Content] {
        return textByLabel[label, default: []]
    }
}
