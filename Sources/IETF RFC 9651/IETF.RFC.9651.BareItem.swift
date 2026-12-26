import ASCII
public import Byte
import IETF_RFC_4648

extension IETF.RFC.`9651` {

    @frozen public enum BareItem: Hashable, Sendable {
        case integer(Integer)
        case decimal(Decimal)
        case string(String)
        case token(Token)
        case byteSequence([Byte])
        case boolean(Bool)
        case date(Date)
        case displayString(Swift::String)
    }
}

extension IETF.RFC.`9651`.BareItem {

    public var edition: IETF.RFC.`9651`.Edition {
        switch self {
        case .integer, .decimal, .string, .token, .byteSequence, .boolean: .`8941`
        case .date, .displayString: .`9651`
        }
    }
}

extension IETF.RFC.`9651`.BareItem {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        guard let first = scanner.rest.first else { throw .end }
        switch first {
        case UInt8(ascii: "-"), UInt8(ascii: "0")...UInt8(ascii: "9"):
            self = try scanner.number()

        case UInt8(ascii: "\""):
            self = .string(try .init(&scanner))

        case UInt8(ascii: "*"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "a")...UInt8(ascii: "z"):
            self = .token(try .init(&scanner))

        case UInt8(ascii: ":"):
            self = .byteSequence(try scanner.byteSequence())

        case UInt8(ascii: "?"):
            self = .boolean(try scanner.boolean())

        case UInt8(ascii: "@") where scanner.edition == .`9651`:
            self = .date(try .init(&scanner))

        case UInt8(ascii: "%") where scanner.edition == .`9651`:
            self = .displayString(try scanner.displayString())

        default:
            throw .character(first)
        }
    }
}

extension IETF.RFC.`9651`.Scanner {

    mutating func number() throws(IETF.RFC.`9651`.Error) -> IETF.RFC.`9651`.BareItem {
        let sign: Int64 = consume(UInt8(ascii: "-")) ? -1 : 1
        let whole = try digits(limit: 15)
        guard consume(UInt8(ascii: ".")) else { return .integer(try .init(sign &* whole.value)) }
        guard whole.count <= 12 else { throw .range }
        let fraction = try digits(limit: 3)
        let remainder =
            switch fraction.count {
            case 1: fraction.value &* 100
            case 2: fraction.value &* 10
            default: fraction.value
            }
        return .decimal(try .init(thousandths: sign &* (whole.value &* 1000 &+ remainder)))
    }

    private mutating func digits(limit: Int) throws(IETF.RFC.`9651`.Error) -> (value: Int64, count: Int) {
        var value = Int64(try next(where: ASCII.Classification.isDigit) &- UInt8(ascii: "0"))
        var count = 1
        while let byte = rest.first, ASCII.Classification.isDigit(byte) {
            guard count < limit else { throw .range }
            value = value &* 10 &+ Int64(byte &- UInt8(ascii: "0"))
            count += 1
            rest.removeFirst()
        }
        return (value, count)
    }

    fileprivate mutating func boolean() throws(IETF.RFC.`9651`.Error) -> Bool {
        try expect(UInt8(ascii: "?"))
        return try next { $0 == UInt8(ascii: "0") || $0 == UInt8(ascii: "1") } == UInt8(ascii: "1")
    }

    fileprivate mutating func byteSequence() throws(IETF.RFC.`9651`.Error) -> [Byte] {
        try expect(UInt8(ascii: ":"))
        guard let end = rest.firstIndex(of: UInt8(ascii: ":")) else { throw .end }
        let content = Substring(rest[..<end])
        rest = rest[end...].dropFirst()
        guard
            let bytes = IETF.RFC.`4648`.Base64.decode(
                content,
                strictness: .init(rejectWhitespace: true, rejectNonzeroTrailingBits: false),
                padding: .optional
            )
        else { throw .base64 }
        return bytes
    }

    fileprivate mutating func displayString() throws(IETF.RFC.`9651`.Error) -> Swift::String {
        try expect(UInt8(ascii: "%"))
        try expect(UInt8(ascii: "\""))
        var bytes: [UInt8] = []
        while !consume(UInt8(ascii: "\"")) {
            guard consume(UInt8(ascii: "%")) else {
                bytes.append(try next(where: ASCII.Classification.isPrintable))
                continue
            }
            let high = try nibble()
            bytes.append(high << 4 | (try nibble()))
        }
        guard let text = Swift::String(validating: bytes, as: UTF8.self) else { throw .utf8 }
        return text
    }

    private mutating func nibble() throws(IETF.RFC.`9651`.Error) -> UInt8 {
        let byte = try next { !ASCII.Classification.isUppercase($0) }
        let code: ASCII.Code
        do throws(ASCII.Code.Error) {
            code = try ASCII.Code(Byte(bitPattern: byte))
        } catch {
            throw .character(byte)
        }
        guard let value = IETF.RFC.`4648`.Base16.decode(nibble: code) else { throw .character(byte) }
        return value
    }
}

extension IETF.RFC.`9651`.BareItem {

    func append(to output: inout Swift::String) {
        switch self {
        case .integer(let integer):
            integer.append(to: &output)

        case .decimal(let decimal):
            decimal.append(to: &output)

        case .string(let string):
            string.append(to: &output)

        case .token(let token):
            output += token.text

        case .byteSequence(let bytes):
            output += ":"
            output += bytes.base64.encoded()
            output += ":"

        case .boolean(let boolean):
            output += boolean ? "?1" : "?0"

        case .date(let date):
            date.append(to: &output)

        case .displayString(let text):
            output += "%\""
            for byte in text.utf8 {
                if ASCII.Classification.isPrintable(byte), byte != UInt8(ascii: "%"), byte != UInt8(ascii: "\"") {
                    output.append(Character(Unicode.Scalar(byte)))
                } else {
                    output += "%"
                    output += CollectionOfOne(Byte(bitPattern: byte)).hex.encoded(case: .lower)
                }
            }
            output += "\""
        }
    }
}
