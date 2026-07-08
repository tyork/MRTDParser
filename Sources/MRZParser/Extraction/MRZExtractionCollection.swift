
public struct MRZExtractionCollection<T: MRZElementLabel> {

    private let textById: [T: [String]]

    public init(extractions: [[MRZExtraction<T>]]) {

        let nonEmptyExtractions: [(T, String)] = extractions
            .flatMap { $0 }
            .compactMap {
            guard let label = $0.label else {
                return nil
            }
            return (label, $0.text)
        }

        textById = [T: [(T, String)]](grouping: nonEmptyExtractions, by: \.0)
            .mapValues { $0.map(\.1) }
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
