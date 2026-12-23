extension IETF.RFC.`9651` {

    @frozen public struct Integer: Hashable, Sendable {

        public let value: Int64

        public init(_ value: some Swift::BinaryInteger) throws(Error) {
            guard let value = Int64(exactly: value), value.magnitude <= Self.limit else { throw .range }
            self.value = value
        }
    }
}

extension IETF.RFC.`9651`.Integer {

    static let limit: UInt64 = 999_999_999_999_999

    func append(to output: inout Swift::String) {
        output += Swift::String(value)
    }
}
