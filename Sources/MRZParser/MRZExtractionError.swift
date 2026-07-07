public enum MRZExtractionError: Error, CustomStringConvertible {
    case lineCountDiffers
    case lineLengthDiffers

    public var description: String {
        return switch self {
        case .lineCountDiffers:
            "The MRZ has a different number of lines than expected by the format"
        case .lineLengthDiffers:
            "The MRZ has a different line length than expected by the format"
        }
    }
}
