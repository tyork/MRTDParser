public struct MRZEntity: Equatable, Sendable, CustomStringConvertible {

    public typealias Code = String

    /// Valid country/organisation identifiers for travel document issuers and subject nationalities as listed in [ICAO 9303 part 3](https://www.icao.int/sites/default/files/publications/DocSeries/9303_p3_cons_en.pdf),
    /// a superset of [ISO 3166-1 Alpha-3](https://www.iso.org/iso-3166-country-codes.html).
    public static let allCodes: Set<Code> = [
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
        // End of ISO 3166-1
        "ANT", "NTZ",
        // End of ISO-3166-1 legacy codes that may show up on older travel documents
        "D", "GBD", "GBN", "GBO", "GBS", "GBP", "RKS",
        // End of ICAO-9303 country code extensions
        "EUE",
        // End of ISO-3166/MA extension
        "UNO", "UNA", "UNK",
        // End of UN extensions
        "XBA", "XIM", "XCC", "XCE", "XCO", "XEC", "XPO", "XES", "XMP", "XOM",
        "XDC",
        // End of orgs from ICAO-9303
        "XXA", "XXB", "XXC", "XXX",
        // End of codes for persons without defined nationality in ICAO-9303
        "UTO"  // Specimen document
    ]

    public let code: Code

    public init(code: Code) {
        self.code = code
    }

    public init(characters: [Character]) throws {
        let trimmed = String(characters).trimmingMRZFiller()
        guard MRZEntity.allCodes.contains(trimmed) else {
            throw MRZParsingError.invalidElementContent(characters)
        }
        self.init(code: trimmed)
    }

    public var description: String {
        code
    }
}
