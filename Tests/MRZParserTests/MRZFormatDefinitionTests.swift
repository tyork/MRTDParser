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

    let sampleMRZ = """
        IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
        8806923102858CORINNE<<<<<<<6512068F6
        """.components(separatedBy: .newlines)

    @Test
    func extraction() async throws {

        let format = MRZFormatDefinition<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: [:]),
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
                ]
            ], checkDigits: [],
        )

        // Joining all the extracted text together should produce the input mrz
        let extractor = MRZContentExtractor(format: format)
        let extractions = try extractor.extract(mrzLines: sampleMRZ)
        let extractedContentByLine = extractions.map { $0.map(\.text).joined() }
        #expect(extractedContentByLine == sampleMRZ)
    }

    @Test func lineCountDiffers() {

        let format = MRZFormatDefinition<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: [:]),
            elementsByLine: [
                [
                    .init(length: 3, label: .issuingCountry)
                ]
            ],
            checkDigits: []
        )

        let extractor = MRZContentExtractor(format: format)
        #expect(throws: MRZExtractionError.lineCountDiffers) {
            let _ = try extractor.extract(mrzLines: sampleMRZ)
        }
    }

    @Test func lineLengthDiffers() {

        let mrz = ["ABC"]

        let format = MRZFormatDefinition<TestFieldName>(
            documentCodeFilter: .init(validPrefixes: [:]),
            elementsByLine: [
                [
                    .init(length: 3, label: .issuingCountry),
                    .init(length: 3, label: .issuingDept)
                ]
            ],
            checkDigits: []
        )

        let extractor = MRZContentExtractor(format: format)
        #expect(throws: MRZExtractionError.lineLengthDiffers) {
            let _ = try extractor.extract(mrzLines: mrz)
        }
    }
}
