import MRTDParser
import Testing

@Suite
struct CustomOutputTypeTests {
    
    @Test func testBAC() throws {
        let input = """
            I<SWE45123456<4196103213499<<<
            6103213M1207253SWE<<<<<<<<<<<2
            SPECIMEN<<SVEN<<<<<<<<<<<<<<<<
            """

        let expectedDocument = MRTDBACPassword(password: "45123456<461032131207253")

        let parsedDocument = try MRTDParser<MRTDBACPassword>().parse(input)
        #expect(parsedDocument == expectedDocument)
    }
}
