public struct MRZFlexibleDate: Equatable, Sendable, CustomStringConvertible {
    public let year: Int?
    public let month: Int?
    public let day: Int?

    public init(year: Int?, month: Int?, day: Int?) {
        self.year = year
        self.month = month
        self.day = day
    }

    public var description: String {
        return
            "\(year?.formattedAsTwoDigitDateField ?? "??")-\(month?.formattedAsTwoDigitDateField ?? "??")-\(day?.formattedAsTwoDigitDateField ?? "??")"
    }
}
