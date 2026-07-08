import MRZParser

//
//func rewrite(extraction: Q) -> Q {
//
//    guard extraction.contains(.optionalDataOrDocumentNumberExtension) else { return extraction }
//
//    guard extraction.checkDigit(for: .documentNumber) == "<" else {
//        return extraction.replaceLabel(.optionalDataOrDocumentNumberExtension, with: .optionalData)
//    }
//
//    var newExtraction = extraction
//    newExtraction.replaceCheckDigit(for: .documentNumber, with: nil)
//    let oldContent: String = newExtraction.value(for: .optionalDataOrDocumentNumberExtension)
//    var additionalDocumentNumber = oldContent.prefix(while: { $0 != "<" })
//    let newCheckDigit = String(additionalDocumentNumber.removeLast())
//    newExtraction.replace(.optionalDataOrDocumentNumberExtension, with: [.documentNumber(String(additionalDocumentNumber)), .newCheckDigit(newCheckDigit), .nil(oldContent.count - newCheckDigit.count - additionalDocumentNumber.count) ])
//    newExtraction.
//}

struct MRTDLongDocumentNumberTransformer: MRZExtractionTransformer<MRTDElementLabel> {

    init() {}

    func transform(extractions: [[MRZExtraction<MRTDElementLabel>]], checkDigits: [MRZCheckDigitInputDefinition]) throws -> ([[MRZExtraction<MRTDElementLabel>]], [MRZCheckDigitInputDefinition]) {

        // locate the optionalDataOrDocumentNumberExtension - if there isn't one, return self
        guard let (extensionLine, extensionIndex) = extractions.getLineAndIndex(label: .optionalDataOrDocumentNumberExtension) else {
            // This format doesn't support long document numbers, so no work needed.
            return (extractions, checkDigits)
        }

        // locate the document number field
        guard let (docNumberLine, docNumberIndex) = extractions.getLineAndIndex(label: .documentNumber) else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }

        // locate the check digit covering the document number
        guard docNumberIndex < extractions[docNumberLine].count, extractions[docNumberLine][docNumberIndex+1].label == .checkDigit else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }

        guard extractions[docNumberLine][docNumberIndex+1].text == String([Character.mrzFillerCharacter]) else {
            // Long document number support isn't used in this MRZ so change the label to
            // reflect that
            var transformedToOptional = extractions
            let dualRoleElement = transformedToOptional[extensionLine][extensionIndex]
            transformedToOptional[extensionLine][extensionIndex] = dualRoleElement.changingLabelTo(.optionalData)
            return (transformedToOptional, checkDigits)
        }

        // This MRZ is making use of the long document number support.
        var txExtractions = extractions
        // replace the checkDigit with nil / spacer
        txExtractions[docNumberLine][docNumberIndex+1] = txExtractions[docNumberLine][docNumberIndex+1].changingLabelTo(nil)

        // replace the optionalDataOrDocumentNumberExtension field label with documentNumber
        let extensionElement = txExtractions[extensionLine][extensionIndex]
        // split the new documentNumber field at the last non-filler character, so it is now
        // extra document number, check digit, and nil / spacer.
        var extensionText = extensionElement.text.prefix(while: { !$0.isMRZFiller })
        let newCheckDigit = String(extensionText.removeLast())
        txExtractions[extensionLine][extensionIndex] = .init(text: String(extensionText), label: .documentNumber)
        let newElements: [MRZExtraction<MRTDElementLabel>] = [
            .init(text: newCheckDigit, label: .checkDigit),
            .init(text: String(repeating: Character.mrzFillerCharacter, count: extensionElement.text.count - extensionText.count - 1), label: nil)
        ]
        txExtractions[extensionLine].insert(contentsOf: newElements, at: extensionIndex+1)

        // amend the original document number check digit input range
        let checkDigitIndex = 1
        var segments = checkDigits[checkDigitIndex].segmentsByLine
        segments[extensionLine] = .in([])
        var txCheckDigits = checkDigits
        txCheckDigits[checkDigitIndex] = .init(segmentsByLine: segments)
        return (txExtractions, txCheckDigits)
    }
}

private extension Array<[MRZExtraction<MRTDElementLabel>]> {

    /// This applies long document number logic defined in ICAO 9303 for formats TD1 and TD2.
    /// These formats can represent a document number longer than 9 characters by
    /// It's not of general use for all MRZs.
    func applyingLongDocumentNumberLogic() throws -> Self {

        // locate the optionalDataOrDocumentNumberExtension - if there isn't one, return self
        guard let (extensionLine, extensionIndex) = getLineAndIndex(label: .optionalDataOrDocumentNumberExtension) else {
            // This format doesn't support long document numbers, so no work needed.
            return self
        }

        // locate the document number field
        guard let (docNumberLine, docNumberIndex) = getLineAndIndex(label: .documentNumber) else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }

        // locate the check digit covering the document number
        guard docNumberIndex < self[docNumberLine].count, self[docNumberLine][docNumberIndex+1].label == .checkDigit else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }

        guard self[docNumberLine][docNumberIndex+1].text == String([Character.mrzFillerCharacter]) else {
            // The long document number support isn't used in this MRZ so change the label to
            // reflect that
            var transformedToOptional = self
            let dualRoleElement = transformedToOptional[extensionLine][extensionIndex]
            transformedToOptional[extensionLine][extensionIndex] = dualRoleElement.changingLabelTo(.optionalData)
            return transformedToOptional
        }

        // This MRZ is making use of the long document number support.
        var transformedToLongNumber = self
        // replace the checkDigit with nil / spacer
        transformedToLongNumber[docNumberLine][docNumberIndex+1] = transformedToLongNumber[docNumberLine][docNumberIndex+1].changingLabelTo(nil)

        // replace the optionalDataOrDocumentNumberExtension field label with documentNumber
        let extensionElement = transformedToLongNumber[extensionLine][extensionIndex]
        // split the new documentNumber field at the last non-filler character, so it is now
        // extra document number, check digit, and nil / spacer.
        var extensionText = extensionElement.text.prefix(while: { !$0.isMRZFiller })
        let newCheckDigit = String(extensionText.removeLast())
        transformedToLongNumber[extensionLine][extensionIndex] = .init(text: String(extensionText), label: .documentNumber)
        let newElements: [MRZExtraction<MRTDElementLabel>] = [
            .init(text: newCheckDigit, label: .checkDigit),
            .init(text: String(repeating: Character.mrzFillerCharacter, count: extensionText.count - 1 - extensionElement.text.count), label: nil)
        ]
        transformedToLongNumber[extensionLine].insert(contentsOf: newElements, at: extensionIndex+1)
        // amend the original document number check digit input range

        return transformedToLongNumber
    }

    func getLineAndIndex(label: MRTDElementLabel) -> (Int, Int)? {
        for i in 0..<count {
            for j in 0..<self[i].count where self[i][j].label == label {
                return (i, j)
            }
        }
        return nil
    }
}

private extension MRZExtraction<MRTDElementLabel> {

    func changingLabelTo(_ newLabel: MRTDElementLabel?) -> Self {
        return .init(text: text, label: newLabel)
    }
}

