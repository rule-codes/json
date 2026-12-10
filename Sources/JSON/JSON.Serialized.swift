import Coder

extension JSON {

    @frozen public struct Serialized<Value: JSON.Serializable>: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Serialized: JSON.Coding {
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
        JSON.Encode.encode(Value.serialize(copy output).value, into: &buffer)
    }
}
