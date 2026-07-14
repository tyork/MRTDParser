import Foundation

/// Name of the subject of the travel document.
///
/// ICAO represent names as being composed of primary and (optional)
/// secondary identifiers, and allow truncation of names to fit in the
/// available space in the MRZ when needed. Full names are stored in the
/// chip in machine-readable travel documents. Both identifiers can
/// consist of multiple parts, so as to (for example) accommodate
/// multiple family names.
///
/// > All MRZ filler characters in the primary and
/// > secondary identifiers are replaced by spaces
/// > in the `FullName` struct.
public struct MRZFullName: Equatable, Sendable, CustomStringConvertible {
    public let primaryIdentifier: String
    public let secondaryIdentifier: String?

    /// `true` if the name may have been truncated fit in the available space.
    /// `false` if certain that the name was not truncated.
    public let isPotentiallyTruncated: Bool

    public init(
        primaryIdentifier: String,
        secondaryIdentifier: String?,
        isPotentiallyTruncated: Bool
    ) {
        self.primaryIdentifier = primaryIdentifier
        self.secondaryIdentifier = secondaryIdentifier
        self.isPotentiallyTruncated = isPotentiallyTruncated
    }

    public init(characters: [Character]) throws {
        guard characters.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(characters)
        }

        let nameComponents = String(characters)
            .trimmingMRZFiller()
            .components(separatedBy: "<<")

        guard let primary = nameComponents.first else {
            throw MRZParsingError.invalidElementContent(characters)
        }

        guard (1...2).contains(nameComponents.count) else {
            throw MRZParsingError.invalidElementContent(characters)
        }

        self.init(
            primaryIdentifier: primary.replacingFillCharactersInNameComponent(),
            secondaryIdentifier: nameComponents.last?.replacingFillCharactersInNameComponent(),
            isPotentiallyTruncated: characters.last?.isMRZFiller == false
        )
    }

    public var description: String {
        var name = "\(primaryIdentifier) (Primary)"
        if let secondaryIdentifier {
            name += ", \(secondaryIdentifier) (Secondary)"
        }
        if isPotentiallyTruncated {
            name += " (Potentially truncated in MRZ)"
        }
        return name
    }
}

private extension String {

    func replacingFillCharactersInNameComponent() -> Self {
        replacingOccurrences(of: String([Character.mrzFillerCharacter]), with: " ")
    }
}
