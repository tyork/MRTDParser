import MRTDParser
import XCTest

final class MRTDParserPerformanceTest: XCTestCase {

    func testInit() {
        measure {
            for _ in 0..<1000 {
                let _ = MRTDParser()
            }
        }
    }

    func testParsing() throws {

//        let input = """
//            IDBEL000001115<7027<<<<<<<<<<<
//            9502286F3001064UTO950228998747
//            LE<MENUIER<<JENNIFER<ANNE<<<<<
//            """
        let input = """
            I<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<
            D231458907UTO7408122F1204159<<<<<<<6
            """

        let parser = MRTDParser()
        measure {
            for _ in 0..<1000 {
                let _ = try! parser.parse(input)
            }
        }
    }

}
