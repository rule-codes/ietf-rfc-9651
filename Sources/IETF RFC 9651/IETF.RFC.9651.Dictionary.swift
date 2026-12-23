public import IETF_RFC_9110

extension IETF.RFC.`9651` {

    public typealias Dictionary = OrderedMap<Member>
}

extension IETF.RFC.`9651`.OrderedMap where Value == IETF.RFC.`9651`.Member {

    public init(
        _ text: some StringProtocol,
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        self = try IETF.RFC.`9651`.Scanner.field(Swift::String(text), edition: edition) { scanner throws(IETF.RFC.`9651`.Error) in
            var dictionary = Self()
            try scanner.members { scanner throws(IETF.RFC.`9651`.Error) in
                let key = try IETF.RFC.`9651`.Key(&scanner)
                dictionary[key] =
                    scanner.consume(UInt8(ascii: "="))
                    ? try .init(&scanner)
                    : .item(.init(.boolean(true), parameters: try .init(&scanner)))
            }
            return dictionary
        }
    }

    public init(
        _ lines: [IETF.RFC.`9110`.Field.Value],
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        try self.init(IETF.RFC.`9651`.Scanner.combined(lines), edition: edition)
    }

    public var text: Swift::String? {
        guard !isEmpty else { return nil }
        var output = ""
        for (key, member) in self {
            if !output.isEmpty { output += ", " }
            output += key.text
            if case .item(let item) = member, item.value == .boolean(true) {
                item.parameters.append(to: &output)
            } else {
                output += "="
                member.append(to: &output)
            }
        }
        return output
    }
}
