extension Character {

    public enum MRZCharacterASCIIValues {
        // The '<' character is used as filler in MRZs.
        public static let filler: UInt8 = 60
        // The digits 0 to 9.
        public static let digitRange: ClosedRange<UInt8> = 48...57
        // The uppercase ASCII letters A to Z.
        public static let letterRange: ClosedRange<UInt8> = 65...90
    }

    public static var mrzFillerCharacter: Character {
        Character(UnicodeScalar(MRZCharacterASCIIValues.filler))
    }

    public var isValidMRZCharacter: Bool {
        guard let asciiValue else { return false }
        switch asciiValue {
        case MRZCharacterASCIIValues.filler,
            MRZCharacterASCIIValues.digitRange,
            MRZCharacterASCIIValues.letterRange:
            return true
        default:
            return false
        }
    }

    public var isMRZFiller: Bool {
        return asciiValue == MRZCharacterASCIIValues.filler
    }
}
