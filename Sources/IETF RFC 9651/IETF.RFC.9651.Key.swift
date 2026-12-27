import ASCII

extension IETF.RFC.`9651` {

    @frozen public struct Key: Hashable, Sendable {

        public let text: Swift::String

        public init(_ text: some StringProtocol) throws(Error) {
            self.text = try Scanner.whole(Swift::String(text)) { scanner throws(Error) in try scanner.key() }
        }

        public init(unchecked text: Swift::String) {
            self.text = text
        }
    }
}

extension IETF.RFC.`9651`.Key {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        text = try scanner.key()
    }
}

extension IETF.RFC.`9651`.Scanner {

    fileprivate mutating func key() throws(IETF.RFC.`9651`.Error) -> Swift::String {
        try word(
            first: { ASCII.Classification.isLowercase($0) || $0 == UInt8(ascii: "*") },
            rest: { byte in
                switch byte {
                case UInt8(ascii: "_"), UInt8(ascii: "-"), UInt8(ascii: "."), UInt8(ascii: "*"): true
                default: ASCII.Classification.isLowercase(byte) || ASCII.Classification.isDigit(byte)
                }
            }
        )
    }
}
