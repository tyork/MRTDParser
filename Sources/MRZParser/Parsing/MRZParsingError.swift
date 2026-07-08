public enum MRZParsingError: Error {
    case invalidElementContent(String)
    case unknownIssuerOrNationalityCode(String)
}
