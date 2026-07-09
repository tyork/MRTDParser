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

        struct SampleDocument: MRZRepresentable<FRIDCardElementLabel>, Equatable {
            let documentCode: String

            init(documentCode: String) {
                self.documentCode = documentCode
            }

            init(extractions: MRZExtractionCollection<FRIDCardElementLabel>) throws {
                let elementParser = MRZElementParser()
                documentCode = try elementParser.parseUnformattedMRZElement(extractions.getExactlyOneOf(.documentCode))
            }
        }

        struct EmptyTransformer: MRZExtractionTransformer<FRIDCardElementLabel> {

            func transform(extractions: [[MRZExtraction<FRIDCardElementLabel>]], checkDigits: [MRZCheckDigitInputDefinition]) throws -> ([[MRZExtraction<FRIDCardElementLabel>]], [MRZCheckDigitInputDefinition]) {
                return (extractions, checkDigits)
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
            ],
            checkDigits: [
                .init(segmentsByLine: [.notUsed, .in([1...12])]),
                .init(segmentsByLine: [.notUsed, .in([28...33])]),
                .init(segmentsByLine: [.in([1...36]), .in([1...35])])
            ]
        )

        let input = """
            IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
            8806923102858CORINNE<<<<<<<6512068F6
            """

        let expectedDocument = SampleDocument(
            documentCode: "ID"
        )

        let parsedDocument: SampleDocument = try MRZParser<FRIDCardElementLabel>(
            format: format,
            transformer: EmptyTransformer(),
            validator: MRZCheckDigitValidator<FRIDCardElementLabel>(calculator: ICAOCheckDigitCalculator(), checkDigitLabel: .checkDigit)
        ).parseMRZ(input.components(separatedBy: .newlines))
        #expect(parsedDocument == expectedDocument)
    }
}
