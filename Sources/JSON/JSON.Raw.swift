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
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { underlying.shape }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        let raw = try underlying.parse(&input)
        guard let value = Value(rawValue: raw) else {
            throw .typeMismatch(expected: "\(Value.self)", got: "\(raw)")
        }
        return value
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [UInt8]) throws(JSON.Error) {
        try underlying.serialize(Value.raw(copy output), into: &buffer)
    }
}

extension JSON.Coded where Self: RawRepresentable {

    @inlinable
    internal static func raw(_ value: Self) -> RawValue {
        value.rawValue
    }
}

extension JSON.Coded where Self: RawRepresentable, RawValue: JSON.Serializable {

    @inlinable
    public static var coder: JSON.Raw<Self, JSON.Serialized<RawValue>> {
        JSON.Raw(JSON.Serialized())
    }
}
