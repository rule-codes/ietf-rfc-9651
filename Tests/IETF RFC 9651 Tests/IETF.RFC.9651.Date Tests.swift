import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Date Tests` {

    @Test(
        arguments: [
            ("@1659578233", 1_659_578_233), ("@0", 0), ("@-62135596800", -62_135_596_800),
            ("@253402214400", 253_402_214_400), ("@999999999999999", 999_999_999_999_999),
        ] as [(String, Int64)]
    )
    func `is a sign and a number of seconds`(text: String, seconds: Int64) throws {
        let item = IETF.RFC.`9651`.Item(.date(.init(seconds: try .init(seconds))))
        #expect(try IETF.RFC.`9651`.Item(text) == item)
        #expect(item.text == text)
    }

    @Test(
        arguments: [
            ("@", .end), ("@-", .end), ("@x", .character(0x78)), ("@1.5", .character(0x2E)),
            ("@1000000000000000", .range),
        ] as [(String, IETF.RFC.`9651`.Error)]
    )
    func `refuses what is no integer`(text: String, error: IETF.RFC.`9651`.Error) {
        #expect(throws: error) { try IETF.RFC.`9651`.Item(text) }
    }
}
