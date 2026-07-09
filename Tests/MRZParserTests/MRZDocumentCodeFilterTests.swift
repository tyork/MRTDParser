import Testing
import MRZParser

@Suite
struct MRZDocumentCodeFilterTests {

    @Test
    func mustMatch_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch("PA"))
    }

    @Test
    func mustMatch_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch("QA") == false)
    }

    @Test
    func mustMatch_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustMatch(["A"])
        ])
        #expect(filter.isPrefixMatch("PB") == false)
    }

    @Test
    func mustNotBe_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch("PB"))
    }

    @Test
    func mustNotBe_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch("QB") == false)
    }

    @Test
    func mustNotBe_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .mustNotBe(["A"])
        ])
        #expect(filter.isPrefixMatch("PA") == false)
    }

    @Test
    func allowsAnyMRZCharacter_passes() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch("PB"))
    }

    @Test
    func allowsAnyMRZCharacter_fails_firstCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch("QB") == false)
    }

    @Test
    func allowsAnyMRZCharacter_fails_secondCharacter() {
        let filter = MRZDocumentCodeFilter(validPrefixes: [
            "P": .anyValidMRZCharacter
        ])
        #expect(filter.isPrefixMatch("P#") == false)
    }
}
