import Foundation

public struct MRZElementParser {

    public init() {}

    public func parseUnformattedMRZElement(_ string: String) throws -> String {
        guard string.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(string)
        }
        return string.trimmingMRZFiller()
    }

    public func parseSexElement(_ string: String) throws -> MRZSex {
        let characters = string.map({ $0 })
        guard characters.count == 1, let character = characters.first else {
            throw MRZParsingError.invalidElementContent(string)
        }
        return switch character {
        case "M":
            .male
        case "F":
            .female
        case .mrzFillerCharacter:
            .unspecified
        default:
            throw MRZParsingError.invalidElementContent(string)
        }
    }

    public func parseFullNameElement(_ string: String) throws -> MRZFullName {

        let characters = string.map { $0 }
        guard characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(string)
        }

        let nameComponents =
            string
            .trimmingMRZFiller()
            .components(separatedBy: "<<")

        guard let primary = nameComponents.first else {
            throw MRZParsingError.invalidElementContent(string)
        }

        guard (1...2).contains(nameComponents.count) else {
            throw MRZParsingError.invalidElementContent(string)
        }

        return .init(
            primaryIdentifier: formatNameIdentifier(primary),
            secondaryIdentifier: nameComponents.last.map(formatNameIdentifier),
            isPotentiallyTruncated: characters.last?.isMRZFiller == false
        )
    }

    private func formatNameIdentifier(_ identifier: String) -> String {
        return identifier.replacingOccurrences(of: String([Character.mrzFillerCharacter]), with: " ")
    }

    public func parseEntityCodeElement(_ string: String) throws -> String {
        let trimmed = string.trimmingMRZFiller()
        guard MRZEntityCode.allCodes.contains(trimmed) else {
            throw MRZParsingError.unknownIssuerOrNationalityCode(string)
        }
        return trimmed
    }

    public func parseFlexibleDateElement(_ string: String) throws -> MRZFlexibleDate {
        let characters = [Character](string)
        guard characters.count == 6, characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(string)
        }
        let year = Int(String(characters[0...1]))
        let month = Int(String(characters[2...3]))
        let day = Int(String(characters[4...5]))
        return .init(year: year, month: month, day: day)
    }

    public func parseStrictDateElement(_ string: String) throws -> MRZStrictDate {
        let characters = [Character](string)
        guard characters.count == 6, characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(string)
        }
        guard
            let year = Int(String(characters[0...1])),
            let month = Int(String(characters[2...3])),
            let day = Int(String(characters[4...5]))
        else {
            throw MRZParsingError.invalidElementContent(string)
        }
        return .init(year: year, month: month, day: day)
    }
}

private extension String {
    func trimmingMRZFiller() -> Self {
        trimmingCharacters(in: CharacterSet(charactersIn: String([.mrzFillerCharacter])))
    }
}
