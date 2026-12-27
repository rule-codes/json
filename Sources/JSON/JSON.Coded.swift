public import Coder

extension JSON {

    public protocol Coded {
        associatedtype Codec: JSON.Coding<Self>

        static var coder: Codec { get }
    }
}

extension JSON.Coded {

    @inlinable
    public static func serialize(_ value: Self) -> JSON {
        do throws(JSON.Error) {
            return try Self.coder.json(value)
        } catch {
            preconditionFailure()
        }
    }

    @inlinable
    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        try Self.coder.parse(json: json)
    }

    @inlinable
    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        try Self.coder.parse(&events)
    }
}

extension JSON.Coded {

    @inlinable
    public var json: JSON {
        Self.serialize(self)
    }

    @inlinable
    public init(json: JSON) throws(JSON.Error) {
        self = try Self.deserialize(json)
    }

    @inlinable
    public init(jsonString: Swift::String) throws(JSON.Error) {
        let json = try JSON.parse(jsonString)
        self = try Self.deserialize(json)
    }

    @inlinable
    public init<Bytes>(jsonBytes: Bytes) throws(JSON.Error)
    where Bytes: Swift.Collection<Byte>, Bytes: Sendable, Bytes.Index: Sendable {
        let json = try JSON.parse(jsonBytes)
        self = try Self.deserialize(json)
    }

    @inlinable
    public static func from<Bytes>(eventDecodingJsonBytes bytes: Bytes) throws(JSON.Error) -> Self
    where Bytes: Swift.Collection<Byte>, Bytes: Sendable, Bytes.Index: Sendable {
        let coder = Self.coder
        let fast: Result<Self, JSON.Error>? =
            bytes.withContiguousStorageIfAvailable { (buffer: UnsafeBufferPointer<Byte>) in
                do throws(JSON.Error) {
                    return .success(try coder.parse(unsafe buffer.span))
                } catch {
                    return .failure(error)
                }
            }
        switch fast {
        case .success(let value)?: return value
        case .failure(let error)?: throw error
        case nil: return try coder.parse(Swift.Array(bytes).span)
        }
    }
}

extension JSON.Coded {

    @inlinable
    public static var shape: JSON.Shape { Self.coder.shape }
}

extension JSON {

    @usableFromInline
    package var typeName: Swift::String {
        switch raw {
        case .null: return "null"
        case .bool: return "bool"
        case .number: return "number"
        case .string: return "string"
        case .array: return "array"
        case .object: return "object"
        }
    }
}
