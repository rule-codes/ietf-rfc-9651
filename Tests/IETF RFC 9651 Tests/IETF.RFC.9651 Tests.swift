import Byte
import Foundation
import IETF_RFC_4648
import IETF_RFC_8259
import IETF_RFC_9110
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651 Tests` {

    static let refused: Set<String> = ["partially padded", "extra padding"]

    @Test(arguments: [
        ("binary", 17), ("boolean", 12), ("date", 17), ("dictionary", 26), ("display-string", 27), ("examples", 21),
        ("item", 5), ("key-generated", 640), ("large-generated", 11), ("list", 11), ("listlist", 12),
        ("number", 44), ("number-generated", 193), ("param-dict", 15), ("param-list", 21), ("param-listlist", 3),
        ("string", 14), ("string-generated", 256), ("token", 6), ("token-generated", 256),
    ])
    func `parses and serialises as the shared suite of the working group says`(file: String, count: Int) throws {
        let cases = try Self.cases(file)
        #expect(cases.count == count)
        for test in cases {
            let name = try #require(test["name"]?.string)
            let raw = try Self.strings(#require(test["raw"]))
            let lines = raw.map(IETF.RFC.`9110`.Field.Value.init(unchecked:))
            let type = try #require(test["header_type"]?.string)
            if test["must_fail"]?.bool == true || Self.refused.contains(name) {
                #expect(throws: IETF.RFC.`9651`.Error.self, "\(name)") { try Self.parse(lines, as: type) }
                continue
            }
            let expected = try Self.value(#require(test["expected"]), as: type)
            #expect(try Self.parse(lines, as: type) == expected, "\(name)")
            let canonical = try test["canonical"].map(Self.strings) ?? raw
            let text = Self.text(expected)
            #expect(text.map { [$0] } ?? [] == canonical, "\(name)")
            if let text {
                #expect(try Self.parse([.init(text)], as: type) == expected, "\(name)")
            }
        }
    }

    @Test(arguments: [("key-generated", 380), ("number", 17), ("string-generated", 33), ("token-generated", 125)])
    func `serialises or refuses as the shared suite of the working group says`(file: String, count: Int) throws {
        let cases = try Self.cases("serialisation-tests/\(file)")
        #expect(cases.count == count)
        for test in cases {
            let name = try #require(test["name"]?.string)
            let type = try #require(test["header_type"]?.string)
            let expected = try #require(test["expected"])
            if test["must_fail"]?.bool == true {
                #expect(throws: IETF.RFC.`9651`.Error.self, "\(name)") { try Self.value(expected, as: type) }
            } else {
                let canonical = try Self.strings(#require(test["canonical"]))
                #expect(Self.text(try Self.value(expected, as: type)).map { [$0] } ?? [] == canonical, "\(name)")
            }
        }
    }

    private enum Field: Equatable {
        case item(IETF.RFC.`9651`.Item)
        case list(IETF.RFC.`9651`.List)
        case dictionary(IETF.RFC.`9651`.Dictionary)
    }

    private static func cases(_ file: String) throws -> [IETF.RFC.`8259`.Value] {
        let url = Bundle.module.bundleURL.appending(path: "Fixtures/\(file).json")
        let bytes = try Data(contentsOf: url).map { Byte(bitPattern: $0) }
        return try Array(#require(try IETF.RFC.`8259`.Decode.parse(bytes).array))
    }

    private static func parse(_ lines: [IETF.RFC.`9110`.Field.Value], as type: String) throws -> Field {
        switch type {
        case "item": .item(try .init(lines))
        case "list": .list(try .init(lines))
        default: .dictionary(try .init(lines))
        }
    }

    private static func text(_ field: Field) -> String? {
        switch field {
        case .item(let item): item.text
        case .list(let list): list.text
        case .dictionary(let dictionary): dictionary.text
        }
    }

    private static func strings(_ json: IETF.RFC.`8259`.Value) throws -> [String] {
        try #require(json.array).map { try #require($0.string) }
    }

    private static func value(_ json: IETF.RFC.`8259`.Value, as type: String) throws -> Field {
        switch type {
        case "item": .item(try item(json))
        case "list": .list(.init(try #require(json.array).map(member)))
        default: .dictionary(try map(json, member))
        }
    }

    private static func pair(_ json: IETF.RFC.`8259`.Value) throws -> (IETF.RFC.`8259`.Value, IETF.RFC.`8259`.Value) {
        let array = try #require(json.array)
        try #require(array.count == 2)
        return (array[0], array[1])
    }

    private static func map<Value>(
        _ json: IETF.RFC.`8259`.Value,
        _ value: (IETF.RFC.`8259`.Value) throws -> Value
    ) throws -> IETF.RFC.`9651`.OrderedMap<Value> {
        var map = IETF.RFC.`9651`.OrderedMap<Value>()
        for element in try #require(json.array) {
            let (key, member) = try pair(element)
            map[try .init(#require(key.string))] = try value(member)
        }
        return map
    }

    private static func member(_ json: IETF.RFC.`8259`.Value) throws -> IETF.RFC.`9651`.Member {
        let (value, parameters) = try pair(json)
        guard let items = value.array else { return .item(try item(json)) }
        return .innerList(.init(try items.map(item), parameters: try map(parameters, bare)))
    }

    private static func item(_ json: IETF.RFC.`8259`.Value) throws -> IETF.RFC.`9651`.Item {
        let (value, parameters) = try pair(json)
        return .init(try bare(value), parameters: try map(parameters, bare))
    }

    private static func bare(_ json: IETF.RFC.`8259`.Value) throws -> IETF.RFC.`9651`.BareItem {
        if let boolean = json.bool { return .boolean(boolean) }
        if let string = json.string { return .string(try .init(string)) }
        if let number = json.number {
            guard number.original.string.contains(".") else {
                return .integer(try .init(#require(number.int64)))
            }
            return .decimal(try .init(rounding: number.double))
        }
        let value = try #require(json["value"])
        switch try #require(json["__type"]?.string) {
        case "token":
            return .token(try .init(#require(value.string)))

        case "binary":
            let text = try #require(value.string)
            return .byteSequence(try #require(IETF.RFC.`4648`.Base32.decode(text)))

        case "date":
            return .date(.init(seconds: try .init(#require(value.number?.int64))))

        default:
            return .displayString(try #require(value.string))
        }
    }
}
