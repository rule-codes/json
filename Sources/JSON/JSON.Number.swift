import Coder

extension JSON {

    @frozen public struct Number<Value: JSON.Serializable & Swift.Numeric>: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Number: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Value
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { Value.shape }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try Value.deserialize(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [UInt8]) throws(JSON.Error) {
        let value = copy output
        if let integer = value as? any BinaryInteger {
            buffer.append(contentsOf: integer.description.utf8)
            return
        }
        if let float = value as? any BinaryFloatingPoint, !float.isFinite {
            throw .typeMismatch(expected: "a finite number", got: "\(value)")
        }
        JSON.Encode.encode(Value.serialize(value).value, into: &buffer)
    }
}
