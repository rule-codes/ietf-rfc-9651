import IETF_RFC_9110
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Dictionary Tests` {

    @Test
    func `lines are joined by a comma`() throws {
        let lines = try ["foo=1", "bar=2"].map { try IETF.RFC.`9110`.Field.Value($0) }
        #expect(try IETF.RFC.`9651`.Dictionary(lines).text == "foo=1, bar=2")
    }

    @Test
    func `a repeated key keeps its place and takes the last member`() throws {
        #expect(try IETF.RFC.`9651`.Dictionary("a=1;x, b=2, a=(3)").text == "a=(3), b=2")
    }

    @Test
    func `true is written as the key and its parameters`() throws {
        #expect(try IETF.RFC.`9651`.Dictionary("a=?0, b=?1, c=?1; foo=bar").text == "a=?0, b, c;foo=bar")
    }

    @Test
    func `an empty dictionary is no field`() throws {
        #expect(try IETF.RFC.`9651`.Dictionary([IETF.RFC.`9110`.Field.Value]()) == IETF.RFC.`9651`.Dictionary(""))
        #expect(try IETF.RFC.`9651`.Dictionary("").text == nil)
    }

    @Test(
        arguments: [
            ("a=1,", .end), ("a=", .end), ("a=,b", .character(0x2C)), ("=1", .character(0x3D)), ("A=1", .character(0x41)),
            ("a =1", .character(0x3D)), ("a= 1", .character(0x20)), ("a=1 b=2", .character(0x62)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.Dictionary(text) }
    }
}
