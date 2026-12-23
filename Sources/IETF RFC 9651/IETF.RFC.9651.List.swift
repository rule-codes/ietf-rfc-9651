public import IETF_RFC_9110

extension IETF.RFC.`9651` {

    public struct List: Hashable, Sendable {

        public var members: [Member]

        public init(_ members: [Member]) {
            self.members = members
        }
    }
}

extension IETF.RFC.`9651`.List {

    public init(
        _ text: some StringProtocol,
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        members = try IETF.RFC.`9651`.Scanner.field(Swift::String(text), edition: edition) { scanner throws(IETF.RFC.`9651`.Error) in
            var members: [IETF.RFC.`9651`.Member] = []
            try scanner.members { scanner throws(IETF.RFC.`9651`.Error) in members.append(try .init(&scanner)) }
            return members
        }
    }

    public init(
        _ lines: [IETF.RFC.`9110`.Field.Value],
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        try self.init(IETF.RFC.`9651`.Scanner.combined(lines), edition: edition)
    }

    public var text: Swift::String? {
        guard !members.isEmpty else { return nil }
        var output = ""
        for member in members {
            if !output.isEmpty { output += ", " }
            member.append(to: &output)
        }
        return output
    }
}
