import IETF_RFC_8259

@dynamicMemberLookup
public struct JSON: Sendable, Hashable {

    @usableFromInline
    internal var raw: IETF.RFC.`8259`.Value

    @inlinable
    public init(_ raw: IETF.RFC.`8259`.Value) {
        self.raw = raw
    }
}

extension JSON {

    /// The value as RFC 8259 holds it, for an API that takes the standard's own type.
    @inlinable
    public var value: IETF.RFC.`8259`.Value { raw }
}

extension JSON {

    public static let null = JSON(.null)

    @inlinable
    // swift-linter:disable:next bool public parameter
    // REASON: the value is the JSON boolean itself (RFC 8259 `true` or `false`), not a flag that selects behaviour.
    public static func bool(_ value: Bool) -> JSON {
        JSON(.bool(value))
    }

    /// A JSON number with the integer's value. A value outside `Int` becomes the nearest `Double`.
    @inlinable
    public static func number(_ value: some BinaryInteger) -> JSON {
        guard let integer = Int(exactly: value) else {
            return JSON(.number(IETF.RFC.`8259`.Number(Double(value))))
        }
        return JSON(.number(IETF.RFC.`8259`.Number(integer)))
    }

    @inlinable
    public static func number(_ value: Double) -> JSON {
        JSON(.number(IETF.RFC.`8259`.Number(value)))
    }

    @inlinable
    public static func string(_ value: String) -> JSON {
        JSON(.string(value))
    }

    @inlinable
    public static func array(_ elements: [JSON]) -> JSON {
        JSON(.array(IETF.RFC.`8259`.Array(elements.map { $0.raw })))
    }

    @inlinable
    public static func object(_ members: [(String, JSON)]) -> JSON {
        JSON(.object(IETF.RFC.`8259`.Object(members.map { ($0.0, $0.1.raw) })))
    }
}

extension JSON {

    @inlinable
    public var isNull: Bool {
        if case .null = raw { return true }
        return false
    }

    @inlinable
    public var isBool: Bool {
        if case .bool = raw { return true }
        return false
    }

    @inlinable
    public var isNumber: Bool {
        if case .number = raw { return true }
        return false
    }

    @inlinable
    public var isString: Bool {
        if case .string = raw { return true }
        return false
    }

    @inlinable
    public var isArray: Bool {
        if case .array = raw { return true }
        return false
    }

    @inlinable
    public var isObject: Bool {
        if case .object = raw { return true }
        return false
    }
}

extension JSON {

    @inlinable
    public var array: [JSON]? {
        guard case .array(let a) = raw else { return nil }
        return a.map(JSON.init)
    }

    @inlinable
    public var object: [(key: String, value: JSON)]? {
        guard case .object(let o) = raw else { return nil }
        return o.map { (key: $0.key, value: JSON($0.value)) }
    }

    @inlinable
    public var dictionary: [String: JSON]? {
        guard case .object(let o) = raw else { return nil }
        var dict: [String: JSON] = [:]
        for member in o {
            dict[member.key] = JSON(member.value)
        }
        return dict
    }
}

extension JSON {

    @inlinable
    public subscript(key: String) -> JSON {
        guard case .object(let o) = raw else { return .null }
        guard let value = o[key] else { return .null }
        return JSON(value)
    }

    /// The element at `index` of an array, or `null` when this is no array or the array is shorter.
    @inlinable
    public subscript(index: Ordinal) -> JSON {
        guard case .array(let a) = raw else { return .null }
        guard let position = Int(exactly: index), position < a.count else { return .null }
        return JSON(a[position])
    }

    @available(*, deprecated, message: "the index is an Ordinal: write `json[Ordinal(UInt(i))]`")
    @_disfavoredOverload
    @inlinable
    public subscript(index: some BinaryInteger) -> JSON {
        guard let position = UInt(exactly: index) else { return .null }
        return self[Ordinal(position)]
    }
}

extension JSON {

    @inlinable
    public subscript(dynamicMember member: String) -> JSON {
        self[member]
    }
}

extension JSON {

    @inlinable
    public static func parse(_ string: String) throws(JSON.Error) -> JSON {
        do throws(IETF.RFC.`8259`.Error) {
            let value = try JSON.Decode.parse(string)
            return JSON(value)
        } catch {
            throw JSON.Error(error)
        }
    }

    @inlinable
    public static func parse<Bytes>(_ bytes: Bytes) throws(JSON.Error) -> JSON
    where Bytes: Swift.Collection<Byte>, Bytes: Sendable, Bytes.Index: Sendable {
        do throws(IETF.RFC.`8259`.Error) {
            let value = try JSON.Decode.parse(bytes)
            return JSON(value)
        } catch {
            throw JSON.Error(error)
        }
    }
}

extension JSON {

    /// The value as JSON text: compact or indented, with the members of each object in their order or sorted by key.
    @inlinable
    public func serialize(layout: JSON.Layout = .compacted, keys: JSON.Order = .preserved) -> String {
        let options = IETF.RFC.`8259`.Encode.Options(prettyPrint: layout == .indented, sortKeys: keys == .sorted)
        var bytes: [UInt8] = []
        var encoder = IETF.RFC.`8259`.Encode.Encoder(options: options)
        do throws(IETF.RFC.`8259`.Encode.Error) {
            try encoder.encode(raw, into: &bytes)
        } catch {
            preconditionFailure(
                "JSON encoding exceeded maximum depth despite non-throwing contract: \(error)"
            )
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    /// The value as the UTF-8 bytes of its JSON text.
    @inlinable
    public func serialize(layout: JSON.Layout = .compacted, keys: JSON.Order = .preserved, as: [UInt8].Type) -> [UInt8] {
        let options = IETF.RFC.`8259`.Encode.Options(prettyPrint: layout == .indented, sortKeys: keys == .sorted)
        var bytes: [UInt8] = []
        var encoder = IETF.RFC.`8259`.Encode.Encoder(options: options)
        do throws(IETF.RFC.`8259`.Encode.Error) {
            try encoder.encode(raw, into: &bytes)
        } catch {
            preconditionFailure(
                "JSON encoding exceeded maximum depth despite non-throwing contract: \(error)"
            )
        }
        return bytes
    }

    @available(*, deprecated, message: "rewrite: serialize(layout: $0 ? .indented : .compacted)")
    @inlinable
    public func serialize(pretty: Bool) -> String {
        serialize(layout: pretty ? .indented : .compacted)
    }

    @available(*, deprecated, message: "rewrite: serialize(keys: $0 ? .sorted : .preserved)")
    @inlinable
    public func serialize(sortKeys: Bool) -> String {
        serialize(keys: sortKeys ? .sorted : .preserved)
    }

    @available(
        *,
        deprecated,
        message: "rewrite: serialize(layout: $0 ? .indented : .compacted, keys: $1 ? .sorted : .preserved)"
    )
    @inlinable
    public func serialize(pretty: Bool, sortKeys: Bool) -> String {
        serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
    }

    @available(*, deprecated, message: "rewrite: serialize(layout: $0 ? .indented : .compacted, as: $1)")
    @inlinable
    public func serialize(pretty: Bool, as: [UInt8].Type) -> [UInt8] {
        serialize(layout: pretty ? .indented : .compacted, as: [UInt8].self)
    }

    @available(*, deprecated, message: "rewrite: serialize(keys: $0 ? .sorted : .preserved, as: $1)")
    @inlinable
    public func serialize(sortKeys: Bool, as: [UInt8].Type) -> [UInt8] {
        serialize(keys: sortKeys ? .sorted : .preserved, as: [UInt8].self)
    }

    @available(
        *,
        deprecated,
        message: "rewrite: serialize(layout: $0 ? .indented : .compacted, keys: $1 ? .sorted : .preserved, as: $2)"
    )
    @inlinable
    public func serialize(pretty: Bool, sortKeys: Bool, as: [UInt8].Type) -> [UInt8] {
        serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved, as: [UInt8].self)
    }
}

extension JSON {

    @inlinable
    public var count: Int? {
        switch raw {
        case .array(let a): return a.count
        case .object(let o): return o.count
        default: return nil
        }
    }

    @inlinable
    public var isEmpty: Bool? {
        switch raw {
        case .array(let a): return a.isEmpty
        case .object(let o): return o.isEmpty
        default: return nil
        }
    }
}

extension JSON {

    /// `value` encoded as JSON text, in one step.
    public static func encode<T: Swift.Encodable>(
        _ value: T,
        options: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
    ) throws(Swift.EncodingError) -> [Byte] {
        IETF.RFC.`8259`.Encode.encode(IETF.RFC.`8259`.Value(try JSON(encoding: value)), options: options).map { Byte($0) }
    }
}

extension JSON {

    public func decode<T: Swift.Decodable>(
        _ type: T.Type = T.self
    ) throws(Swift.DecodingError) -> T {
        try JSON.Decoder(source: .value(raw), codingPath: []).decoded(type)
    }
}

extension JSON {

    public init<T: Swift.Encodable>(
        encoding value: T
    ) throws(Swift.EncodingError) {
        let node = JSON.Encoder.Node()
        try JSON.Encoder(node: node, codingPath: []).encoded(value)
        self.init(node.value)
    }
}

extension JSON: ExpressibleByNilLiteral {
    @inlinable
    public init(nilLiteral: ()) {
        self = .null
    }
}

extension JSON: ExpressibleByBooleanLiteral {
    @inlinable
    public init(booleanLiteral value: Bool) {
        self.raw = .bool(value)
    }
}

extension JSON: ExpressibleByIntegerLiteral {
    @inlinable
    public init(integerLiteral value: Int) {
        self.raw = .number(IETF.RFC.`8259`.Number(value))
    }
}

extension JSON: ExpressibleByFloatLiteral {
    @inlinable
    public init(floatLiteral value: Double) {
        self.raw = .number(IETF.RFC.`8259`.Number(value))
    }
}

extension JSON: ExpressibleByStringLiteral {
    @inlinable
    public init(stringLiteral value: String) {
        self.raw = .string(value)
    }
}

extension JSON: ExpressibleByArrayLiteral {
    @inlinable
    public init(arrayLiteral elements: JSON...) {
        self.raw = .array(IETF.RFC.`8259`.Array(elements.map { $0.raw }))
    }
}

extension JSON: ExpressibleByDictionaryLiteral {
    @inlinable
    public init(dictionaryLiteral elements: (String, JSON)...) {
        self.raw = .object(IETF.RFC.`8259`.Object(elements.map { ($0.0, $0.1.raw) }))
    }
}
