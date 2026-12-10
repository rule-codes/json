import Coder

extension JSON {

    public struct Text: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Text: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = String
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> String {
        try String.deserialize(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing String, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.string(copy output), into: &buffer)
    }
}
