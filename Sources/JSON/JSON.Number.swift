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
        let json = Value.serialize(copy output)
        if case .number(let number) = json.value, case .float(let float) = number.parsed, !float.isFinite {
            throw .typeMismatch(expected: "a finite number", got: number.description)
        }
        JSON.Encode.encode(json.value, into: &buffer)
    }
}
