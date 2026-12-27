import ASCII

extension IETF.RFC.`9651` {

    @frozen public struct String: Hashable, Sendable {

        public let text: Swift::String

        public init(_ text: some StringProtocol) throws(Error) {
            for byte in text.utf8 where !ASCII.Classification.isPrintable(byte) {
                throw .character(byte)
            }
            self.text = Swift::String(text)
        }

        public init(unchecked text: Swift::String) {
            self.text = text
        }
    }
}

extension IETF.RFC.`9651`.String {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        try scanner.expect(UInt8(ascii: "\""))
        var bytes: [UInt8] = []
        while !scanner.consume(UInt8(ascii: "\"")) {
            guard scanner.consume(UInt8(ascii: "\\")) else {
                bytes.append(try scanner.next(where: ASCII.Classification.isPrintable))
                continue
            }
            bytes.append(try scanner.next { $0 == UInt8(ascii: "\"") || $0 == UInt8(ascii: "\\") })
        }
        try self.init(Swift::String(decoding: bytes, as: UTF8.self))
    }

    func append(to output: inout Swift::String) {
        output += "\""
        for byte in text.utf8 {
            if byte == UInt8(ascii: "\"") || byte == UInt8(ascii: "\\") { output += "\\" }
            output.append(Character(Unicode.Scalar(byte)))
        }
        output += "\""
    }
}
