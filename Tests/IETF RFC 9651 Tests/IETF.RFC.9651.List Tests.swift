import IETF_RFC_9110
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.List Tests` {

    @Test
    func `lines are joined by a comma`() throws {
        let lines = try ["sugar, tea", "rum"].map { try IETF.RFC.`9110`.Field.Value($0) }
        let list = try IETF.RFC.`9651`.List(lines)
        #expect(try list == IETF.RFC.`9651`.List("sugar, tea, rum"))
        #expect(list.text == "sugar, tea, rum")
    }

    @Test
    func `an empty list is no field`() throws {
        #expect(try IETF.RFC.`9651`.List([]) == IETF.RFC.`9651`.List("  "))
        #expect(IETF.RFC.`9651`.List([IETF.RFC.`9651`.Member]()).text == nil)
    }

    @Test
    func `tabs may stand around a comma`() throws {
        #expect(try IETF.RFC.`9651`.List("a\t,\t b").text == "a, b")
    }

    @Test(
        arguments: [
            ("a,", .end), ("a, ", .end), (",a", .character(0x2C)), ("a,,b", .character(0x2C)), ("a b", .character(0x62)),
            ("\ta", .character(0x09)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.List(text) }
    }
}
