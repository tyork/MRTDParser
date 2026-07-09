
/// Indicates all the areas of the MRZ that will be used in a single check digit's calculation.
public struct MRZCheckDigitInputDefinition: Sendable, Equatable {

    /// Counting from 1 as the first character, as MRZ specs usually do.
    public typealias CharacterPosition = Int

    /// Defines the parts of the line in the MRZ contributing to this check digit calculation, if any.
    public enum Line: Sendable, Equatable {
        case notUsed
        case `in`([ClosedRange<CharacterPosition>])

        public var asIndexRanges: [ClosedRange<Int>] {
            return asCharacterPositionRanges.map {
                ($0.lowerBound - 1)...($0.upperBound - 1)
            }
        }

        public var asCharacterPositionRanges: [ClosedRange<CharacterPosition>] {
            return switch self {
            case .notUsed: []
            case .in(let ranges):
                ranges
            }
        }
    }

    public let segmentsByLine: [Line]

    public init(segmentsByLine: [Line]) {
        self.segmentsByLine = segmentsByLine
    }
}
