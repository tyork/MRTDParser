public enum MRZParsingError: Error, Equatable {
    case invalidElementContent(String)
    case unknownIssuerOrNationalityCode(String)
    case noMatchingFormat
    case inconsistentCheckDigit
}
