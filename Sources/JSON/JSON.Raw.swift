public import Byte
public import Coder

extension JSON {

    @frozen public struct Raw<Value: JSON.Coded & RawRepresentable, Underlying: JSON.Coding>
    where Underlying.Output == Value.RawValue, Value: Copyable & Escapable {
        public let underlying: Underlying

        @inlinable
        public init(_ underlying: Underlying) {
            self.underlying = underlying
        }
    }
}

extension JSON.Raw: Sendable where Underlying: Sendable {}

extension JSON.Raw: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Value
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { underlying.shape(in: &trail) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try value(underlying.parse(&input))
    }

    @inlinable
    internal func value(_ raw: Value.RawValue) throws(JSON.Error) -> Value {
        guard let value = Value(rawValue: raw) else {
            throw .typeMismatch(expected: "\(Value.self)", got: "\(raw)")
        }
        return value
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [Byte]) throws(JSON.Error) {
        try underlying.serialize(Value.raw(copy output), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Value) throws(JSON.Error) -> JSON {
        try underlying.json(Value.raw(copy output))
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Value {
        try value(underlying.parse(json: json))
    }
}

extension JSON.Raw: JSON.Keying where Underlying: JSON.Keying {

    @inlinable
    public func name(_ output: borrowing Value) throws(JSON.Error) -> Swift::String {
        try underlying.name(Value.raw(copy output))
    }

    @inlinable
    public func parse(name: Swift::String) throws(JSON.Error) -> Value {
        try value(underlying.parse(name: name))
    }
}

extension JSON.Coded where Self: RawRepresentable {

    @inlinable
    internal static func raw(_ value: Self) -> RawValue {
        value.rawValue
    }
}

extension JSON.Coded where Self: RawRepresentable, RawValue: JSON.Coded {

    @inlinable
    public static var coder: JSON.Raw<Self, RawValue.Codec> {
        JSON.Raw(RawValue.coder)
    }
}
