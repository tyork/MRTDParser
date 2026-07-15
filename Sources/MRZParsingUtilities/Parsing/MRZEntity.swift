/// Anything that's represented by an ISO 3166-1 style three letter code, such as countries,
/// nationalities, and some international organisations.
/// Typically this is of use when representing the document issuer and subject nationality
/// for a travel document or visa.
///
/// > Note that there is one code supported here that's not three letters long, that being
/// > Germany/D.
public struct MRZEntity: Equatable, Sendable, CustomStringConvertible {

    public typealias Code = String

    /// Valid country/organisation identifiers for travel document issuers and subject nationalities as listed in [ICAO 9303 part 3](https://www.icao.int/sites/default/files/publications/DocSeries/9303_p3_cons_en.pdf),
    /// a superset of [ISO 3166-1 Alpha-3](https://www.iso.org/iso-3166-country-codes.html).
    public static let allCodes: Set<Code> = [
        // Active ISO 3166-1 codes
        "ABW", "AFG", "AGO", "AIA", "ALA", "ALB", "AND", "ARE", "ARG", "ARM",
        "ASM", "ATA", "ATF", "ATG", "AUS", "AUT", "AZE", "BDI", "BEL", "BEN",
        "BES", "BFA", "BGD", "BGR", "BHR", "BHS", "BIH", "BLM", "BLR", "BLZ",
        "BMU", "BOL", "BRA", "BRB", "BRN", "BTN", "BVT", "BWA", "CAF", "CAN",
        "CCK", "CHE", "CHL", "CHN", "CIV", "CMR", "COD", "COG", "COK", "COL",
        "COM", "CPV", "CRI", "CUB", "CUW", "CXR", "CYM", "CYP", "CZE", "DEU",
        "DJI", "DMA", "DNK", "DOM", "DZA", "ECU", "EGY", "ERI", "ESH", "ESP",
        "EST", "ETH", "FIN", "FJI", "FLK", "FRA", "FRO", "FSM", "GAB", "GBR",
        "GEO", "GGY", "GHA", "GIB", "GIN", "GLP", "GMB", "GNB", "GNQ", "GRC",
        "GRD", "GRL", "GTM", "GUF", "GUM", "GUY", "HKG", "HMD", "HND", "HRV",
        "HTI", "HUN", "IDN", "IMN", "IND", "IOT", "IRL", "IRN", "IRQ", "ISL",
        "ISR", "ITA", "JAM", "JEY", "JOR", "JPN", "KAZ", "KEN", "KGZ", "KHM",
        "KIR", "KNA", "KOR", "KWT", "LAO", "LBN", "LBR", "LBY", "LCA", "LIE",
        "LKA", "LSO", "LTU", "LUX", "LVA", "MAC", "MAF", "MAR", "MCO", "MDA",
        "MDG", "MDV", "MEX", "MHL", "MKD", "MLI", "MLT", "MMR", "MNE", "MNG",
        "MNP", "MOZ", "MRT", "MSR", "MTQ", "MUS", "MWI", "MYS", "MYT", "NAM",
        "NCL", "NER", "NFK", "NGA", "NIC", "NIU", "NLD", "NOR", "NPL", "NRU",
        "NZL", "OMN", "PAK", "PAN", "PCN", "PER", "PHL", "PLW", "PNG", "POL",
        "PRI", "PRK", "PRT", "PRY", "PSE", "PYF", "QAT", "REU", "ROU", "RUS",
        "RWA", "SAU", "SDN", "SEN", "SGP", "SGS", "SHN", "SJM", "SLB", "SLE",
        "SLV", "SMR", "SOM", "SPM", "SRB", "SSD", "STP", "SUR", "SVK", "SVN",
        "SWE", "SWZ", "SXM", "SYC", "SYR", "TCA", "TCD", "TGO", "THA", "TJK",
        "TKL", "TKM", "TLS", "TON", "TTO", "TUN", "TUR", "TUV", "TWN", "TZA",
        "UGA", "UKR", "UMI", "URY", "USA", "UZB", "VAT", "VCT", "VEN", "VGB",
        "VIR", "VNM", "VUT", "WLF", "WSM", "YEM", "ZAF", "ZMB", "ZWE",
        // Legacy ISO-3166-1 country codes from older travel documents
        "ANT", "NTZ",
        // Extended country codes defined in ICAO 9303
        "D", "GBD", "GBN", "GBO", "GBS", "GBP", "RKS",
        // ISO-3166/MA codes
        "EUE",
        // UN codes
        "UNO", "UNA", "UNK",
        // Other organisation codes defined in ICAO-9303
        "XBA", "XIM", "XCC", "XCE", "XCO", "XEC", "XPO", "XES", "XMP", "XOM",
        "XDC",
        // Codes for persons without established nationality defined in ICAO-9303
        "XXA", "XXB", "XXC", "XXX",
        // Code for specimen document in ICAO 9303
        "UTO"
    ]

    public let code: Code

    public init(code: Code) {
        self.code = code
    }

    public init(characters: [Character]) throws {
        let trimmed = try String(mrzCharacters: characters)
        guard MRZEntity.allCodes.contains(trimmed) else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        self.init(code: trimmed)
    }

    public var description: String {
        code
    }
}
