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
        var lowerBound = extensionElement.range.lowerBound
        let newCheckDigit = String(extensionText.removeLast())
        guard !extensionText.isEmpty else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }
        txExtractions[extensionLine][extensionIndex] = .init(text: String(extensionText), label: .documentNumber, range: lowerBound...(lowerBound + extensionText.count - 1))
        lowerBound += extensionText.count
        let filler = String(repeating: Character.mrzFillerCharacter, count: extensionElement.text.count - extensionText.count - 1)
        let newElements: [MRZExtraction<MRTDElementLabel>] = [
            .init(text: newCheckDigit, label: .checkDigit, range: lowerBound...(lowerBound + 1)),
            .init(text: filler, label: nil, range: (lowerBound + 2)...(lowerBound + 2 + filler.count - 1))
        ]
        txExtractions[extensionLine].insert(contentsOf: newElements, at: extensionIndex+1)

        let originalDocNumberRange = extractions[docNumberLine][docNumberIndex].range
        let extensionDocNumberRange = txExtractions[extensionLine][extensionIndex].range
        // amend the original document number check digit input range
        guard let checkDigitIndex = checkDigits.firstIndex(where: { checkDigitSpec in
            checkDigitSpec.segmentsByLine[docNumberLine].asIndexRanges.contains(originalDocNumberRange)
        })
        else {
            // TODO: better error code
            throw MRZParsingError.noMatchingFormat
        }
        var segments = checkDigits[checkDigitIndex].segmentsByLine
        segments[extensionLine] = .in(segments[extensionLine].asCharacterPositionRanges + [(extensionDocNumberRange.lowerBound+1)...(extensionDocNumberRange.upperBound+1)])
        var txCheckDigits = checkDigits
        txCheckDigits[checkDigitIndex] = .init(segmentsByLine: segments)
        return (txExtractions, txCheckDigits)
    }
}

private extension Array<[MRZExtraction<MRTDElementLabel>]> {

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
        return .init(text: text, label: newLabel, range: range)
    }
}

