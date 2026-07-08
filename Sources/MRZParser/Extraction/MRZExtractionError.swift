public enum MRZExtractionError: Error, Equatable, CustomStringConvertible {
    case lineCountDiffers
    case lineLengthDiffers
    case wrongNumberOfElements(String)

    public var description: String {
        return switch self {
        case .lineCountDiffers:
            "The MRZ has a different number of lines than expected by the format"
        case .lineLengthDiffers:
            "The MRZ has a different line length than expected by the format"
        case .wrongNumberOfElements(let type):
            "The wrong number of \(type) elements are present in the MRZ"
        }
    }
}
