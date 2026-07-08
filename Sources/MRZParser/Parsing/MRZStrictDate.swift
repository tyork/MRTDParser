import Foundation

public struct MRZStrictDate: Equatable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public var description: String {
        return
            "\(year.formattedAsTwoDigitDateField)-\(month.formattedAsTwoDigitDateField)-\(day.formattedAsTwoDigitDateField)"
    }

    /// Represent as a Foundation `Date` type.
    ///
    /// > This relies on **guessing the century** the document is from using
    /// > current year (from `referenceDate`) to convert the two-digit
    /// > year into four digits.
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
