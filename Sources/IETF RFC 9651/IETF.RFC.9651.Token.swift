import ASCII
import IETF_RFC_9110

extension IETF.RFC.`9651` {

    @frozen public struct Token: Hashable, Sendable {

        public let text: Swift::String

        public init(_ text: some StringProtocol) throws(Error) {
            self.text = try Scanner.whole(Swift::String(text)) { scanner throws(Error) in try scanner.token() }
        }
    }
}

extension IETF.RFC.`9651`.Token {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        text = try scanner.token()
    }
}

extension IETF.RFC.`9651`.Scanner {

    fileprivate mutating func token() throws(IETF.RFC.`9651`.Error) -> Swift::String {
        try word(
            first: { ASCII.Classification.isLetter($0) || $0 == UInt8(ascii: "*") },
            rest: { IETF.RFC.`9110`.Token.isTchar($0) || $0 == UInt8(ascii: ":") || $0 == UInt8(ascii: "/") }
        )
    }
}
