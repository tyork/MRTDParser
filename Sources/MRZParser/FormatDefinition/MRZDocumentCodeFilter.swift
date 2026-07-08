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

    public func isPrefixMatch(_ string: String) -> Bool {
        let prefix = string.prefix(2)
        guard prefix.count == 2,
            let first = prefix.first,
            let second = prefix.last,
            first.isValidMRZCharacter
        else {
            return false
        }

        return switch validPrefixes[first] {
        case .mustMatch(let characters):
            characters.contains(second)
        case .mustNotBe(let characters):
            !characters.contains(second)
        case .anyValidMRZCharacter:
            second.isValidMRZCharacter
        case .none:
            false
        }
    }
}
