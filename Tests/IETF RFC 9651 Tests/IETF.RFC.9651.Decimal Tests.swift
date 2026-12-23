import Decimal
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9651.Decimal Tests` {

    @Test(arguments: [
        (4500, "4.5"), (-1500, "-1.5"), (0, "0.0"), (-1, "-0.001"), (20, "0.02"), (120, "0.12"), (1000, "1.0"),
        (999_999_999_999_999, "999999999999.999"), (-999_999_999_999_999, "-999999999999.999"),
    ])
    func `is written without trailing zeros and with at least one fractional digit`(
        thousandths: Int64,
        text: String
    ) throws {
        let decimal = try IETF.RFC.`9651`.Decimal(thousandths: thousandths)
        #expect(decimal.thousandths == thousandths)
        #expect(IETF.RFC.`9651`.Item(.decimal(decimal)).text == text)
    }

    @Test(arguments: [1_000_000_000_000_000, -1_000_000_000_000_000, .max, .min])
    func `refuses the thirteenth integer digit`(thousandths: Int64) {
        #expect(throws: IETF.RFC.`9651`.Error.range) { try IETF.RFC.`9651`.Decimal(thousandths: thousandths) }
    }

    @Test(arguments: [
        (2, 2000), (4.5, 4500), (0.12, 120), (1.0004, 1000), (1.0006, 1001), (0.0015, 2), (0.0025, 2),
        (0.00251, 3), (-0.0015, -2), (-0.0025, -2), (0.0005, 0), (0.00051, 1), (0.00001, 0), (-0.0001, 0),
        (9.9995, 10_000), (0.5015, 502), (999_999_999_999.999, 999_999_999_999_999),
    ])
    func `rounds to three places, a tie to the even digit`(value: Double, thousandths: Int64) throws {
        #expect(try IETF.RFC.`9651`.Decimal(rounding: value).thousandths == thousandths)
    }

    @Test(arguments: [999_999_999_999.9996, 1_000_000_000_000, -1_000_000_000_000, .infinity, .nan, 1e300])
    func `refuses a value that does not fit after rounding`(value: Double) {
        #expect(throws: IETF.RFC.`9651`.Error.range) { try IETF.RFC.`9651`.Decimal(rounding: value) }
    }

    @Test
    func `rounds a decimal floating-point number without a detour through binary`() throws {
        let tie = Decimal::Decimal.Format128(sign: .plus, exponent: -4, significand: 5015)
        #expect(try IETF.RFC.`9651`.Decimal(rounding: tie).thousandths == 502)
        #expect(throws: IETF.RFC.`9651`.Error.range) { try IETF.RFC.`9651`.Decimal(rounding: .infinity as Decimal::Decimal.Format128) }
    }

    @Test(arguments: [(1, 0.001), (-4500, -4.5), (999_999_999_999_999, 999_999_999_999.999)])
    func `gives the nearest double`(thousandths: Int64, double: Double) throws {
        #expect(try IETF.RFC.`9651`.Decimal(thousandths: thousandths).double == double)
    }
}
