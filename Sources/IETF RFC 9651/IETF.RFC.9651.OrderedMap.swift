import Buffer_Linear
import Buffer_Sharing
import Dictionary
import Dictionary_Ordered
import Hash_Table_Indexed

extension IETF.RFC.`9651` {

    public struct OrderedMap<Value: Hashable & Sendable>: Sendable {

        var storage: Dictionary::Dictionary<Key, Value>.Ordered.Shared

        public init() {
            storage = .init()
        }
    }
}

extension IETF.RFC.`9651`.OrderedMap {

    public subscript(key: IETF.RFC.`9651`.Key) -> Value? {
        get { storage[key] }
        set { storage[key] = newValue }
    }
}

extension IETF.RFC.`9651`.OrderedMap: RandomAccessCollection {

    public var startIndex: Int { 0 }

    public var endIndex: Int { Int(bitPattern: storage.count) }

    public subscript(position: Int) -> (key: IETF.RFC.`9651`.Key, value: Value) {
        storage.entry(at: .init(Ordinal(UInt(bitPattern: position))))
    }
}

extension IETF.RFC.`9651`.OrderedMap: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (IETF.RFC.`9651`.Key, Value)...) {
        self.init()
        for (key, value) in elements { self[key] = value }
    }
}

extension IETF.RFC.`9651`.OrderedMap: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.elementsEqual(rhs, by: ==)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(count)
        for (key, value) in self {
            hasher.combine(key)
            hasher.combine(value)
        }
    }
}
