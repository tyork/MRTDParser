/// Calculate check digit values following the method described in ICAO 9303 pt 3, §4.9.
public struct ICAOCheckDigitCalculator: Sendable {

    public init() {}

    public func calculateCheckDigitValue(characters: [Character]) -> Int? {
        let weights = [7, 3, 1]
        var result = 0
        for index in characters.indices {
            guard let characterValue = characterValueInICAOCheckDigitCalculation(characters[index])
            else {
                return nil
            }
            let weight = weights[index % weights.count]
            let value = weight * characterValue
            result += value
        }
        return result % 10
    }

    private func characterValueInICAOCheckDigitCalculation(_ character: Character) -> Int? {
        guard let asciiValue = character.asciiValue else { return nil }

        return switch asciiValue {
        case Character.MRZCharacterASCIIValues.filler:
            // The filler character has a check value of zero
            0
        case Character.MRZCharacterASCIIValues.letterRange:
            // Capital letters A-Z have a check value starting at 10 and incrementing through the alphabet
            Int(asciiValue - Character.MRZCharacterASCIIValues.letterRange.lowerBound) + 10
        case Character.MRZCharacterASCIIValues.digitRange:
            // Digits are their own check value
            Int(asciiValue - Character.MRZCharacterASCIIValues.digitRange.lowerBound)
        default:
            // Anything else is not a valid MRZ character.
            nil
        }
    }
}
