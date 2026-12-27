extension IETF.RFC.`9651` {

    public enum Member: Hashable, Sendable {
        case item(Item)
        case innerList(InnerList)
    }
}

extension IETF.RFC.`9651`.Member {

    public init(_ scanner: inout IETF.RFC.`9651`.Scanner) throws(IETF.RFC.`9651`.Error) {
        self =
            scanner.rest.first == UInt8(ascii: "(")
            ? .innerList(try .init(&scanner))
            : .item(try .init(&scanner))
    }

    public var text: Swift::String {
        var output = ""
        append(to: &output)
        return output
    }

    func append(to output: inout Swift::String) {
        switch self {
        case .item(let item): item.append(to: &output)
        case .innerList(let list): list.append(to: &output)
        }
    }
}
