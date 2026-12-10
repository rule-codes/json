public import Coder

extension JSON {

    public struct Optional<Wrapped: JSON.Coding> {
        public let wrapped: Wrapped

        @inlinable
        public init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}

extension JSON.Optional: Sendable where Wrapped: Sendable {}

extension JSON.Optional: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Wrapped.Output?
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Wrapped.Output? {
        guard input.peek() == UInt8(ascii: "n") else { return try wrapped.parse(&input) }
        try input.expect(.null)
        return nil
    }

    @inlinable
    public func serialize(_ output: borrowing Wrapped.Output?, into buffer: inout [UInt8]) throws(JSON.Error) {
        guard let value = copy output else {
            JSON.Encode.encode(.null, into: &buffer)
            return
        }
        try wrapped.serialize(value, into: &buffer)
    }
}
