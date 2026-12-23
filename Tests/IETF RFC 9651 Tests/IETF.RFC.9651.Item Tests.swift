import IETF_RFC_9110
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Item Tests` {

    @Test
    func `discards spaces around the value and nothing else`() throws {
        #expect(try IETF.RFC.`9651`.Item("  5; foo=bar  ").text == "5;foo=bar")
        #expect(throws: IETF.RFC.`9651`.Error.character(0x09)) { try IETF.RFC.`9651`.Item("\t5") }
        #expect(throws: IETF.RFC.`9651`.Error.character(0x09)) { try IETF.RFC.`9651`.Item("5\t") }
        #expect(throws: IETF.RFC.`9651`.Error.character(0x36)) { try IETF.RFC.`9651`.Item("5 6") }
    }

    @Test
    func `an absent field is no item`() {
        #expect(throws: IETF.RFC.`9651`.Error.end) { try IETF.RFC.`9651`.Item([]) }
    }

    @Test
    func `is read from one line and not from two`() throws {
        let line = try IETF.RFC.`9110`.Field.Value("2")
        #expect(try IETF.RFC.`9651`.Item([line]) == IETF.RFC.`9651`.Item(.integer(.init(2))))
        #expect(throws: IETF.RFC.`9651`.Error.character(0x2C)) { try IETF.RFC.`9651`.Item([line, line]) }
    }

    @Test
    func `a value and its parameters are read apart`() throws {
        let item = try IETF.RFC.`9651`.Item("2; foourl=\"https://foo.example.com/\"")
        #expect(item.value == .integer(try .init(2)))
        #expect(item.parameters[try .init("foourl")] == .string(try .init("https://foo.example.com/")))
    }
}
