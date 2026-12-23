import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Parameters Tests` {

    @Test
    func `a repeated key keeps its place and takes the last value`() throws {
        #expect(try IETF.RFC.`9651`.Item("1;a=1;b=2;a=3").text == "1;a=3;b=2")
    }

    @Test
    func `true is written as the key alone`() throws {
        #expect(try IETF.RFC.`9651`.Item("1; a=?1;  b=?0").text == "1;a;b=?0")
    }

    @Test(
        arguments: [
            ("1;", .end), ("1;A", .character(0x41)), ("1;a=", .end), ("1;a=(1)", .character(0x28)),
            ("1 ;a", .character(0x3B)), ("1;\ta", .character(0x09)), ("1;a =1", .character(0x3D)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.Item(text) }
    }

    @Test
    func `parses 256 parameters`() throws {
        let text = "1" + (0..<256).map { ";k\($0)=\($0)" }.joined()
        let item = try IETF.RFC.`9651`.Item(text)
        #expect(item.parameters.count == 256)
        #expect(item.text == text)
    }
}
