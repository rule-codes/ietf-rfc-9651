extension IETF.RFC.`9651` {

    @frozen public struct Date: Hashable, Sendable {

        public let seconds: Integer

        public init(seconds: Integer) {
            self.seconds = seconds
        }
    }
}

extension IETF.RFC.`9651`.Date {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        try scanner.expect(UInt8(ascii: "@"))
        guard case .integer(let seconds) = try scanner.number() else { throw .character(UInt8(ascii: ".")) }
        self.init(seconds: seconds)
    }

    func append(to output: inout Swift::String) {
        output += "@"
        seconds.append(to: &output)
    }
}
