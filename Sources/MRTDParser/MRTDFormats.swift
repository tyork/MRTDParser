import MRZParser

public enum MRTDFormats {

    /// TD1 format MRZs are used in many countries' national ID cards.
    /// They're notable vs the other formats for having the ability to represent a longer document
    /// number by combining the document number element with one of the optional data elements.
    /// This happens with Belgian national ID cards, as the national ID number is 11 digits long, more
    /// than the 9 allowed in the document number element. Combining the elements changes their
    /// check digit but **not** the composite check digit.
    static func makeTD1() -> MRZFormatDefinition<MRTDElementLabel> {
        return .init(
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
                    .checkDigit,
                    .optionalDataOrDocumentNumberExtension(length: 15) // TODO: support merging
                ],
                [
                    .dateOfBirth,
                    .checkDigit,
                    .sex,
                    .dateOfExpiry,
                    .checkDigit,
                    .nationality,
                    .optionalData(length: 11),
                    .checkDigit
                ],
                [
                    .name(length: 30)
                ]
            ],
            checkDigits: [
                .init(segmentsByLine: [
                    .in([6...14]), .notUsed, .notUsed // TODO: long doc is 6-14, 16-28
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([1...6]), .notUsed
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([9...14]), .notUsed
                ]),
                .init(segmentsByLine: [
                    .in([6...30]), .in([1...7, 9...15, 19...29]), .notUsed
                ])
            ]
        )
    }

    /// TD2 format is or was used for some countries' national IDs.
    /// It's less common than TD1.
    static func makeTD2() -> MRZFormatDefinition<MRTDElementLabel> {
        return .init(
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
                    .checkDigit,
                    .nationality,
                    .dateOfBirth,
                    .checkDigit,
                    .sex,
                    .dateOfExpiry,
                    .checkDigit,
                    .optionalDataOrDocumentNumberExtension(length: 7), // TODO: support merging
                    .checkDigit
                ]
            ],
            checkDigits: [
                .init(segmentsByLine: [
                    .notUsed, .in([1...9])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([14...19])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([22...27])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([1...10, 14...20, 22...35])
                ])
            ]
        )
    }

    /// TD3 is used for passports.
    static func makeTD3() -> MRZFormatDefinition<MRTDElementLabel> {

        return .init(
            documentCodeFilter: .init(validPrefixes: ["P": .anyValidMRZCharacter]),
            elementsByLine: [
                [
                    .documentCode,
                    .issuer,
                    .name(length: 39)
                ],
                [
                    .documentNumber(length: 9),
                    .checkDigit,
                    .nationality,
                    .dateOfBirth,
                    .checkDigit,
                    .sex,
                    .dateOfExpiry,
                    .checkDigit,
                    .optionalData(length: 14),
                    .checkDigit,
                    .checkDigit
                ]
            ],
            checkDigits: [
                .init(segmentsByLine: [
                    .notUsed, .in([1...9])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([14...19])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([22...27])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([29...42])
                ]),
                .init(segmentsByLine: [
                    .notUsed, .in([1...10, 14...20, 22...43])
                ])
            ])
    }

    /// This is one of the two formats ICAO defines for Machine Readable Visas.
    /// They differ by MRZ line length.
    /// The `expiryDate` element on an MRV may represent the last date the visa is usable
    /// for entry, or the last date by which the holder must have left the issuing state, depending
    /// on the type of visa.
    static func makeMRVA() -> MRZFormatDefinition<MRTDElementLabel> {
        return .init(
            documentCodeFilter: .init(validPrefixes: ["V": .anyValidMRZCharacter]),
            elementsByLine: [
                [
                    .documentCode,
                    .issuer,
                    .name(length: 39)
                ],
                [
                    .documentNumber(length: 9),
                    .checkDigit,
                    .nationality,
                    .dateOfBirth,
                    .checkDigit,
                    .sex,
                    .dateOfExpiry,
                    .checkDigit,
                    .optionalData(length: 16)
                ]
            ],
            checkDigits: [
                .init(segmentsByLine: [.notUsed, .in([1...9])]),
                .init(segmentsByLine: [.notUsed, .in([14...19])]),
                .init(segmentsByLine: [.notUsed, .in([22...27])])
            ]
        )
    }

    /// This is one of the two formats ICAO defines for Machine Readable Visas.
    /// They differ by MRZ line length.
    /// The `expiryDate` element on an MRV may represent the last date the visa is usable
    /// for entry, or the last date by which the holder must have left the issuing state, depending
    /// on the type of visa.
    static func makeMRVB() -> MRZFormatDefinition<MRTDElementLabel> {
        return .init(
            documentCodeFilter: .init(validPrefixes: ["V": .anyValidMRZCharacter]),
            elementsByLine: [
                [
                    .documentCode,
                    .issuer,
                    .name(length: 31)
                ],
                [
                    .documentNumber(length: 9),
                    .checkDigit,
                    .nationality,
                    .dateOfBirth,
                    .checkDigit,
                    .sex,
                    .dateOfExpiry,
                    .checkDigit,
                    .optionalData(length: 8)
                ]
            ],
            checkDigits: [
                .init(segmentsByLine: [.notUsed, .in([1...9])]),
                .init(segmentsByLine: [.notUsed, .in([14...19])]),
                .init(segmentsByLine: [.notUsed, .in([22...27])])
            ]
        )
    }

}
