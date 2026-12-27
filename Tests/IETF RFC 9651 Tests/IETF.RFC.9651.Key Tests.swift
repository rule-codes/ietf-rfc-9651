import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Key Tests` {

    @Test(arguments: ["a", "*", "a_b-c.d*0", String(repeating: "k", count: 64)])
    func `holds a lowercase letter or star and then key characters`(text: String) throws {
        let key = try IETF.RFC.`9651`.Key(text)
        #expect(key.text == text)
        #expect(try IETF.RFC.`9651`.Dictionary(text)[key] == .item(.init(.boolean(true))))
    }

    @Test(
        arguments: [
            ("", .end), ("A", .character(0x41)), ("0", .character(0x30)), ("_", .character(0x5F)),
            ("aB", .character(0x42)), ("a=", .character(0x3D)), ("é", .character(0xC3)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `refuses any other text`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.Key(text) }
    }

    @Test
    func `a key known to be right is written without a check`() throws {
        #expect(try IETF.RFC.`9651`.Key(unchecked: "sha-256") == IETF.RFC.`9651`.Key("sha-256"))
    }
}
