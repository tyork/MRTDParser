import Foundation
import MRZParsingUtilities
import Testing

@Suite
struct MRZStrictDateConversionTests {

    @Test
    func testDateOfExpiryAsDate_SameYear_EarlyInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2120, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 20, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == reference.fourDigitYear)
    }

    @Test
    func testDateOfExpiryAsDate_SameYear_MidCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2150, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 50, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == reference.fourDigitYear)
    }

    @Test
    func testDateOfExpiryAsDate_SameYear_LaterInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2180, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 80, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == reference.fourDigitYear)
    }

    @Test
    func testDateOfExpiryAsDate_EarlierYearThanReference_EarlyInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2120, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 10, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2110)
    }

    @Test
    func testDateOfExpiryAsDate_LaterYearThanReference_EarlyInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2120, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 40, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2140)
    }

    @Test
    func testDateOfExpiryAsDate_EarlierYearThanReference_LateInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2180, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 60, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2160)
    }

    @Test
    func testDateOfExpiryAsDate_LaterYearThanReference_LateInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2180, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 95, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2195)
    }

    @Test
    func testDateOfExpiryAsDate_AcrossCenturyBoundary_EarlyInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2103, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 97, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2097)
    }

    @Test
    func testDateOfExpiryAsDate_AcrossCenturyBoundary_LateInCentury() {
        let reference = makeReferenceDate(fourDigitYear: 2190, month: 1, day: 1)
        let parsedDate = getAsDate(
            twoDigitYear: 05, month: 1, day: 1, reference: reference)
        #expect(parsedDate.fourDigitYear == 2205)
    }

    private func getAsDate(twoDigitYear: Int, month: Int, day: Int, reference: Date)
        -> Date
    {
        return MRZStrictDate(year: twoDigitYear, month: month, day: day)
            .asDate(reference)!
    }

    private func makeReferenceDate(fourDigitYear: Int, month: Int, day: Int) -> Date {

        let components = DateComponents(
            calendar: .init(identifier: .gregorian),
            year: fourDigitYear,
            month: month,
            day: day,
            hour: 12
        )
        return components.date!
    }
}

extension Date {

    fileprivate var fourDigitYear: Int {
        return Calendar(identifier: .gregorian).component(.year, from: self)
    }
}
