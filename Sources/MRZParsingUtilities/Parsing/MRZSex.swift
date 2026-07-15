/// The sex of the subject of the travel document.
///
/// > Contracting states following ICAO standards can interpret
/// > this field how they like; ICAO defines only the values that
/// > may appear in conforming travel documents.
public enum MRZSex: Equatable, Sendable {
    case female
    case male
    case unspecified

    public init(characters: [Character]) throws {
        guard characters.count == 1, let character = characters.first else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        self =
            switch character {
            case "M":
                .male
            case "F":
                .female
            case .mrzFillerCharacter:
                .unspecified
            default:
                throw MRZParsingError.invalidElementContent(characters)
            }
    }
}
