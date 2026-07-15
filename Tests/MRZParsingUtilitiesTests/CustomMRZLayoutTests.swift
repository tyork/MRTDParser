import MRZParsingUtilities
import Testing

@Suite
struct CustomMRZLayoutTests {

    @Test
    func frenchIdentityCardBefore2018() throws {

        // The national ID card wasn't ICAO 9303 conforming
        // before 2018, here's how you might go about parsing
        // such a thing.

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
        }

        struct SampleDocument: Equatable {
            let issuer: MRZEntity

            init(issuer: MRZEntity) {
                self.issuer = issuer
            }

            init(extractions: MRZExtractionCollection<FRIDCardElementLabel>) throws {
                self.init(
                    issuer: try MRZEntity(characters: extractions.getExactlyOneOf(.issuingCountry)))
            }
        }

        let format = MRZFormatDefinition<FRIDCardElementLabel>(
            documentCodeFilter: .init(validPrefixes: ["I": .anyValidMRZCharacter]),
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

        let input: [Character] = .init(
            """
            IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<
            8806923102858CORINNE<<<<<<<6512068F6
            """)

        let layout = MRZLayout<FRIDCardElementLabel>(
            elementsByLine: format.elementsByLine
        )
        #expect(layout.isCompatibleMRZ(input))
        #expect(format.documentCodeFilter.isPrefixMatch(input))

        let expectedDocument = SampleDocument(issuer: .init(code: "FRA"))
        let extractions = try layout.extract(mrz: input)
        let parsedDocument = try SampleDocument(extractions: extractions)
        #expect(parsedDocument == expectedDocument)

        // If you want to enforce check digit validation then take a look at
        // ICAOCheckDigitCalculator.
    }
}
