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

    @inlinable
    public var value: IETF.RFC.`8259`.Value { raw }
}

extension JSON {

    public static let null = JSON(.null)

    @inlinable
    // swift-linter:disable:next bool public parameter
    // REASON: the value is the JSON boolean itself (RFC 8259 `true` or `false`), not a flag that selects behaviour.
    public static func bool(_ value: Swift::Bool) -> JSON {
        JSON(.bool(value))
    }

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
    public static func string(_ value: Swift::String) -> JSON {
        JSON(.string(value))
    }

    @inlinable
    public static func array(_ elements: [JSON]) -> JSON {
        JSON(.array(IETF.RFC.`8259`.Array(elements.map { $0.raw })))
    }

    @inlinable
    public static func object(_ members: [(Swift::String, JSON)]) -> JSON {
        JSON(.object(IETF.RFC.`8259`.Object(members.map { ($0.0, $0.1.raw) })))
    }
}

extension JSON {

    @inlinable
    public var isNull: Swift::Bool {
        if case .null = raw { return true }
        return false
    }

    @inlinable
    public var isBool: Swift::Bool {
        if case .bool = raw { return true }
        return false
    }

    @inlinable
    public var isNumber: Swift::Bool {
        if case .number = raw { return true }
        return false
    }

    @inlinable
    public var isString: Swift::Bool {
        if case .string = raw { return true }
        return false
    }

    @inlinable
    public var isArray: Swift::Bool {
        if case .array = raw { return true }
        return false
    }

    @inlinable
    public var isObject: Swift::Bool {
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
    public var object: [(key: Swift::String, value: JSON)]? {
        guard case .object(let o) = raw else { return nil }
        return o.map { (key: $0.key, value: JSON($0.value)) }
    }

    @inlinable
    public var dictionary: [Swift::String: JSON]? {
        guard case .object(let o) = raw else { return nil }
        var dict: [Swift::String: JSON] = [:]
        for member in o {
            dict[member.key] = JSON(member.value)
        }
        return dict
    }
}

extension JSON {

    @inlinable
    public subscript(key: Swift::String) -> JSON {
        guard case .object(let o) = raw else { return .null }
        guard let value = o[key] else { return .null }
        return JSON(value)
    }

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
    public subscript(dynamicMember member: Swift::String) -> JSON {
        self[member]
    }
}

extension JSON {

    @inlinable
    public static func parse(_ string: Swift::String) throws(JSON.Error) -> JSON {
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

    @inlinable
    public func serialize(layout: JSON.Layout = .compacted, keys: JSON.Order = .preserved) -> Swift::String {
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
        return Swift::String(decoding: bytes, as: UTF8.self)
    }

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
    public func serialize(pretty: Swift::Bool) -> Swift::String {
        serialize(layout: pretty ? .indented : .compacted)
    }

    @available(*, deprecated, message: "rewrite: serialize(keys: $0 ? .sorted : .preserved)")
    @inlinable
    public func serialize(sortKeys: Swift::Bool) -> Swift::String {
        serialize(keys: sortKeys ? .sorted : .preserved)
    }

    @available(
        *,
        deprecated,
        message: "rewrite: serialize(layout: $0 ? .indented : .compacted, keys: $1 ? .sorted : .preserved)"
    )
    @inlinable
    public func serialize(pretty: Swift::Bool, sortKeys: Swift::Bool) -> Swift::String {
        serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
    }

    @available(*, deprecated, message: "rewrite: serialize(layout: $0 ? .indented : .compacted, as: $1)")
    @inlinable
    public func serialize(pretty: Swift::Bool, as: [UInt8].Type) -> [UInt8] {
        serialize(layout: pretty ? .indented : .compacted, as: [UInt8].self)
    }

    @available(*, deprecated, message: "rewrite: serialize(keys: $0 ? .sorted : .preserved, as: $1)")
    @inlinable
    public func serialize(sortKeys: Swift::Bool, as: [UInt8].Type) -> [UInt8] {
        serialize(keys: sortKeys ? .sorted : .preserved, as: [UInt8].self)
    }

    @available(
        *,
        deprecated,
        message: "rewrite: serialize(layout: $0 ? .indented : .compacted, keys: $1 ? .sorted : .preserved, as: $2)"
    )
    @inlinable
    public func serialize(pretty: Swift::Bool, sortKeys: Swift::Bool, as: [UInt8].Type) -> [UInt8] {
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
    public var isEmpty: Swift::Bool? {
        switch raw {
        case .array(let a): return a.isEmpty
        case .object(let o): return o.isEmpty
        default: return nil
        }
    }
}

extension JSON {

    public static func encode<T: Swift.Encodable>(
        _ value: T,
        options: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
    ) throws(Swift.EncodingError) -> [Byte] {
        var bytes = JSON.Encode.Bytes()
        IETF.RFC.`8259`.Encode.encode(IETF.RFC.`8259`.Value(try JSON(encoding: value)), into: &bytes, options: options)
        return bytes.storage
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
    public init(booleanLiteral value: Swift::Bool) {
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
    public init(stringLiteral value: Swift::String) {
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
    public init(dictionaryLiteral elements: (Swift::String, JSON)...) {
        self.raw = .object(IETF.RFC.`8259`.Object(elements.map { ($0.0, $0.1.raw) }))
    }
}
