import MRTDParser
import MRZParser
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
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: [],
            asBACPassword: "D23145890774081221204159"
        )

        let parsedDocument = try MRTDParser().parse(input)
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
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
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
            issuer: .init(code: "BEL"),
            name: .init(
                primaryIdentifier: "LE MENUIER", secondaryIdentifier: "JENNIFER ANNE",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 95, month: 02, day: 28),
            optionalData: ["95022899874"],
            asBACPassword: "000001115702795022863001064"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_TD2_Example1() throws {

        let input = """
            I<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            D231458907UTO7408122F1204159<<<<<<<6
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "I",
            documentNumber: "D23145890",
            dateOfExpiry: .init(year: 12, month: 04, day: 15),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: [],
            asBACPassword: "D23145890774081221204159"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_TD2_LongDocumentNumber() throws {
//        let input = """
//            I<UTOSTEVENSON<<PETER<JOHN<<<<<<<<<<
//            D23145890<UTO3407127M95071227349<<<8
//            """
//       // "D23145890 2734 9 340712 7 950712 2"
//       // "D23145890 7347   340712 2 950712 9"
//
//        let expectedDocument = TravelDocumentSummary(
//            documentCode: "I",
//            documentNumber: "D23145890734",
//            dateOfExpiry: .init(year: 95, month: 07, day: 12),
//            issuer: "UTO",
//            name: .init(
//                primaryIdentifier: "STEVENSON", secondaryIdentifier: "PETER JOHN",
//                isPotentiallyTruncated: false),
//            nationality: "UTO",
//            sex: .male,
//            dateOfBirth: .init(year: 34, month: 07, day: 12),
//            optionalData: [],
//            asBACPassword: "D23145890734934071279507122"
//        )
//        // "D23145890349340712795071227"
//
//        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
//        #expect(parsedDocument == expectedDocument)

        let input = """
            I<UTOSTEVENSON<<PETER<JOHN<<<<<<<<<<
            D23145890<UTO3407127M95071227349<<<8
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "I",
            documentNumber: "D23145890734",
            dateOfExpiry: .init(year: 95, month: 07, day: 12),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "STEVENSON", secondaryIdentifier: "PETER JOHN",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .male,
            dateOfBirth: .init(year: 34, month: 07, day: 12),
            optionalData: [],
            asBACPassword: "D23145890734934071279507122"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_TD3_Example1() throws {

        let input = """
            PPUTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<
            L898902C36UTO7408122F1204159ZE184226B<<<<<10
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "PP",
            documentNumber: "L898902C3",
            dateOfExpiry: .init(year: 12, month: 04, day: 15),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: ["ZE184226B"],
            asBACPassword: "L898902C3674081221204159"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_MRVA_Example1() throws {

        let input = """
            V<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<
            L8988901C4XXX7408122F96121096ZE184226B<<<<<<
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "V",
            documentNumber: "L8988901C",
            dateOfExpiry: .init(year: 96, month: 12, day: 10),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "XXX"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: ["6ZE184226B"],
            asBACPassword: "L8988901C474081229612109"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testParse_MRVB_Example1() throws {

        // The example image of an MRV-B from ICAO 9303 part 7, "Machine Readable Visas", seems to be MRV-A.
        // The diagram in the same appendix showing which fields are where in the MRZ for MRV-B is correct.
        let input = """
            V<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            L8988901C4XXX7408122F96121096ZE18422
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "V",
            documentNumber: "L8988901C",
            dateOfExpiry: .init(year: 96, month: 12, day: 10),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "XXX"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: ["6ZE18422"],
            asBACPassword: "L8988901C474081229612109"
        )

        let parsedDocument: TravelDocumentSummary = try MRTDParser().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func testError_NoMatchingFormat_IncorrectPrefix() async throws {

        let input = """
            ZZUTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            L8988901C4XXX7408122F96121096ZE18422
            """

        #expect(throws: MRTDParserError.noMatchingMRTDFormat) {
            let _: TravelDocumentSummary = try MRTDParser().parse(input)
        }
    }

    @Test
    func testError_NoMatchingFormat_WrongNumberOfLines() async throws {

        let input = """
            V<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            L8988901C4XXX7408122F96121096ZE18422
            <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
            """

        #expect(throws: MRTDParserError.noMatchingMRTDFormat) {
            let _ = try MRTDParser().parse(input)
        }
    }

    @Test
    func testError_InvalidFormat_Name() async throws {

        let input = """
            V<UTO!RIKSSON<<ANNA<MARIA<<<<<<<<<<<
            L8988901C4XXX7408122F96121096ZE18422
            """
        let expectedElementContent = [Character]("!RIKSSON<<ANNA<MARIA<<<<<<<<<<<")

        #expect(throws: MRZParsingError.invalidElementContent(expectedElementContent)) {
            let _ = try MRTDParser().parse(input)
        }
    }

    @Test
    func testError_InvalidFormat_DocumentNumber() async throws {

        let input = """
            V<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            !8988901C<XXX7408122F96121096ZE18422
            """

        #expect(throws: MRZParsingError.invalidElementContent([Character]("!8988901C"))) {
            let _: TravelDocumentSummary = try MRTDParser().parse(input)
        }
    }

    @Test
    func testAsync() async throws {

        let input = """
            I<UTOD231458907<<<<<<<<<<<<<<<
            7408122F1204159UTO<<<<<<<<<<<6
            ERIKSSON<<ANNA<MARIA<<<<<<<<<<
            """

        let expectedDocument = TravelDocumentSummary(
            documentCode: "I",
            documentNumber: "D23145890",
            dateOfExpiry: .init(year: 12, month: 04, day: 15),
            issuer: .init(code: "UTO"),
            name: .init(
                primaryIdentifier: "ERIKSSON", secondaryIdentifier: "ANNA MARIA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 74, month: 08, day: 12),
            optionalData: [],
            asBACPassword: "D23145890774081221204159"
        )

        let parser = MRTDParser()
        let doc: TravelDocumentSummary = try await Task {
            return try parser.parse(input)
        }.value

        #expect(doc == expectedDocument)
    }
}
