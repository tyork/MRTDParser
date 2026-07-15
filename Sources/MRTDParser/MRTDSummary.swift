import Foundation
import MRZParsingUtilities

/// A structured model of the information stored in the Machine Readable Zone of a passport or other travel
/// document, made up of data about the document itself (expiry date, issuer, document number, etc) and
/// and the subject of the document (name, date of birth, etc).
public struct MRTDSummary: Equatable, Sendable, CustomStringConvertible, MRTDMRZConvertible {

    /// A two-letter code that identifies the type and subtype of travel document.
    /// Although ICAO restrict the options somewhat, Contracting States have
    /// some control over the second letter in particular and there is no central
    /// list of every type (for now).
    ///
    /// > Passports issued after 2027 will have further restrictions on subtype
    /// > (second character of the code).
    public let documentCode: String

    /// The number uniquely identifying the document within its use case
    /// and issuer. For example, this is the passport number if the MRZ
    /// you're parsing came from a passport.
    ///
    /// > In MRZs with formats that allow extra-long document numbers
    /// > (e.g. TD1-format Belgian national ID cards), this will be the long
    /// > document number combined from several elements of the MRZ.
    public let documentNumber: String

    /// The date the travel document expires (note that for some visas
    /// this field may have a slightly different meaning, such as the date
    /// by which a visa user must leave the issuing state, or the date
    /// by which they must enter).
    public let dateOfExpiry: MRZStrictDate

    /// The entity that issued this travel document as an ISO 3166-1
    /// style three letter code, with ICAO extensions.
    ///
    /// > Some codes may be shorter than three letters.
    public let issuer: MRZEntity

    /// Name of the subject of the travel document.
    public let name: MRZFullName

    /// Nationality of the subject of the travel document.
    public let nationality: MRZEntity

    /// Sex of the subject of the travel document (may be undisclosed).
    public let sex: MRZSex

    /// The date of birth, where known, of the subject of the travel document.
    public let dateOfBirth: MRZFlexibleDate

    /// Additional data the issuer stores in the MRZ, if present. Filler characters
    /// are filtered out; elements will only be included if non-filler characters remain.
    ///
    /// > Some formats permit multiple separate optional data fields - their order
    /// > in the MRZ is retained in this array.
    public let optionalData: [String]

    /// A password suitable for authenticating an NFC connection to an eMRTD
    /// using the Basic Access Control (BAC) protocol.
    public let asBACPassword: String

    public init(
        documentCode: String,
        documentNumber: String,
        dateOfExpiry: MRZStrictDate,
        issuer: MRZEntity,
        name: MRZFullName,
        nationality: MRZEntity,
        sex: MRZSex,
        dateOfBirth: MRZFlexibleDate,
        optionalData: [String],
        asBACPassword: String
    ) {
        self.documentCode = documentCode
        self.documentNumber = documentNumber
        self.dateOfExpiry = dateOfExpiry
        self.issuer = issuer
        self.name = name
        self.nationality = nationality
        self.sex = sex
        self.dateOfBirth = dateOfBirth
        self.optionalData = optionalData
        self.asBACPassword = asBACPassword
    }

    public var description: String {
        """
        Document code: \(documentCode)
        Document number: \(documentNumber)
        Document expiry date: \(dateOfExpiry)
        Document issuer: \(issuer)
        Holder name: \(name)
        Holder nationality: \(nationality)
        Holder date of birth: \(dateOfBirth)
        Holder sex: \(sex)
        \(optionalData.enumerated().map { "Optional issuer data \($0.offset + 1): \($0.element)" }.joined(separator: "\n"))
        BAC password: \(asBACPassword)
        """
    }
}

extension MRTDSummary {

    public init(extractions: MRZExtractionCollection<MRTDElementLabel>) throws {

        let docCode = try extractions.getExactlyOneOf(.documentCode)
        let docNumber = try Array(extractions.getOneOrMoreOf(.documentNumber).joined())
        let docNumberCheckDigit = try extractions.getExactlyOneOf(.documentNumberCheckDigit)
        let dateOfExpiry = try extractions.getExactlyOneOf(.dateOfExpiry)
        let dateOfExpiryCheckDigit = try extractions.getExactlyOneOf(.dateOfExpiryCheckDigit)
        let issuer = try extractions.getExactlyOneOf(.issuer)
        let name = try extractions.getExactlyOneOf(.name)
        let nationality = try extractions.getExactlyOneOf(.nationality)
        let sex = try extractions.getExactlyOneOf(.sex)
        let dateOfBirth = try extractions.getExactlyOneOf(.dateOfBirth)
        let dateOfBirthCheckDigit = try extractions.getExactlyOneOf(.dateOfBirthCheckDigit)
        let optionalData = try extractions.getAllOf(.optionalData)
            .compactMap {
                let asString = try String(mrzCharacters: $0)
                return asString.isEmpty ? nil : asString
            }

        let password: [Character] =
            docNumber + docNumberCheckDigit
            + dateOfBirth + dateOfBirthCheckDigit
            + dateOfExpiry + dateOfExpiryCheckDigit

        self.init(
            documentCode: try String(mrzCharacters: docCode),
            documentNumber: try String(mrzCharacters: docNumber),
            dateOfExpiry: try MRZStrictDate(characters: dateOfExpiry),
            issuer: try MRZEntity(characters: issuer),
            name: try MRZFullName(characters: name),
            nationality: try MRZEntity(characters: nationality),
            sex: try MRZSex(characters: sex),
            dateOfBirth: try MRZFlexibleDate(characters: dateOfBirth),
            optionalData: optionalData,
            asBACPassword: String(password)
        )
    }
}
