import MRZParsingUtilities

/// Parse a Machine Readable Zone (MRZ) on a passport, national ID card or
/// other document conforming to [ICAO Doc Series 9303](https://www.icao.int/publications/doc-series/doc-9303)
/// into a structured representation.
///
/// Initialise the parser:
/// `let parser = TDMRZParser<MRTDSummary>()`
/// then parse:
/// `let document = try parser.parse(myMRZString)`
/// If you're not interested in parsing most of the fields you can supply a custom type instead of `MRTDSummary`.
/// An example of this is `MRTDBACPassword`.
public struct MRTDParser<Output: MRTDMRZConvertible>: Sendable {

    private let formats: [MRTDFormatDefinition]
    private let calculator: ICAOCheckDigitCalculator

    public init(formats: [MRTDFormatDefinition] = MRTDFormatDefinition.makeAllICAOFormats()) {
        calculator = ICAOCheckDigitCalculator()
        self.formats = formats
    }

    // Extracts the encoded data from the text of a machine readable zone (MRZ) from a passport or
    /// other travel document conforming to ICAO 9303.
    /// > The MRZ can contain only the ascii digits 0-9, capital letters A-Z, and the filler character `<`. This
    /// > function needs the newline characters dividing one line of the MRZ from another to be left in
    /// > the `text` argument as they enable the parser to identify which MRZ format is in use.
    /// - Parameter text: the MRZ to process (including newline characters).
    /// - Returns: An object representing the data encoded by the MRZ.
    public func parse(_ mrz: String) throws -> Output {
        let mrzCharacters = [Character](mrz)
        let format = try getFormat(mrzCharacters)
        guard try evaluateCompositeCheckDigit(mrzCharacters, format: format) else {
            throw MRTDParserError.inconsistentCompositeCheckDigit
        }
        let extractions = try format.layout.extract(mrz: mrzCharacters)
            .applyingLongDocumentNumberSupport(format: format)
        guard try evaluateElementCheckDigits(extractions: extractions) else {
            throw MRTDParserError.inconsistentCheckDigits
        }
        return try Output(extractions: extractions)
    }

    private func getFormat(_ mrzCharacters: [Character]) throws -> MRTDFormatDefinition {
        guard let format = formats.first(where: { $0.isCompatibleMRZ(mrzCharacters) }) else {
            throw MRTDParserError.noMatchingMRTDFormat
        }
        return format
    }

    private func evaluateElementCheckDigits(extractions: MRZExtractionCollection<MRTDElementLabel>)
        throws -> Bool
    {
        for (checkedElementLabel, checkDigitLabel) in MRTDElementLabel.checkedElements {
            guard
                // Order here matters - if there are no relevant check digits then we don't care how many instances of the checked element there may be.
                // Used for long document number support when we end up with two optional fields but no check digit for them.
                let checkDigit = try extractions.getZeroOrOneOf(checkDigitLabel),
                let checkedElement = try extractions.getZeroOrOneOf(checkedElementLabel)
            else {
                continue
            }

            if checkDigitLabel == .optionalDataCheckDigit, checkedElement.allSatisfy(\.isMRZFiller),
                checkDigit == [Character.mrzFillerCharacter] || checkDigit == ["0"]
            {
                // Supports ICAO 9303 pt 4, §4.2.2.2; check digit for the personal number field may be zero or filler if the personal number
                // is all filler characters.
                continue
            }

            let calculatedValue = calculator.calculateCheckDigitValue(characters: checkedElement)
            let parsedValue = Int(String(checkDigit))
            guard parsedValue == calculatedValue else {
                // Early exit as the check digits do not match.
                return false
            }
        }
        return true
    }

    private func evaluateCompositeCheckDigit(
        _ mrzCharacters: [Character], format: MRTDFormatDefinition
    ) throws -> Bool {
        guard
            let expressedValue = format
                .layout
                .elements
                .compactMap({
                    $0.label == .compositeCheckDigit ? Int(String(mrzCharacters[$0.range])) : nil
                }).first
        else {
            return true
        }
        let calculatedValue = try calculateCompositeCheckDigit(mrzCharacters, format: format)
        return expressedValue == calculatedValue
    }

    private func calculateCompositeCheckDigit(
        _ mrzCharacters: [Character], format: MRTDFormatDefinition
    ) throws -> Int {
        let checkContent = format.compositeCheckDigitRanges.flatMap {
            mrzCharacters[$0]
        }
        guard let checkDigit = calculator.calculateCheckDigitValue(characters: checkContent) else {
            throw MRZParsingError.invalidElementContent(checkContent)
        }
        return checkDigit
    }
}

// MARK: Extended document number element handling

extension MRZExtractionCollection<MRTDElementLabel> {

    /// Resolve `optionalDataOrDocumentNumberExtension` by merging its content into the `documentNumber` element (if that element is truncated) or by converting it to an  `optionalData` element. `documentNumber` must exist or the method will throw.
    ///
    /// Supports long document numbers (more than 9 characters) offered by the TD1 and TD2 formats.
    /// The `optionalDataOrDocumentNumberExtension` element permits longer document numbers than can fit in the
    /// `documentNumber` element. If the `documentNumber` is truncated (indicated by its check digit being a filler character)
    /// then any content in `optionalDataOrDocumentNumberExtension` represents the second part of the document
    /// number. If `documentNumber` isn't truncated, then `optionalDataOrDocumentNumberExtension` is an
    /// `optionalData` element, with no relation to `documentNumber`.
    fileprivate func applyingLongDocumentNumberSupport(format: MRTDFormatDefinition) throws -> Self
    {
        guard let dualRoleText = try getZeroOrOneOf(.optionalDataOrDocumentNumberExtension) else {
            // The underlying MRZ format doesn't offer long document number support (good!).
            return self
        }
        guard try getZeroOrOneOf(.documentNumberCheckDigit) == [Character.mrzFillerCharacter] else {
            // Although the format supports long document numbers, this extraction doesn't make use of it.
            // Re-label the dual role field so it's an additional piece of optional text.
            return try transformingDualRoleElementToOptionalData(
                dualRoleText, layout: format.layout)
        }
        // This extraction is making use of long document number support as defined in ICAO 9303.
        return try transformingDualRoleElementToDocumentNumberExtension(dualRoleText)
    }

    private func transformingDualRoleElementToOptionalData(
        _ newOptionalData: [Character], layout: MRZLayout<MRTDElementLabel>
    ) throws -> Self {
        var newTextByLabel = textByLabel
        var allOptionalData = newTextByLabel[.optionalData, default: []]
        if !allOptionalData.isEmpty {
            var insertionIndex = 0
            for element in layout.elements {
                if element.label == .optionalData {
                    insertionIndex += 1
                } else if element.label == .optionalDataOrDocumentNumberExtension {
                    break
                }
            }
            allOptionalData.insert(newOptionalData, at: insertionIndex)
        } else {
            allOptionalData.append(newOptionalData)
        }
        newTextByLabel[.optionalData] = allOptionalData
        newTextByLabel[.optionalDataOrDocumentNumberExtension] = nil
        return .init(textByLabel: newTextByLabel)
    }

    private func transformingDualRoleElementToDocumentNumberExtension(_ extensionText: [Character])
        throws -> Self
    {

        var extensionText = extensionText.prefix(while: { !$0.isMRZFiller })
        guard !extensionText.isEmpty else {
            throw MRTDParserError.longDocumentNumberInvalidExtension
        }
        // The new document check digit is the last non-filler character in the extension field.
        let newDocNumberCheckDigit = extensionText.removeLast()
        // Update document number, check digit, and remove the old dual role field.
        var newTextByLabel = textByLabel
        newTextByLabel[.documentNumber] = [try getExactlyOneOf(.documentNumber) + extensionText]
        newTextByLabel[.documentNumberCheckDigit] = [[newDocNumberCheckDigit]]
        newTextByLabel[.optionalDataOrDocumentNumberExtension] = nil
        return .init(textByLabel: newTextByLabel)
    }
}
