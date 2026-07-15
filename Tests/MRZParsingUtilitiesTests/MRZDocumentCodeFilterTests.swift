import MRZParsingUtilities
import Testing

@Suite
struct MRZDocumentCodeFilterTests {

    @Test
    func mustMatch_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("PA")))
    }

    @Test
    func mustMatch_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("QA")) == false)
    }

    @Test
    func mustMatch_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("PB")) == false)
    }

    @Test
    func mustNotBe_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("PB")))
    }

    @Test
    func mustNotBe_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("QB")) == false)
    }

    @Test
    func mustNotBe_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch([Character]("PA")) == false)
    }

    @Test
    func allowsAnyMRZCharacter_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch([Character]("PB")))
    }

    @Test
    func allowsAnyMRZCharacter_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch([Character]("QB")) == false)
    }

    @Test
    func allowsAnyMRZCharacter_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch([Character]("P#")) == false)
    }
}
