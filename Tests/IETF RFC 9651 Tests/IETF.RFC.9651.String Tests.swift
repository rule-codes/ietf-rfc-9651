import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.String Tests` {

    @Test
    func `holds every printable ASCII character`() throws {
        let text = String(decoding: UInt8(0x20)...0x7E, as: UTF8.self)
        let string = try IETF.RFC.`9651`.String(text)
        #expect(string.text == text)
        #expect(try IETF.RFC.`9651`.Item(IETF.RFC.`9651`.Item(.string(string)).text) == IETF.RFC.`9651`.Item(.string(string)))
    }

    @Test
    func `escapes the quote and the backslash alone`() throws {
        #expect(IETF.RFC.`9651`.Item(.string(try IETF.RFC.`9651`.String(#"a"b\c'"#))).text == #""a\"b\\c'""#)
    }

    @Test(arguments: [("\u{1F}", 0x1F), ("a\u{7F}", 0x7F), ("\t", 0x09), ("\r\n", 0x0D), ("é", 0xC3)] as [(String, UInt8)])
    func `refuses a character outside printable ASCII`(text: String, byte: UInt8) {
        #expect(throws: IETF.RFC.`9651`.Error.character(byte)) { try IETF.RFC.`9651`.String(text) }
    }

    @Test
    func `parses 1024 characters`() throws {
        let text = String(repeating: "a", count: 1024)
        #expect(try IETF.RFC.`9651`.Item("\"\(text)\"").value == .string(IETF.RFC.`9651`.String(text)))
    }

    @Test
    func `a string known to be right is written without a check`() throws {
        #expect(try IETF.RFC.`9651`.String(unchecked: "@method") == IETF.RFC.`9651`.String("@method"))
    }
}
