import Coder

extension JSON {

    @frozen public struct Bool: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Bool: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::Bool
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .boolean }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::Bool {
        try Swift::Bool.deserialize(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::Bool, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.bool(copy output), into: &buffer)
    }
}
