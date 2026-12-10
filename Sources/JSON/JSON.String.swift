import Coder

extension JSON {

    @frozen public struct String: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.String: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::String
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .string }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::String {
        try Swift::String.deserialize(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::String, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.string(copy output), into: &buffer)
    }
}
