import IETF_RFC_9651
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `IETF.RFC.9651.OrderedMap Tests` {

    @Test
    func `is read by index and by key in the order of insertion`() throws {
        let (a, b, c) = try (IETF.RFC.`9651`.Key("a"), IETF.RFC.`9651`.Key("b"), IETF.RFC.`9651`.Key("c"))
        var parameters: IETF.RFC.`9651`.Parameters = [b: .boolean(true), a: .boolean(false)]
        #expect(parameters.map(\.key) == [b, a])
        #expect(parameters[0].value == .boolean(true))
        #expect(parameters[1].key == a)
        #expect(parameters[a] == .boolean(false))
        #expect(parameters[c] == nil)
        parameters[b] = .boolean(false)
        parameters[c] = .boolean(true)
        #expect(parameters.map(\.key) == [b, a, c])
        parameters[b] = nil
        #expect(parameters.map(\.key) == [a, c])
    }

    @Test
    func `two maps are equal when their members and their order are`() throws {
        let (a, b) = try (IETF.RFC.`9651`.Key("a"), IETF.RFC.`9651`.Key("b"))
        let map: IETF.RFC.`9651`.Parameters = [a: .boolean(true), b: .boolean(false)]
        #expect(map == [a: .boolean(true), b: .boolean(false)])
        #expect(map.hashValue == ([a: .boolean(true), b: .boolean(false)] as IETF.RFC.`9651`.Parameters).hashValue)
        #expect(map != [b: .boolean(false), a: .boolean(true)])
        #expect(map != [a: .boolean(true)])
        #expect(map != [a: .boolean(true), b: .boolean(true)])
    }

    @Test(.hang)
    func `a position before the first or past the last member stops the process`() async throws {
        await #expect(processExitsWith: .failure) {
            let map: IETF.RFC.`9651`.Parameters = [try .init("a"): .boolean(true)]
            _ = map[map.endIndex]
        }
        await #expect(processExitsWith: .failure) {
            let map: IETF.RFC.`9651`.Parameters = [try .init("a"): .boolean(true)]
            _ = map[-1]
        }
        let map: IETF.RFC.`9651`.Parameters = [try .init("a"): .boolean(true)]
        #expect(map[0].value == .boolean(true))
    }
}
