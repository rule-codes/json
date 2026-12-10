import Coder

extension JSON {

    public struct Boolean: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Boolean: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Bool
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bool {
        try Bool.deserialize(events: &input)
    }

    @inlinable
    public func serialize(_ output: borrowing Bool, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.bool(copy output), into: &buffer)
    }
}
