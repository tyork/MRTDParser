public enum MRZExtractionError: Error, Equatable, CustomStringConvertible {
    case tooShort
    case wrongNumberOfElements(String)

    public var description: String {
        return switch self {
        case .tooShort:
            "The MRZ is shorter than the format indicates."
        case .wrongNumberOfElements(let type):
            "The wrong number of \(type) elements are present in the MRZ"
        }
    }
}
