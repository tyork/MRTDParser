import MRZParsingUtilities

public struct MRTDFormatDefinition: Sendable, Equatable {

    public struct CharacterRangeReference: Sendable, Equatable {
        public typealias LineNumber = Int
        public typealias CharacterPositionInLine = Int

        public let lineNumber: LineNumber
        public let range: ClosedRange<CharacterPositionInLine>

        public init(lineNumber: LineNumber, range: ClosedRange<CharacterPositionInLine>) {
            self.lineNumber = lineNumber
            self.range = range
        }
    }

    public let documentCodeFilter: MRZDocumentCodeFilter
    public let layout: MRZLayout<MRTDElementLabel>
    public let compositeCheckDigitRanges: [ClosedRange<Int>]

    public init(
        documentCodeFilter: MRZDocumentCodeFilter, layout: MRZLayout<MRTDElementLabel>,
        compositeCheckDigitRanges: [ClosedRange<Int>]
    ) {
        self.documentCodeFilter = documentCodeFilter
        self.layout = layout
        self.compositeCheckDigitRanges = compositeCheckDigitRanges
    }

    public init(
        format: MRZFormatDefinition<MRTDElementLabel>,
        compositeCheckDigitRanges: [CharacterRangeReference]
    ) {
        let layout = MRZLayout<MRTDElementLabel>(elementsByLine: format.elementsByLine)
        let lineOffsets: [Int] = layout.expectedLineLengths.reduce([0]) { offsets, this in
            return offsets + [(offsets.last ?? 0) + this + 1]
        }
        let singleLineCompositeRanges = compositeCheckDigitRanges.map { ref in
            let lineOffset = lineOffsets[ref.lineNumber - 1]
            return (lineOffset + ref.range.lowerBound - 1)...(lineOffset + ref.range.upperBound - 1)
        }
        self.init(
            documentCodeFilter: format.documentCodeFilter, layout: layout,
            compositeCheckDigitRanges: singleLineCompositeRanges)
    }

    public func isCompatibleMRZ(_ mrz: [Character]) -> Bool {
        guard documentCodeFilter.isPrefixMatch(mrz) else { return false }
        return layout.isCompatibleMRZ(mrz)
    }
}
