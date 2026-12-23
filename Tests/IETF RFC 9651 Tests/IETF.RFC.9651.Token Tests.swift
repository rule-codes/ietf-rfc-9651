import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Token Tests` {

    @Test(arguments: ["a", "Z", "*", "foo123/456", "a:b", "a!#$%&'*+-.^_`|~09"])
    func `holds a letter or star and then token characters`(text: String) throws {
        let token = try IETF.RFC.`9651`.Token(text)
        #expect(token.text == text)
        #expect(try IETF.RFC.`9651`.Item(text) == IETF.RFC.`9651`.Item(.token(token)))
    }

    @Test(
        arguments: [
            ("", .end), ("1a", .character(0x31)), (":a", .character(0x3A)), ("a b", .character(0x20)),
            ("a,", .character(0x2C)), ("aé", .character(0xC3)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `refuses any other text`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.Token(text) }
    }

    @Test
    func `parses 512 characters`() throws {
        let text = String(repeating: "a", count: 512)
        #expect(try IETF.RFC.`9651`.Item(text).value == .token(IETF.RFC.`9651`.Token(text)))
    }
}
