public import Decimal

extension IETF.RFC.`9651` {

    @frozen public struct Decimal: Hashable, Sendable {

        public let thousandths: Int64

        public init(thousandths: some Swift::BinaryInteger) throws(Error) {
            self.thousandths = try Integer(thousandths).value
        }
    }
}

extension IETF.RFC.`9651`.Decimal {

    public init(rounding value: Decimal::Decimal.Format128) throws(IETF.RFC.`9651`.Error) {
        let thousandths = Decimal::Decimal.Format128(sign: .plus, exponent: 3, significand: value)
        guard let thousandths = Int64(exactly: thousandths.rounded(.toNearestOrEven)) else { throw .range }
        try self.init(thousandths: thousandths)
    }

    public init(rounding value: Double) throws(IETF.RFC.`9651`.Error) {
        let decimal: Decimal::Decimal.Format128
        do throws(Decimal::Decimal.Error) {
            decimal = try Decimal::Decimal.Format128.text(value.description.utf8.span)
        } catch {
            throw .range
        }
        try self.init(rounding: decimal)
    }

    public var double: Double {
        Double(thousandths) / 1000
    }
}

extension IETF.RFC.`9651`.Decimal {

    func append(to output: inout Swift::String) {
        let (whole, fraction) = thousandths.magnitude.quotientAndRemainder(dividingBy: 1000)
        if thousandths < 0 { output += "-" }
        output += Swift::String(whole)
        output += "."
        output += Swift::String(fraction / 100)
        guard !fraction.isMultiple(of: 100) else { return }
        output += Swift::String(fraction / 10 % 10)
        guard !fraction.isMultiple(of: 10) else { return }
        output += Swift::String(fraction % 10)
    }
}
