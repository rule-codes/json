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
            var bytes: [UInt8] = []
            try Self.coder.serialize(value, into: &bytes)
            return try JSON.parse(bytes.map { Byte($0) })
        } catch {
            preconditionFailure("\(Self.self).coder wrote text that is not JSON: \(error)")
        }
    }

    @inlinable
    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let bytes = json.serialize(as: [UInt8].self).map { Byte($0) }
        return try Self.coder.parse(bytes.span)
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

        var parserError: JSON.Error? = nil
        let fastResult: Self? =
            bytes.withContiguousStorageIfAvailable {
                (buffer: UnsafeBufferPointer<Byte>) -> Self? in
                let span = unsafe buffer.span
                var stream = JSON.Span.Stream(span)
                do {
                    let value = try Self.deserialize(events: &stream)
                    try stream.finish()
                    return value
                } catch let error as JSON.Error {
                    parserError = error
                    return nil
                } catch {
                    parserError = .unknown
                    return nil
                }
            }
            .flatMap { $0 }
        if let value = fastResult { return value }
        if let err = parserError { throw err }

        let array = Swift.Array(bytes)
        var slowError: JSON.Error? = nil
        let result: Self? = array.withUnsafeBufferPointer { buffer -> Self? in
            let span = unsafe buffer.span
            var stream = JSON.Span.Stream(span)
            do {
                let value = try Self.deserialize(events: &stream)
                try stream.finish()
                return value
            } catch let error as JSON.Error {
                slowError = error
                return nil
            } catch {
                slowError = .unknown
                return nil
            }
        }
        if let value = result { return value }
        if let err = slowError { throw err }
        throw .unknown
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
