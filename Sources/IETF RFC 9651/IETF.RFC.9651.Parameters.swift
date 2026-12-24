extension IETF.RFC.`9651` {

    public typealias Parameters = OrderedMap<BareItem>
}

extension IETF.RFC.`9651`.OrderedMap where Value == IETF.RFC.`9651`.BareItem {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        self.init()
        while scanner.consume(UInt8(ascii: ";")) {
            scanner.skipSpaces()
            let key = try IETF.RFC.`9651`.Key(&scanner)
            self[key] = scanner.consume(UInt8(ascii: "=")) ? try .init(&scanner) : .boolean(true)
        }
    }

    func append(to output: inout Swift::String) {
        for (key, value) in self {
            output += ";"
            output += key.text
            guard value != .boolean(true) else { continue }
            output += "="
            value.append(to: &output)
        }
    }
}
