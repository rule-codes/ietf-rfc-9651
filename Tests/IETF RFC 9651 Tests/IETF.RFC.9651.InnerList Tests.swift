import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.InnerList Tests` {

    @Test
    func `extra spaces go and parameters stay at both levels`() throws {
        let list = try IETF.RFC.`9651`.List("(  \"foo\"; a=1;b=2   c );lvl=5")
        #expect(list.text == "(\"foo\";a=1;b=2 c);lvl=5")
        #expect(
            try list.members == [
                .innerList(
                    .init(
                        [
                            .init(.string(.init("foo")), parameters: [.init("a"): .integer(.init(1)), .init("b"): .integer(.init(2))]),
                            .init(.token(.init("c"))),
                        ],
                        parameters: [.init("lvl"): .integer(.init(5))]
                    )
                )
            ]
        )
    }

    @Test(
        arguments: [
            ("(", .end), ("(1", .end), ("(1 ", .end), ("(1\t2)", .character(0x09)), ("(1,2)", .character(0x2C)),
            ("((1))", .character(0x28)), (")", .character(0x29)), ("(\"a\"\"b\")", .character(0x22)),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `fails at each step of its algorithm`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.List(text) }
    }

    @Test
    func `parses 256 items`() throws {
        let text = "(" + (0..<256).map(String.init).joined(separator: " ") + ")"
        #expect(try IETF.RFC.`9651`.List(text).text == text)
    }

    @Test
    func `one member is written without its key, as an item or as an inner list`() throws {
        let dictionary = try IETF.RFC.`9651`.Dictionary("a=1, b=2;x=1;y=2, c=(a   b    c);q, d")
        #expect(dictionary.map(\.value.text) == ["1", "2;x=1;y=2", "(a b c);q", "?1"])
        #expect(IETF.RFC.`9651`.InnerList([], parameters: [.init(unchecked: "created"): .integer(try .init(1))]).text == "();created=1")
    }
}
