extension Character {

    enum MRZCharacterASCIIValues {
        static let filler: UInt8 = 60
        static let digitRange: ClosedRange<UInt8> = 48...57
        static let letterRange: ClosedRange<UInt8> = 65...90
    }

    static var mrzFillerCharacter: Character {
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
