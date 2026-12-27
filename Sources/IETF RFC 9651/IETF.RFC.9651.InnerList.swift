extension IETF.RFC.`9651` {

    public struct InnerList: Hashable, Sendable {

        public var items: [Item]

        public var parameters: Parameters

        public init(_ items: [Item], parameters: Parameters = [:]) {
            self.items = items
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9651`.InnerList {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        try scanner.expect(UInt8(ascii: "("))
        items = []
        scanner.skipSpaces()
        while !scanner.consume(UInt8(ascii: ")")) {
            items.append(try .init(&scanner))
            guard scanner.rest.first != UInt8(ascii: ")") else { continue }
            try scanner.expect(UInt8(ascii: " "))
            scanner.skipSpaces()
        }
        parameters = try .init(&scanner)
    }

    public var text: Swift::String {
        var output = ""
        append(to: &output)
        return output
    }

    func append(to output: inout Swift::String) {
        output += "("
        for index in items.indices {
            if index > 0 { output += " " }
            items[index].append(to: &output)
        }
        output += ")"
        parameters.append(to: &output)
    }
}
