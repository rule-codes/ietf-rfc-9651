import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Scanner Tests` {

    typealias Scanner = IETF.RFC.`9651`.Scanner

    @Test func `each part is read from the start of the text and leaves the rest`() throws {
        var scanner = Scanner("key;a=1.50;b (tok \"s\");c @12, x")
        #expect(try IETF.RFC.`9651`.Key(&scanner).text == "key")
        let parameters = try IETF.RFC.`9651`.Parameters(&scanner)
        #expect(parameters.map(\.key.text) == ["a", "b"])
        #expect(String(Substring(scanner.rest)) == " (tok \"s\");c @12, x")
        scanner.rest.removeFirst()
        let list = try IETF.RFC.`9651`.InnerList(&scanner)
        #expect(list.items == [.init(.token(try .init("tok"))), .init(.string(try .init("s")))])
        #expect(list.parameters.map(\.key.text) == ["c"])
        scanner.rest.removeFirst()
        #expect(try IETF.RFC.`9651`.Date(&scanner).seconds.value == 12)
        #expect(String(Substring(scanner.rest)) == ", x")
    }

    @Test(arguments: [("12a", "a"), ("1.25 ", " "), ("?1;a", ";a"), (":YQ==:,", ","), ("tok/en\"", "\"")])
    func `a bare item ends before the first byte that is not its own`(text: String, rest: String) throws {
        var scanner = Scanner(text)
        _ = try IETF.RFC.`9651`.BareItem(&scanner)
        #expect(String(Substring(scanner.rest)) == rest)
    }

    @Test func `a token, a string, an item and a member are read alike`() throws {
        var scanner = Scanner("a\"b\\\"\"c;d(1 2)")
        #expect(try IETF.RFC.`9651`.Token(&scanner).text == "a")
        #expect(try IETF.RFC.`9651`.String(&scanner).text == "b\"")
        #expect(try IETF.RFC.`9651`.Item(&scanner) == .init("c;d"))
        #expect(try IETF.RFC.`9651`.Member(&scanner) == .innerList(.init([.init("1"), .init("2")])))
        #expect(scanner.rest.isEmpty)
    }

    @Test func `the older edition refuses the date and the display string`() {
        for text in ["@1", "%\"a\""] {
            #expect(throws: IETF.RFC.`9651`.Error.character(text.utf8.first ?? 0)) {
                var scanner = Scanner(text, edition: .`8941`)
                _ = try IETF.RFC.`9651`.BareItem(&scanner)
            }
        }
    }
}
