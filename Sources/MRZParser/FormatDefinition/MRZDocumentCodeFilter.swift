/// A filter to check two letter document type codes found in MRZ formats.
public struct MRZDocumentCodeFilter: Equatable, Sendable {

    /// A restriction on the second character
    public enum SecondCharacterCondition: Equatable, Sendable {
        case mustMatch(Set<Character>)
        case mustNotBe(Set<Character>)
        case anyValidMRZCharacter
    }

    public let validPrefixes: [Character: SecondCharacterCondition]

    public init(validPrefixes: [Character : SecondCharacterCondition]) {
        self.validPrefixes = validPrefixes
    }

    public func isPrefixMatch(_ mrz: [Character]) -> Bool {
        guard mrz.count >= 2 else { return false }
        return switch validPrefixes[mrz[0]] {
        case .mustMatch(let characters):
            characters.contains(mrz[1])
        case .mustNotBe(let characters):
            !characters.contains(mrz[1])
        case .anyValidMRZCharacter:
            mrz[1].isValidMRZCharacter
        case .none:
            false
        }
    }
}
