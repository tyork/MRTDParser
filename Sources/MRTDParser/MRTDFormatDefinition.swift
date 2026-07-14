import MRZParser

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

    public let layout: MRZLayout<MRTDElementLabel>
    public let compositeCheckDigitRanges: [ClosedRange<Int>]

    public init(layout: MRZLayout<MRTDElementLabel>, compositeCheckDigitRanges: [ClosedRange<Int>]) {
        self.layout = layout
        self.compositeCheckDigitRanges = compositeCheckDigitRanges
    }

    public init(format: MRZFormatDefinition<MRTDElementLabel>, compositeCheckDigitRanges: [CharacterRangeReference]) {
        let layout = MRZLayout<MRTDElementLabel>(
            documentCodeFilter: format.documentCodeFilter,
            elementsByLine: format.elementsByLine
        )
        let lineOffsets: [Int] = layout.expectedLineLengths.reduce([0]) { offsets, this in
            return offsets + [(offsets.last ?? 0) + this + 1]
        }
        let singleLineCompositeRanges = compositeCheckDigitRanges.map { ref in
            let lineOffset = lineOffsets[ref.lineNumber - 1]
            return (lineOffset+ref.range.lowerBound - 1)...(lineOffset+ref.range.upperBound - 1)
        }
        self.init(layout: layout, compositeCheckDigitRanges: singleLineCompositeRanges)
    }
}
