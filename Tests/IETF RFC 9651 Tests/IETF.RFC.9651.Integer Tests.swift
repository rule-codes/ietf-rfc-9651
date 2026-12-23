import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Integer Tests` {

    @Test(arguments: [0, 1, -1, 999_999_999_999_999, -999_999_999_999_999])
    func `holds fifteen digits and a sign`(value: Int64) throws {
        #expect(try IETF.RFC.`9651`.Integer(value).value == value)
    }

    @Test(arguments: [1_000_000_000_000_000, -1_000_000_000_000_000, .max, .min])
    func `refuses the sixteenth digit`(value: Int64) {
        #expect(throws: IETF.RFC.`9651`.Error.range) { try IETF.RFC.`9651`.Integer(value) }
    }

    @Test
    func `refuses a value beyond 64 bits`() {
        #expect(throws: IETF.RFC.`9651`.Error.range) { try IETF.RFC.`9651`.Integer(UInt64.max) }
    }
}
