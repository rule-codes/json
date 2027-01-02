public import Byte
public import Coder

extension JSON {

    // UNFROZEN: null options sit next to the wrapped coder; more may join them
    public struct Optional<Wrapped: JSON.Coding> {
        public let wrapped: Wrapped
        public let nulls: Coder::Coder.Nulls

        @inlinable
        public init(_ wrapped: Wrapped, nulls: Coder::Coder.Nulls = .written) {
            self.wrapped = wrapped
            self.nulls = nulls
        }
    }
}

extension JSON.Optional: Sendable where Wrapped: Sendable {}

extension JSON.Optional: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Wrapped.Output?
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
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Wrapped.Output? {
        guard input.peek() == UInt8(ascii: "n") else { return try wrapped.parse(&input) }
        try input.expect(.null)
        return nil
    }

    @inlinable
    public func serialize(_ output: borrowing Wrapped.Output?, into buffer: inout [Byte]) throws(JSON.Error) {
        guard let value = copy output else {
            JSON.Encode.encode(.null, into: &buffer)
            return
        }
        try wrapped.serialize(value, into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Wrapped.Output?) throws(JSON.Error) -> JSON {
        guard let value = copy output else { return .null }
        return try wrapped.json(value)
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Wrapped.Output? {
        json.isNull ? nil : try wrapped.parse(json: json)
    }

    @inlinable
    public func omits(_ output: borrowing Wrapped.Output?) -> Swift::Bool {
        guard nulls == .omitted else { return false }
        let value = copy output
        return value == nil
    }
}

extension JSON.Optional: Swift.Equatable where Wrapped: Swift.Equatable {}
extension JSON.Optional: Swift.Hashable where Wrapped: Swift.Hashable {}
