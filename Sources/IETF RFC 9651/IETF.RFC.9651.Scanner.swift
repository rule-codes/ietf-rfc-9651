import IETF_RFC_9110

extension IETF.RFC.`9651` {

    public struct Scanner: Sendable {

        public var rest: Substring.UTF8View

        public let edition: Edition

        public init(_ text: some StringProtocol, edition: Edition = .`9651`) {
            rest = Substring(Swift::String(text)).utf8
            self.edition = edition
        }
    }
}

extension IETF.RFC.`9651`.Scanner {

    static func combined(_ lines: [IETF.RFC.`9110`.Field.Value]) -> Swift::String {
        var text = ""
        for index in lines.indices {
            if index > 0 { text += ", " }
            text += lines[index].text
        }
        return text
    }

    static func whole<Value>(
        _ text: Swift::String,
        edition: IETF.RFC.`9651`.Edition = .`9651`,
        _ body: (inout Self) throws(IETF.RFC.`9651`.Error) -> Value
    ) throws(IETF.RFC.`9651`.Error) -> Value {
        var scanner = Self(text, edition: edition)
        let value = try body(&scanner)
        if let byte = scanner.rest.first { throw .character(byte) }
        return value
    }

    static func field<Value>(
        _ text: Swift::String,
        edition: IETF.RFC.`9651`.Edition,
        _ body: (inout Self) throws(IETF.RFC.`9651`.Error) -> Value
    ) throws(IETF.RFC.`9651`.Error) -> Value {
        try whole(text, edition: edition) { scanner throws(IETF.RFC.`9651`.Error) in
            scanner.skipSpaces()
            let value = try body(&scanner)
            scanner.skipSpaces()
            return value
        }
    }
}

extension IETF.RFC.`9651`.Scanner {

    mutating func skipSpaces() {
        while consume(UInt8(ascii: " ")) {}
    }

    private mutating func skipWhitespace() {
        while consume(UInt8(ascii: " ")) || consume(UInt8(ascii: "\t")) {}
    }

    mutating func consume(_ byte: UInt8) -> Bool {
        guard let first = rest.first, first == byte else { return false }
        rest.removeFirst()
        return true
    }

    mutating func next(where isAllowed: (UInt8) -> Bool) throws(IETF.RFC.`9651`.Error) -> UInt8 {
        guard let byte = rest.first else { throw .end }
        guard isAllowed(byte) else { throw .character(byte) }
        rest.removeFirst()
        return byte
    }

    mutating func expect(_ byte: UInt8) throws(IETF.RFC.`9651`.Error) {
        _ = try next { $0 == byte }
    }

    mutating func word(
        first isFirst: (UInt8) -> Bool,
        rest isRest: (UInt8) -> Bool
    ) throws(IETF.RFC.`9651`.Error) -> Swift::String {
        let word = rest
        _ = try next(where: isFirst)
        rest = rest.drop(while: isRest)
        return Swift::String(Substring(word[..<rest.startIndex]))
    }

    mutating func members(_ body: (inout Self) throws(IETF.RFC.`9651`.Error) -> Void) throws(IETF.RFC.`9651`.Error) {
        guard !rest.isEmpty else { return }
        while true {
            try body(&self)
            skipWhitespace()
            guard !rest.isEmpty else { return }
            try expect(UInt8(ascii: ","))
            skipWhitespace()
            guard !rest.isEmpty else { throw .end }
        }
    }
}
