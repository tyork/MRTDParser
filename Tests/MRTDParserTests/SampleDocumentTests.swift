import MRTDParser
import Testing

/// Tests using specific national documents as examples. Add more examples here if they are found to cause parsing issues.
@Suite
struct SampleDocumentTests {

    @Test
    func swedenIdentityCard() throws {

        let input = """
            I<SWEXA00000023198208212384<<<
            8208215F2701013SWE<<<<<<<<<<<2
            SPECIMEN<<SVEA<<<<<<<<<<<<<<<<
            """

        let expectedDocument = MRTDSummary(
            documentCode: "I",
            documentNumber: "XA0000002",
            dateOfExpiry: .init(year: 27, month: 01, day: 01),
            issuer: .init(code: "SWE"),
            name: .init(
                primaryIdentifier: "SPECIMEN", secondaryIdentifier: "SVEA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "SWE"),
            sex: .female,
            dateOfBirth: .init(year: 82, month: 08, day: 21),
            optionalData: ["198208212384"],
            asBACPassword: "XA0000002382082152701013"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func latviaDiplomaticPass() throws {

        let input = """
            PDLVAAUDRINA<<VAIRA<<<<<<<<<<<<<<<<<<<<<<<<<
            LD99011660LVA6411183F2811279327707<98976<<54
            """

        let expectedDocument = MRTDSummary(
            documentCode: "PD",
            documentNumber: "LD9901166",
            dateOfExpiry: .init(year: 28, month: 11, day: 27),
            issuer: .init(code: "LVA"),
            name: .init(
                primaryIdentifier: "AUDRINA", secondaryIdentifier: "VAIRA",
                isPotentiallyTruncated: false),
            nationality: .init(code: "LVA"),
            sex: .female,
            dateOfBirth: .init(year: 64, month: 11, day: 18),
            optionalData: ["327707<98976"],
            asBACPassword: "LD9901166064111832811279"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func finlandResidenceDocument() throws {

        let input = """
            I<FIN6217959140<<<<<<<<<<<<<<<
            5001013M2608020XXX<<<<<<<<<<<2
            TRAVELLER<<TREVOR<<<<<<<<<<<<<
            """

        let expectedDocument = MRTDSummary(
            documentCode: "I",
            documentNumber: "621795914",
            dateOfExpiry: .init(year: 26, month: 08, day: 02),
            issuer: .init(code: "FIN"),
            name: .init(
                primaryIdentifier: "TRAVELLER", secondaryIdentifier: "TREVOR",
                isPotentiallyTruncated: false),
            nationality: .init(code: "XXX"),
            sex: .male,
            dateOfBirth: .init(year: 50, month: 01, day: 01),
            optionalData: [],
            asBACPassword: "621795914050010132608020"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func finlandIdentityCard() throws {

        let input = """
            I<FIN5452722704<<<<<<<<<<<<<<<
            5001013M2608020FIN<<<<<<<<<<<4
            MATKAILIJA<<MATTI<<<<<<<<<<<<<
            """

        let expectedDocument = MRTDSummary(
            documentCode: "I",
            documentNumber: "545272270",
            dateOfExpiry: .init(year: 26, month: 08, day: 02),
            issuer: .init(code: "FIN"),
            name: .init(
                primaryIdentifier: "MATKAILIJA", secondaryIdentifier: "MATTI",
                isPotentiallyTruncated: false),
            nationality: .init(code: "FIN"),
            sex: .male,
            dateOfBirth: .init(year: 50, month: 01, day: 01),
            optionalData: [],
            asBACPassword: "545272270450010132608020"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func netherlandsServicePassport() throws {
        // This service passport exercises the personal number check digit logic from
        // ICAO 9303 pt 4 §4.2.2.2
        let input = """
            PONLDDE<BRUIJN<<WILLEKE<LISELOTTE<<<<<<<<<<<
            SPECI20245NLD8003100F3407231<<<<<<<<<<<<<<<6
            """

        let expectedDocument = MRTDSummary(
            documentCode: "PO",
            documentNumber: "SPECI2024",
            dateOfExpiry: .init(year: 34, month: 07, day: 23),
            issuer: .init(code: "NLD"),
            name: .init(
                primaryIdentifier: "DE BRUIJN", secondaryIdentifier: "WILLEKE LISELOTTE",
                isPotentiallyTruncated: false),
            nationality: .init(code: "NLD"),
            sex: .female,
            dateOfBirth: .init(year: 80, month: 03, day: 10),
            optionalData: [],
            asBACPassword: "SPECI2024580031003407231"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func lithuaniaTravelDocument() throws {

        let input = """
            PPLTUKASETA<<VYTAUTAS<<<<<<<<<<<<<<<<<<<<<<<
            00000000<0UTO9204203M220601339204200420<<<24
            """

        let expectedDocument = MRTDSummary(
            documentCode: "PP",
            documentNumber: "00000000",
            dateOfExpiry: .init(year: 22, month: 06, day: 01),
            issuer: .init(code: "LTU"),
            name: .init(
                primaryIdentifier: "KASETA", secondaryIdentifier: "VYTAUTAS",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .male,
            dateOfBirth: .init(year: 92, month: 04, day: 20),
            optionalData: ["39204200420"],
            asBACPassword: "00000000<092042032206013"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func britainDiplomaticPassport() throws {

        let input = """
            PDGBRUK<DIPLOMATIC<SPECIMEN<<ANGELA<ZOE<<<<<
            9993127749GBR9501016F3511303<<<<<<<<<<<<<<08
            """

        let expectedDocument = MRTDSummary(
            documentCode: "PD",
            documentNumber: "999312774",
            dateOfExpiry: .init(year: 35, month: 11, day: 30),
            issuer: .init(code: "GBR"),
            name: .init(
                primaryIdentifier: "UK DIPLOMATIC SPECIMEN", secondaryIdentifier: "ANGELA ZOE",
                isPotentiallyTruncated: false),
            nationality: .init(code: "GBR"),
            sex: .female,
            dateOfBirth: .init(year: 95, month: 01, day: 01),
            optionalData: [],
            asBACPassword: "999312774995010163511303"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func georgiaPassport() throws {

        let input = """
            PPGEOGVARISHVILI<<NIMUSHI<<<<<<<<<<<<<<<<<<<
            00AA003252UTO8001151F350921600000000000<<<02
            """

        let expectedDocument = MRTDSummary(
            documentCode: "PP",
            documentNumber: "00AA00325",
            dateOfExpiry: .init(year: 35, month: 09, day: 21),
            issuer: .init(code: "GEO"),
            name: .init(
                primaryIdentifier: "GVARISHVILI", secondaryIdentifier: "NIMUSHI",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 80, month: 01, day: 15),
            optionalData: ["00000000000"],
            asBACPassword: "00AA00325280011513509216"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func northMacedoniaResidencePermit() throws {

        let input = """
            ILMKDL0000000<70905980475003<<
            8005090F2207087SVK<<<<<<<<<<<8
            SHTERJOVA<HADJIVANGEL<<JORDANA
            """

        let expectedDocument = MRTDSummary(
            documentCode: "IL",
            documentNumber: "L0000000",
            dateOfExpiry: .init(year: 22, month: 07, day: 08),
            issuer: .init(code: "MKD"),
            name: .init(
                primaryIdentifier: "SHTERJOVA HADJIVANGEL", secondaryIdentifier: "JORDANA",
                isPotentiallyTruncated: true),
            nationality: .init(code: "SVK"),
            sex: .female,
            dateOfBirth: .init(year: 80, month: 05, day: 09),
            optionalData: ["0905980475003"],
            asBACPassword: "L0000000<780050902207087"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func northMacedoniaResidencePermit2() throws {

        let input = """
            IFMKDF0000000<50905980475003<<
            8005090F2607089SVK<<<<<<<<<<<2
            SHTERJOVA<HADJIVANGEL<<JORDANA
            """

        let expectedDocument = MRTDSummary(
            documentCode: "IF",
            documentNumber: "F0000000",
            dateOfExpiry: .init(year: 26, month: 07, day: 08),
            issuer: .init(code: "MKD"),
            name: .init(
                primaryIdentifier: "SHTERJOVA HADJIVANGEL", secondaryIdentifier: "JORDANA",
                isPotentiallyTruncated: true),
            nationality: .init(code: "SVK"),
            sex: .female,
            dateOfBirth: .init(year: 80, month: 05, day: 09),
            optionalData: ["0905980475003"],
            asBACPassword: "F0000000<580050902607089"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func belgiumIdentityCard() throws {
        // Exercises the long document number support from ICAO 9303 pt 5 §4.2.2.1 note j
        // and §4.2.4 "Long document number check digit".
        let input = """
            IDBEL000001115<7027<<<<<<<<<<<
            9502286F3001064UTO950228998747
            SPECIMEN<<SPECIMEN<<<<<<<<<<<<
            """

        let expectedDocument = MRTDSummary(
            documentCode: "ID",
            documentNumber: "000001115702",
            dateOfExpiry: .init(year: 30, month: 01, day: 06),
            issuer: .init(code: "BEL"),
            name: .init(
                primaryIdentifier: "SPECIMEN", secondaryIdentifier: "SPECIMEN",
                isPotentiallyTruncated: false),
            nationality: .init(code: "UTO"),
            sex: .female,
            dateOfBirth: .init(year: 95, month: 02, day: 28),
            optionalData: ["95022899874"],
            asBACPassword: "000001115702795022863001064"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }

    @Test
    func swedenIdentityCard2() throws {

        let input = """
            I<SWE45123456<4196103213499<<<
            6103213M1207253SWE<<<<<<<<<<<2
            SPECIMEN<<SVEN<<<<<<<<<<<<<<<<
            """

        let expectedDocument = MRTDSummary(
            documentCode: "I",
            documentNumber: "45123456",
            dateOfExpiry: .init(year: 12, month: 07, day: 25),
            issuer: .init(code: "SWE"),
            name: .init(
                primaryIdentifier: "SPECIMEN", secondaryIdentifier: "SVEN",
                isPotentiallyTruncated: false),
            nationality: .init(code: "SWE"),
            sex: .male,
            dateOfBirth: .init(year: 61, month: 03, day: 21),
            optionalData: ["196103213499"],
            asBACPassword: "45123456<461032131207253"
        )

        let parsedDocument = try MRTDParser<MRTDSummary>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }
}
