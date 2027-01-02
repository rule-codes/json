public import Byte

extension JSON.Change {

    @frozen public struct Coder<Wrapped: JSON.Coding> where Wrapped.Output == Value {
        public let wrapped: Wrapped

        @inlinable
        public init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}

extension JSON.Change.Coder: Sendable where Wrapped: Sendable {}

extension JSON.Change.Coder: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = JSON.Change<Value>
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { .optional(wrapped.shape(in: &trail)) }

    @inlinable
    public func omits(_ output: borrowing JSON.Change<Value>) -> Swift::Bool {
        if case .kept = copy output { true } else { false }
    }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> JSON.Change<Value> {
        guard input.peek() == UInt8(ascii: "n") else { return .set(try wrapped.parse(&input)) }
        try input.expect(.null)
        return .removed
    }

    @inlinable
    public func serialize(_ output: borrowing JSON.Change<Value>, into buffer: inout [Byte]) throws(JSON.Error) {
        switch copy output {
        case .kept: throw .typeMismatch(expected: "a value or null", got: "a kept value, which only an absent member states")
        case .removed: JSON.Encode.encode(.null, into: &buffer)
        case .set(let value): try wrapped.serialize(value, into: &buffer)
        }
    }

    @inlinable
    public func json(_ output: borrowing JSON.Change<Value>) throws(JSON.Error) -> JSON {
        switch copy output {
        case .kept: throw .typeMismatch(expected: "a value or null", got: "a kept value, which only an absent member states")
        case .removed: return .null
        case .set(let value): return try wrapped.json(value)
        }
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> JSON.Change<Value> {
        json.isNull ? .removed : .set(try wrapped.parse(json: json))
    }
}

extension JSON.Change.Coder: Swift.Equatable where Value: Swift.Equatable, Wrapped: Swift.Equatable {}
extension JSON.Change.Coder: Swift.Hashable where Value: Swift.Hashable, Wrapped: Swift.Hashable {}
