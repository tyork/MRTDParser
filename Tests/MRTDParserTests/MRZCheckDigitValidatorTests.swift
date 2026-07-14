import Foundation
import Testing
import MRZParser

private enum TestFieldName: MRZElementLabel {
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
struct MRZCheckDigitValidatorTests {

//    let sampleMRZ = """
//        IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
//        8806923102858CORINNE<<<<<<<6512068F6
//        """.components(separatedBy: .newlines)
//
//    @Test
//    func extraction() async throws {
//
//        let format = MRZFormatDefinition<TestFieldName>(
//            documentCodeFilter: .init(validPrefixes: [:]),
//            elementsByLine: [
//                [
//                    .init(length: 2, label: .documentCode),
//                    .init(length: 3, label: .issuingCountry),
//                    .init(length: 25, label: .lastName),
//                    .init(length: 6, label: nil)
//                ],
//                [
//                    .init(length: 2, label: .issueYear),
//                    .init(length: 2, label: .issueMonth),
//                    .init(length: 3, label: .issuingDept),
//                    .init(length: 5, label: .issueNumber),
//                    .init(length: 1, label: .checkDigit),
//                    .init(length: 14, label: .firstNames),
//                    .init(length: 6, label: .dateOfBirth),
//                    .init(length: 1, label: .checkDigit),
//                    .init(length: 1, label: .gender),
//                    .init(length: 1, label: .checkDigit)
//                ]
//            ],
//            checkDigits: [
//                .init(inputRanges: [
//                    .init(lineNumber: 2, range: 1...12)
//                ]),
//                .init(inputRanges: [
//                    .init(lineNumber: 2, range: 28...33)
//                ]),
//                .init(inputRanges: [
//                    .init(lineNumber: 1, range: 1...36),
//                    .init(lineNumber: 2, range: 1...35)
//                ])
//            ]
//        )
//
//        // TODO: 
////        let extractor = MRZContentExtractor(elementsByLine: format.elementsByLine)
////        let extractions = try extractor.extract(mrzLines: sampleMRZ)
////        let validator = CheckDigitValidator(calculator: ICAOCheckDigitCalculator())
////
////        #expect(validator.verifyCheckDigits(extractions: extractions, checkDigitInputs: format.checkDigits))
//    }
}
