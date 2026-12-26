import Byte
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.BareItem Tests` {

    @Test(
        arguments: [
            ("", .end), ("-", .end), ("-a", .character(0x61)), ("--1", .character(0x2D)),
            ("999999999999999", nil), ("9999999999999999", .range), ("999999999999.999", nil),
            ("9999999999999.9", .range), ("1.2345", .range), ("1.", .end), ("1.a", .character(0x61)),
            ("1.5.4", .character(0x2E)), ("+1", .character(0x2B)),
        ] as [(String, IETF.RFC.`9651`.Error?)]
    )
    func `a number fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error?) {
        Self.check(text, error)
    }

    @Test(
        arguments: [
            ("\"", .end), ("\"a", .end), ("\"\\", .end), ("\"\\a\"", .character(0x61)),
            ("\"\t\"", .character(0x09)), ("\"\u{7F}\"", .character(0x7F)), ("\"é\"", .character(0xC3)), ("'a'", .character(0x27)),
        ] as [(String, IETF.RFC.`9651`.Error?)]
    )
    func `a string fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error?) {
        Self.check(text, error)
    }

    @Test(
        arguments: [
            (":", .end), (":YQ==", .end), (":Y Q==:", .base64), (":YQ\n==:", .base64), (":_-Ah:", .base64),
            (":Y:", .base64), (":=YQ=:", .base64), (":YQ=:", .base64), (":aGVsbG8==:", .base64),
        ] as [(String, IETF.RFC.`9651`.Error?)]
    )
    func `a byte sequence fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error?) {
        Self.check(text, error)
    }

    @Test(arguments: [(":aGVsbG8:", ":aGVsbG8=:"), (":iZ==:", ":iQ==:"), ("::", "::")])
    func `a byte sequence may lack its padding or have nonzero pad bits`(text: String, canonical: String) throws {
        #expect(try IETF.RFC.`9651`.Item(text).text == canonical)
    }

    @Test
    func `parses 16384 octets`() throws {
        let item = IETF.RFC.`9651`.Item(.byteSequence(Array(repeating: Byte(bitPattern: 0xA5), count: 16_384)))
        #expect(try IETF.RFC.`9651`.Item(item.text) == item)
    }

    @Test(
        arguments: [
            ("?", .end), ("?2", .character(0x32)), ("?true", .character(0x74)), ("?10", .character(0x30)),
        ] as [(String, IETF.RFC.`9651`.Error?)]
    )
    func `a boolean fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error?) {
        Self.check(text, error)
    }

    @Test(
        arguments: [
            ("%", .end), ("%a", .character(0x61)), ("%\"", .end), ("%\"a", .end), ("%\"\n\"", .character(0x0A)),
            ("%\"ü\"", .character(0xC3)), ("%\"%", .end), ("%\"%c", .end), ("%\"%C3%bc\"", .character(0x43)),
            ("%\"%c\"", .character(0x22)), ("%\"%cg\"", .character(0x67)), ("%\"%cü\"", .character(0xC3)), ("%\"%c3\"", .utf8), ("%\"%ed%a0%80\"", .utf8), ("%\"%c0%80\"", .utf8),
        ] as [(String, IETF.RFC.`9651`.Error?)]
    )
    func `a display string fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error?) {
        Self.check(text, error)
    }

    @Test(arguments: [
        ("This is intended for display to üsers.", "%\"This is intended for display to %c3%bcsers.\""),
        ("\"100%\"\\\u{0}\u{7F}", "%\"%22100%25%22\\%00%7f\""), ("", "%\"\""), ("👋", "%\"%f0%9f%91%8b\""),
    ])
    func `a display string is percent-encoded in lowercase`(value: String, text: String) throws {
        #expect(IETF.RFC.`9651`.Item(.displayString(value)).text == text)
        #expect(try IETF.RFC.`9651`.Item(text).value == .displayString(value))
    }

    private static func check(_ text: String, _ error: IETF.RFC.`9651`.Error?) {
        let result = Result { () throws(IETF.RFC.`9651`.Error) in try IETF.RFC.`9651`.Item(text) }
        switch result {
        case .success: #expect(error == nil)
        case .failure(let failure): #expect(failure == error)
        }
    }
}
