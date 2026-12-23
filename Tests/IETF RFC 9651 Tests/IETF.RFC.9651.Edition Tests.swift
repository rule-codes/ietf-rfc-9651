import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Edition Tests` {

    @Test(arguments: ["1", "1.5", "\"a\"", "a", ":YQ==:", "?1"])
    func `RFC 8941 has six bare items`(text: String) throws {
        let item = try IETF.RFC.`9651`.Item(text, edition: .`8941`)
        #expect(item.value.edition == .`8941`)
        #expect(try item == IETF.RFC.`9651`.Item(text))
    }

    @Test(arguments: [("@1", 0x40), ("%\"a\"", 0x25)] as [(String, UInt8)])
    func `the date and the display string came with RFC 9651`(text: String, byte: UInt8) throws {
        #expect(try IETF.RFC.`9651`.Item(text).value.edition == .`9651`)
        #expect(throws: IETF.RFC.`9651`.Error.character(byte)) { try IETF.RFC.`9651`.Item(text, edition: .`8941`) }
        #expect(throws: IETF.RFC.`9651`.Error.character(byte)) { try IETF.RFC.`9651`.List("a, (b \(text))", edition: .`8941`) }
        #expect(throws: IETF.RFC.`9651`.Error.character(byte)) { try IETF.RFC.`9651`.Dictionary("a;b=\(text)", edition: .`8941`) }
    }
}
