import Foundation

extension String {

    public func trimmingMRZFiller() -> Self {
        trimmingCharacters(in: CharacterSet(charactersIn: String([.mrzFillerCharacter])))
    }

    public init(mrzCharacters: [Character]) throws {
        guard mrzCharacters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(mrzCharacters)
        }
        self.init(String(mrzCharacters).trimmingMRZFiller())
    }
}
