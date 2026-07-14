import MRZParser
import Testing

/// Tests using specific national documents as examples. Add more examples here if they are found to cause parsing issues.
@Suite
struct SampleMRZTests {

    @Test
    func frenchIdentityCardBefore2018() throws {

        enum FRIDCardElementLabel: MRZElementLabel {
            case documentCode
            case issuingCountry
            case lastName
            case dateOfIssue
            case issuingDepartment
            case orderOfIssue
            case checkDigit
            case otherNames
            case dateOfBirth
            case gender

            var id: Self {
                self
            }
        }

        struct SampleDocument: Equatable {
            let issuer: MRZEntity

            init(extractions: MRZExtractionCollection<FRIDCardElementLabel>) throws {
                issuer = try MRZEntity(characters: extractions.getExactlyOneOf(.documentCode))
            }
        }

        let format = MRZFormatDefinition<FRIDCardElementLabel>(
            documentCodeFilter: .init(validPrefixes: ["I" : .anyValidMRZCharacter]),
            elementsByLine: [
                [
                    .init(length: 2, label: .documentCode),
                    .init(length: 3, label: .issuingCountry),
                    .init(length: 25, label: .lastName),
                    .init(length: 6, label: nil)
                ],
                [
                    .init(length: 4, label: .dateOfIssue),
                    .init(length: 3, label: .issuingDepartment),
                    .init(length: 5, label: .orderOfIssue),
                    .init(length: 1, label: .checkDigit),
                    .init(length: 14, label: .otherNames),
                    .init(length: 6, label: .dateOfBirth),
                    .init(length: 1, label: .checkDigit),
                    .init(length: 1, label: .gender),
                    .init(length: 1, label: .checkDigit)
                ]
            ]
        )
//
//        let checkDigits: [
//            .init(inputRanges: [.init(lineNumber: 2, range: 1...12)]),
//            .init(inputRanges: [.init(lineNumber: 2, range: 28...33)]),
//            .init(inputRanges: [
//                .init(lineNumber: 1, range: 1...36),
//                .init(lineNumber: 2, range: 1...35)
//            ])
//        ]
//
//        let input = """
//            IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
//            8806923102858CORINNE<<<<<<<6512068F6
//            """
//
//        let expectedDocument = SampleDocument(documentCode: .init(code: "ID"))
//
//        let parser = MRZParser<FRIDCardElementLabel>(
//            format: format,
//            layoutTransformer: EmptyTransformer(),
//            checkDigitCalculator: ICAOCheckDigitCalculator(),
//            checkDigitLabel: .checkDigit
//        )
//        let parsedDocument: SampleDocument = try parser.parseMRZ([Character](input))
//        #expect(parsedDocument == expectedDocument)
    }
}
