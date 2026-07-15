import MRZParsingUtilities

public struct MRTDBACPassword: Sendable, MRTDMRZConvertible, Equatable, CustomStringConvertible {

    public let password: String

    public init(extractions: MRZExtractionCollection<MRTDElementLabel>) throws {
        // Some formats permit a document number to be split across two elements in the MRZ.
        // The full document number, obtained by combining both elements, must be used when
        // computing the BAC. An example can be found in ICAO 9303 pt 11, appendix D.2.
        // The same appendix contains examples of document numbers shorter than 9 characters,
        // where the padding must be included in the number.
        let documentNumber = try extractions.getExactlyOneOf(.documentNumber)
        let documentNumberCheckDigit = try extractions.getExactlyOneOf(.documentNumberCheckDigit)
        let expiryDate = try extractions.getExactlyOneOf(.dateOfExpiry)
        let expiryDateCheckDigit = try extractions.getExactlyOneOf(.dateOfExpiryCheckDigit)
        let birthDate = try extractions.getExactlyOneOf(.dateOfBirth)
        let birthDateCheckDigit = try extractions.getExactlyOneOf(.dateOfBirthCheckDigit)

        let passwordContents: [Character] =
            documentNumber + documentNumberCheckDigit
            + birthDate + birthDateCheckDigit
            + expiryDate + expiryDateCheckDigit

        self.init(password: String(passwordContents))
    }

    public init(password: String) {
        self.password = password
    }

    public var description: String {
        password
    }
}
