public enum MRZParsingError: Error, Equatable {
    case invalidElementContent([Character])
}
