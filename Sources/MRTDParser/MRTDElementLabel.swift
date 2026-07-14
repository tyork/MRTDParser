import MRZParser

public enum MRTDElementLabel: MRZElementLabel {
    case documentCode
    case documentNumber
    case documentNumberCheckDigit
    case dateOfExpiry
    case dateOfExpiryCheckDigit
    case issuer
    case name
    case nationality
    case sex
    case dateOfBirth
    case dateOfBirthCheckDigit
    case optionalData
    case optionalDataCheckDigit
    case compositeCheckDigit
    case optionalDataOrDocumentNumberExtension

    public var id: Self {
        return self
    }

    public static let checkedElements: [MRTDElementLabel: MRTDElementLabel] = [
        .documentNumber: .documentNumberCheckDigit,
        .dateOfBirth: .dateOfBirthCheckDigit,
        .dateOfExpiry: .dateOfExpiryCheckDigit,
        .optionalData: .optionalDataCheckDigit
    ]
}

// MARK: - factory methods to make the specs a bit more bearable to read

public extension MRZFormatDefinition.DataElement where Label == MRTDElementLabel {

    // MARK: - Fixed length elements

    private static let iso3166CodeLength = 3
    private static let dateLength = 6
    private static let digitLength = 1

    static let issuer: Self = .init(length: iso3166CodeLength, label: .issuer)
    static let nationality: Self = .init(length: iso3166CodeLength, label: .nationality)
    static let documentCode: Self = .init(length: 2, label: .documentCode)
    static let sex: Self = .init(length: 1, label: .sex)
    static let dateOfBirth: Self = .init(length: dateLength, label: .dateOfBirth)
    static let dateOfExpiry: Self = .init(length: dateLength, label: .dateOfExpiry)

    static let dateOfBirthCheckDigit: Self = .init(length: digitLength, label: .dateOfBirthCheckDigit)
    static let dateOfExpiryCheckDigit: Self = .init(length: digitLength, label: .dateOfExpiryCheckDigit)
    static let documentNumberCheckDigit: Self = .init(length: digitLength, label: .documentNumberCheckDigit)
    static let optionalDataCheckDigit: Self = .init(length: digitLength, label: .optionalDataCheckDigit)
    static let compositeCheckDigit: Self = .init(length: digitLength, label: .compositeCheckDigit)

    // MARK: - Variable length elements

    static func name(length: Int) -> Self {
        .init(length: length, label: .name)
    }

    static func documentNumber(length: Int) -> Self {
        .init(length: length, label: .documentNumber)
    }

    static func optionalData(length: Int) -> Self {
        .init(length: length, label: .optionalData)
    }

    static func optionalDataOrDocumentNumberExtension(length: Int) -> Self {
        .init(length: length, label: .optionalDataOrDocumentNumberExtension)
    }
}
