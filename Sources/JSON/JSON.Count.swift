import Coder

extension JSON {

    @frozen public struct Count: Sendable {
        @inlinable
        public init() {}
    }
}

extension JSON.Count: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Cardinal
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .integer }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Cardinal {
        guard let token = try input.next() else {
            throw .typeMismatch(expected: "a count", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "a count", got: token.description)
        }
        return try Cardinal.counted(try input.number())
    }

    @inlinable
    public func serialize(_ output: borrowing Cardinal, into buffer: inout [UInt8]) throws(JSON.Error) {
        let value = copy output
        let number = IETF.RFC.`8259`.Number(UInt64(value.rawValue), original: .init(utf8: value.description))
        JSON.Encode.encode(.number(number), into: &buffer)
    }
}

extension Cardinal: JSON.Coded {

    @inlinable
    public static var coder: JSON.Count { JSON.Count() }
}
