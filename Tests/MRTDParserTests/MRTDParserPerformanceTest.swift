import MRTDParser
import XCTest

final class MRTDParserPerformanceTest: XCTestCase {

    func testInit() {
        measure {
            for _ in 0..<1000 {
                let _ = MRTDParser<MRTDSummary>()
            }
        }
    }

    func testParsing_StandardDocumentNumber() throws {
        let input = """
            PPLTUKASETA<<VYTAUTAS<<<<<<<<<<<<<<<<<<<<<<<
            00000000<0UTO9204203M220601339204200420<<<24
            """

        let parser = MRTDParser<MRTDSummary>()
        measure {
            for _ in 0..<1000 {
                let _ = try! parser.parse(input)
            }
        }
    }

    func testParsing_LongDocumentNumber() throws {

        let input = """
            IDBEL000001115<7027<<<<<<<<<<<
            9502286F3001064UTO950228998747
            LE<MENUIER<<JENNIFER<ANNE<<<<<
            """

        let parser = MRTDParser<MRTDSummary>()
        measure {
            for _ in 0..<1000 {
                let _ = try! parser.parse(input)
            }
        }
    }

}
