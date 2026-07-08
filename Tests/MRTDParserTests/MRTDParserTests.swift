import MRTDParser
import Testing

@Suite
struct MRTDParserTests {

    @Test
    func testParse_TD1_Example1() throws {

        let input = """
            I<UTOD231458907<<<<<<<<<<<<<<<
            7408122F1204159UTO<<<<<<<<<<<6
            ERIKSSON<<ANNA<MARIA<<<<<<<<<<
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "I",
            documentNumber: "D23145890",
            dateOfExpiry: .init(year: 12, month: 04, day: 15),
            issuer: "UTO",
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: "UTO",
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: [],
            asBACPassword: "D23145890774081221204159"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_TD1_NormalDocumentNumber_OptionalData() throws {
        let input = """
            I<UTOD231458907ABCDE<<<<<<<<<<
            7408122F1204159UTOFGHIJ<<<<<<7
            ERIKSSON<<ANNA<MARIA<<<<<<<<<<
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "I",
            documentNumber: "D23145890",
            dateOfExpiry: .init(year: 12, month: 04, day: 15),
            issuer: "UTO",
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: "UTO",
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: ["ABCDE", "FGHIJ"],
            asBACPassword: "D23145890774081221204159"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_TD1_LongDocumentNumber() throws {

        let input = """
            IDBEL000001115<7027<<<<<<<<<<<
            9502286F3001064UTO950228998747
            LE<MENUIER<<JENNIFER<ANNE<<<<<
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "ID",
            documentNumber: "000001115702",
            dateOfExpiry: .init(year: 30, month: 01, day: 06),
            issuer: "BEL",
            name: .init(
                primaryIdentifier: "LE MENUIER", secondaryIdentifier: "JENNIFER ANNE",
                isPotentiallyTruncated: false),
            nationality: "UTO",
            sex: .female,
            dateOfBirth: .init(year: 95, month: 02, day: 28),
            optionalData: ["95022899874"],
            asBACPassword: "000001115702795022863001064"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

}
