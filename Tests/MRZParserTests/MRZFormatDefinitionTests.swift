import Foundation
import Testing
import MRZParser

private enum TestFieldName: Identifiable, Sendable {
    case documentCode
    case issuingCountry
    case lastName
    case issuingDept
    case issueYear
    case issueMonth
    case issueNumber
    case checkDigit
    case firstNames
    case dateOfBirth
    case gender

    var id: Self {
        self
    }
}

@Suite
struct MRZFormatDefinitionTests {

    @Test
    func extraction() async throws {

        let sampleMRZ = """
            IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
            8806923102858CORINNE<<<<<<<6512068F6
            """

        // Joining all the extracted text together should produce the input mrz
        let extractor = MRZLayout<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: ["I": .mustMatch(["D"])]),
            elementsByLine: [
                [
                    .init(length: 2, label: .documentCode),
                    .init(length: 3, label: .issuingCountry),
                    .init(length: 25, label: .lastName),
                    .init(length: 6, label: nil)
                ],
                [
                    .init(length: 2, label: .issueYear),
                    .init(length: 2, label: .issueMonth),
                    .init(length: 3, label: .issuingDept),
                    .init(length: 5, label: .issueNumber),
                    .init(length: 1, label: .checkDigit),
                    .init(length: 14, label: .firstNames),
                    .init(length: 6, label: .dateOfBirth),
                    .init(length: 1, label: .checkDigit),
                    .init(length: 1, label: .gender),
                    .init(length: 1, label: .checkDigit)
                ],
            ]
        )
        let extractions = try extractor.extract(mrz: [Character](sampleMRZ))
        #expect(try extractions.getExactlyOneOf(.documentCode) == [Character]("ID"))
        #expect(try extractions.getExactlyOneOf(.issuingCountry) == [Character]("FRA"))
        #expect(try extractions.getExactlyOneOf(.lastName) == [Character]("BERTHIER<<<<<<<<<<<<<<<<<"))
        #expect(try extractions.getExactlyOneOf(.issueYear) == [Character]("88"))
        #expect(try extractions.getExactlyOneOf(.issueMonth) == [Character]("06"))
        #expect(try extractions.getExactlyOneOf(.issuingDept) == [Character]("923"))
        #expect(try extractions.getExactlyOneOf(.issueNumber) == [Character]("10285"))
        #expect(try extractions.getExactlyOneOf(.firstNames) == [Character]("CORINNE<<<<<<<"))
        #expect(try extractions.getExactlyOneOf(.dateOfBirth) == [Character]("651206"))
        #expect(try extractions.getExactlyOneOf(.gender) == [Character]("F"))
        #expect(try extractions.getOneOrMoreOf(.checkDigit) == [["8"], ["8"], ["6"]])
    }

    @Test func lineCountDiffers() {

        let extractor = MRZLayout<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: ["A": .mustMatch(["B"])]),
            elementsByLine: [
                [
                    .init(length: 3, label: .documentCode),
                ],
                [
                    .init(length: 3, label: .issuingCountry)
                ]
            ]
        )
        #expect(throws: MRZExtractionError.tooShort) {
            let _ = try extractor.extract(mrz: [Character]("ABFRA"))
        }
    }

    @Test func lineLengthDiffers() {

        let mrz = "ABC"

        let extractor = MRZLayout<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: ["A": .mustMatch(["B"])]),
            elementsByLine: [
                [
                    .init(length: 3, label: .issuingCountry),
                    .init(length: 3, label: .issuingDept)
                ]
            ]
        )
        #expect(throws: MRZExtractionError.tooShort) {
            let _ = try extractor.extract(mrz: [Character](mrz))
        }
    }
}
