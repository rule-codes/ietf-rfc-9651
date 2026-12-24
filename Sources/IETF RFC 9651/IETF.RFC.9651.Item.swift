public import IETF_RFC_9110

extension IETF.RFC.`9651` {

    public struct Item: Hashable, Sendable {

        public var value: BareItem

        public var parameters: Parameters

        public init(_ value: BareItem, parameters: Parameters = [:]) {
            self.value = value
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9651`.Item {

    public init(
        _ text: some StringProtocol,
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        self = try IETF.RFC.`9651`.Scanner.field(Swift::String(text), edition: edition) { scanner throws(IETF.RFC.`9651`.Error) in
            try .init(&scanner)
        }
    }

    public init(
        _ lines: [IETF.RFC.`9110`.Field.Value],
        edition: IETF.RFC.`9651`.Edition = .`9651`
    ) throws(IETF.RFC.`9651`.Error) {
        try self.init(IETF.RFC.`9651`.Scanner.combined(lines), edition: edition)
    }

    public var text: Swift::String {
        var output = ""
        append(to: &output)
        return output
    }
}

extension IETF.RFC.`9651`.Item {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        value = try .init(&scanner)
        parameters = try .init(&scanner)
    }

    func append(to output: inout Swift::String) {
        value.append(to: &output)
        parameters.append(to: &output)
    }
}
