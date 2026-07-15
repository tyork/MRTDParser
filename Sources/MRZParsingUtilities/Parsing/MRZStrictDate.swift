import Foundation

/// A six digit date where year month and day are guaranteed to be known, unlike MRZFlexibleDate.
/// Usually safe to represent the expiry date of a travel document or visa with this type.
public struct MRZStrictDate: Equatable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(characters: [Character]) throws {
        guard characters.count == 6, characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        guard
            let year = Int(String(characters[0...1])),
            let month = Int(String(characters[2...3])),
            let day = Int(String(characters[4...5]))
        else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        self.init(year: year, month: month, day: day)
    }

    public var description: String {
        return
            "\(year.formattedAsTwoDigitDateField)-\(month.formattedAsTwoDigitDateField)-\(day.formattedAsTwoDigitDateField)"
    }

    /// Represent as a Foundation `Date` type.
    ///
    /// > This relies on **guessing the century** the document is from using
    /// > current year (from `referenceDate`) to convert the two-digit
    /// > year into four digits. **Use cautiously**. If ICAO had meant us to
    /// > know what year anything really was, they'd have used four digit years.
    public func asDate(_ referenceDate: Date = Date()) -> Date? {

        // The two digit year in ICAO specs is assumed to be gregorian.
        let calendar = Calendar(identifier: .gregorian)
        let referenceYear = calendar.component(.year, from: referenceDate)
        let referenceTwoDigitYear = referenceYear % 100
        let referenceHundredYears = referenceYear / 100

        var components = DateComponents(calendar: calendar)
        components.year =
            switch (year < 50, referenceTwoDigitYear < 50) {
            case (false, false), (true, true):
                year + referenceHundredYears * 100
            case (false, true):
                year + (referenceHundredYears - 1) * 100
            case (true, false):
                year + (referenceHundredYears + 1) * 100
            }
        components.month = month
        components.day = day
        components.hour = 12  // avoid most (all?) DST issues
        return components.date
    }
}
