import MRZParsingUtilities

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

extension MRZFormatDefinition.DataElement where Label == MRTDElementLabel {

    // MARK: - Fixed length elements

    private static let iso3166CodeLength = 3
    private static let dateLength = 6
    private static let digitLength = 1

    public static let issuer: Self = .init(length: iso3166CodeLength, label: .issuer)
    public static let nationality: Self = .init(length: iso3166CodeLength, label: .nationality)
    public static let documentCode: Self = .init(length: 2, label: .documentCode)
    public static let sex: Self = .init(length: 1, label: .sex)
    public static let dateOfBirth: Self = .init(length: dateLength, label: .dateOfBirth)
    public static let dateOfExpiry: Self = .init(length: dateLength, label: .dateOfExpiry)

    public static let dateOfBirthCheckDigit: Self = .init(
        length: digitLength, label: .dateOfBirthCheckDigit)
    public static let dateOfExpiryCheckDigit: Self = .init(
        length: digitLength, label: .dateOfExpiryCheckDigit)
    public static let documentNumberCheckDigit: Self = .init(
        length: digitLength, label: .documentNumberCheckDigit)
    public static let optionalDataCheckDigit: Self = .init(
        length: digitLength, label: .optionalDataCheckDigit)
    public static let compositeCheckDigit: Self = .init(
        length: digitLength, label: .compositeCheckDigit)

    // MARK: - Variable length elements

    public static func name(length: Int) -> Self {
        .init(length: length, label: .name)
    }

    public static func documentNumber(length: Int) -> Self {
        .init(length: length, label: .documentNumber)
    }

    public static func optionalData(length: Int) -> Self {
        .init(length: length, label: .optionalData)
    }

    public static func optionalDataOrDocumentNumberExtension(length: Int) -> Self {
        .init(length: length, label: .optionalDataOrDocumentNumberExtension)
    }
}
