
/// A six digit date where some of the fields are permitted to be unknown (marked with filler characters).
/// The primary use for this is in birth dates for MRTDs, as sometimes the subject's birth date is partially
/// unknown.
public struct MRZFlexibleDate: Equatable, Sendable, CustomStringConvertible {
    public let year: Int?
    public let month: Int?
    public let day: Int?

    public init(year: Int?, month: Int?, day: Int?) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(characters: [Character]) throws {
        guard characters.count == 6, characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        let year = Int(String(characters[0...1]))
        let month = Int(String(characters[2...3]))
        let day = Int(String(characters[4...5]))
        self.init(year: year, month: month, day: day)
    }

    public var asStrictDate: MRZStrictDate? {
        guard let year, let month, let day else { return nil }
        return .init(year: year, month: month, day: day)
    }

    public var description: String {
        return
            "\(year?.formattedAsTwoDigitDateField ?? "??")-\(month?.formattedAsTwoDigitDateField ?? "??")-\(day?.formattedAsTwoDigitDateField ?? "??")"
    }
}
