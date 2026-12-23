extension IETF.RFC.`9651` {

    @frozen public enum Error: Swift::Error, Hashable {
        case end
        case character(UInt8)
        case range
        case base64
        case utf8
    }
}
