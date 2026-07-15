import MRZParsingUtilities

extension MRTDFormatDefinition {

    public static func makeAllICAOFormats() -> [Self] {
        [
            .makeTD1(),
            .makeTD2(),
            .makeTD3(),
            .makeMRVA(),
            .makeMRVB()
        ]
    }

    /// TD1 format MRZs are used in many countries' national ID cards.
    /// They're notable for having the ability to represent a longer document number by combining
    /// the document number element with one of the optional data elements.
    /// This happens with Belgian national ID cards, as the national ID number is 11 digits long, more
    /// than the 9 allowed in the document number element. Combining the elements changes their
    /// check digits.
    public static func makeTD1() -> Self {
        .init(
            format: .init(
                // Spec says we should reject a document code of AC except for crew member certificates
                // - but we might be parsing such a certificate, so must allow it.
                documentCodeFilter: .init(validPrefixes: [
                    "A": .mustNotBe(["V"]),
                    "C": .mustNotBe(["V"]),
                    "I": .mustNotBe(["V"])
                ]),
                elementsByLine: [
                    [
                        .documentCode,
                        .issuer,
                        .documentNumber(length: 9),
                        .documentNumberCheckDigit,
                        .optionalDataOrDocumentNumberExtension(length: 15)
                    ],
                    [
                        .dateOfBirth,
                        .dateOfBirthCheckDigit,
                        .sex,
                        .dateOfExpiry,
                        .dateOfExpiryCheckDigit,
                        .nationality,
                        .optionalData(length: 11),
                        .compositeCheckDigit
                    ],
                    [
                        .name(length: 30)
                    ]
                ]
            ),
            compositeCheckDigitRanges: [
                .init(lineNumber: 1, range: 6...30),
                .init(lineNumber: 2, range: 1...7),
                .init(lineNumber: 2, range: 9...15),
                .init(lineNumber: 2, range: 19...29)
            ]
        )
    }

    /// TD2 format is or was used for some countries' national IDs.
    /// It's less common than TD1. As with TD1, it can represent long document numbers
    /// by allowing additional characters to be stored in an optional data field.
    public static func makeTD2() -> Self {
        .init(
            format: .init(
                documentCodeFilter: .init(validPrefixes: [
                    "A": .mustNotBe(["C", "V"]),
                    "C": .mustNotBe(["V"]),
                    "I": .mustNotBe(["V"])
                ]),
                elementsByLine: [
                    [
                        .documentCode,
                        .issuer,
                        .name(length: 31)
                    ],
                    [
                        .documentNumber(length: 9),
                        .documentNumberCheckDigit,
                        .nationality,
                        .dateOfBirth,
                        .dateOfBirthCheckDigit,
                        .sex,
                        .dateOfExpiry,
                        .dateOfExpiryCheckDigit,
                        .optionalDataOrDocumentNumberExtension(length: 7),
                        .compositeCheckDigit
                    ]
                ]
            ),
            compositeCheckDigitRanges: [
                .init(lineNumber: 2, range: 1...10),
                .init(lineNumber: 2, range: 14...20),
                .init(lineNumber: 2, range: 22...35)
            ]
        )
    }

    /// TD3 is used for passports.
    /// Unlike TD1 and TD2, the optional data field has an associated check digit.
    /// If the optional data field is not used, then its check digit can be zero or
    /// the filler character.
    public static func makeTD3() -> Self {
        .init(
            format: .init(
                documentCodeFilter: .init(validPrefixes: ["P": .anyValidMRZCharacter]),
                elementsByLine: [
                    [
                        .documentCode,
                        .issuer,
                        .name(length: 39)
                    ],
                    [
                        .documentNumber(length: 9),
                        .documentNumberCheckDigit,
                        .nationality,
                        .dateOfBirth,
                        .dateOfBirthCheckDigit,
                        .sex,
                        .dateOfExpiry,
                        .dateOfExpiryCheckDigit,
                        .optionalData(length: 14),
                        .optionalDataCheckDigit,
                        .compositeCheckDigit
                    ]
                ]
            ),
            compositeCheckDigitRanges: [
                .init(lineNumber: 2, range: 1...10),
                .init(lineNumber: 2, range: 14...20),
                .init(lineNumber: 2, range: 22...43)
            ]
        )
    }

    /// This is one of the two formats ICAO defines for Machine Readable Visas.
    /// They differ by MRZ line length.
    /// The `expiryDate` element on an MRV may represent the last date the visa is usable
    /// for entry, or the last date by which the holder must have left the issuing state, depending
    /// on the type of visa.
    public static func makeMRVA() -> Self {
        .init(
            format: .init(
                documentCodeFilter: .init(validPrefixes: ["V": .anyValidMRZCharacter]),
                elementsByLine: [
                    [
                        .documentCode,
                        .issuer,
                        .name(length: 39)
                    ],
                    [
                        .documentNumber(length: 9),
                        .documentNumberCheckDigit,
                        .nationality,
                        .dateOfBirth,
                        .dateOfBirthCheckDigit,
                        .sex,
                        .dateOfExpiry,
                        .dateOfExpiryCheckDigit,
                        .optionalData(length: 16)
                    ]
                ]
            ),
            compositeCheckDigitRanges: []
        )
    }

    /// This is one of the two formats ICAO defines for Machine Readable Visas.
    /// They differ by MRZ line length.
    /// The `expiryDate` element on an MRV may represent the last date the visa is usable
    /// for entry, or the last date by which the holder must have left the issuing state, depending
    /// on the type of visa.
    public static func makeMRVB() -> Self {
        .init(
            format: .init(
                documentCodeFilter: .init(validPrefixes: ["V": .anyValidMRZCharacter]),
                elementsByLine: [
                    [
                        .documentCode,
                        .issuer,
                        .name(length: 31)
                    ],
                    [
                        .documentNumber(length: 9),
                        .documentNumberCheckDigit,
                        .nationality,
                        .dateOfBirth,
                        .dateOfBirthCheckDigit,
                        .sex,
                        .dateOfExpiry,
                        .dateOfExpiryCheckDigit,
                        .optionalData(length: 8)
                    ]
                ]
            ),
            compositeCheckDigitRanges: []
        )
    }
}
