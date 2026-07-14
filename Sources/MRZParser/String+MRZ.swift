import Foundation

extension String {

    public init(mrzCharacters: [Character]) throws {
        let trimmed = mrzCharacters.trimming(while: { $0.isMRZFiller })
        guard trimmed.allSatisfy(\.isValidMRZCharacter) else {
            throw MRZParsingError.invalidElementContent(Array(mrzCharacters))
        }
        self.init(Array(trimmed))
    }
}

private extension RandomAccessCollection {

    func trimming(while predicate: (Self.Element) -> Bool) -> Self.SubSequence {
        var firstIndex = startIndex
        while firstIndex < endIndex {
            guard predicate(self[firstIndex]) else {
                break
            }
            let nextIndex = index(after: firstIndex)
            firstIndex = nextIndex
        }
        var lastIndex = endIndex
        while lastIndex > firstIndex {
            let priorIndex = index(before: lastIndex)
            guard predicate(self[priorIndex]) else {
                break
            }
            lastIndex = priorIndex
        }
        return self[firstIndex..<lastIndex]
    }

    func trimmingSuffix(while predicate: (Self.Element) -> Bool) -> Self.SubSequence {
        var lastIndex = endIndex
        while lastIndex > startIndex {
            let priorIndex = index(before: lastIndex)
            guard predicate(self[priorIndex]) else {
                return self[startIndex..<lastIndex]
            }
            lastIndex = priorIndex
        }
        return self[startIndex..<lastIndex]
    }
}
