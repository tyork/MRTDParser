public enum MRTDParserError: Error, CustomStringConvertible {
    case inconsistentCheckDigits
    case inconsistentCompositeCheckDigit
    case noMatchingMRTDFormat
    case longDocumentNumberInvalidExtension

    public var description: String {
        return switch self {
        case .inconsistentCheckDigits:
            "Check digit calculated from an element doesn't match the digit in the MRZ"
        case .inconsistentCompositeCheckDigit:
            "The composite digit calculated over the MRZ doesn't match the digit in the MRZ"
        case .noMatchingMRTDFormat:
            "Does not match a known MRTD format"
        case .longDocumentNumberInvalidExtension:
            "This MRTD claims an extended document number but the format is incorrect"
        }
    }
}
