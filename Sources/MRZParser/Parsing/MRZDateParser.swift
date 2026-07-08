public struct MRZDateParser {

    public func parse(_ string: String) throws -> MRZFlexibleDate {
        let characters = [Character](string)
        guard characters.count == 6, characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(string)
        }
        let year = Int(String(characters[0...1]))
        let month = Int(String(characters[2...3]))
        let day = Int(String(characters[4...5]))
        return .init(year: year, month: month, day: day)
    }

    public func parse(_ string: String) throws -> MRZStrictDate {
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
