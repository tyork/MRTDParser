
public struct MRZExtractionCollection<T: MRZElementLabel> {

    private let textById: [T: [String]]

    public init(extractions: [[MRZExtraction<T>]]) {

        var textById: [T: [String]] = [:]
        for line in extractions {
            for extraction in line {
                if let label = extraction.label {
                    textById[label, default: []] += [extraction.text]
                }
            }
        }
        self.textById = textById
    }

    public func getExactlyOneOf(_ elementType: T) throws -> String {
        let elements = textById[elementType, default: []]
        guard elements.count == 1, let element = elements.first else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: elementType))
        }
        return element
    }

    public func getZeroOrOneOf(_ elementType: T) throws -> String? {
        let elements = textById[elementType, default: []]
        guard elements.count <= 1 else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: elementType))
        }
        return elements.first
    }

    public func getOneOrMoreOf(_ elementType: T) throws -> [String] {
        let elements = textById[elementType, default: []]
        guard !elements.isEmpty else {
            throw MRZExtractionError.wrongNumberOfElements(String(describing: elementType))
        }
        return elements
    }

    public func getAllOf(_ elementType: T) -> [String] {
        return textById[elementType, default: []]
    }
}
