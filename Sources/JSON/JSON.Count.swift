public import Byte
import Coder

extension JSON {

    @frozen public struct Count {
        @inlinable
        public init() {}
    }
}

extension JSON.Count: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Cardinal
    public typealias Buffer = [Byte]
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
    public func serialize(_ output: borrowing Cardinal, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(try json(output).value, into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Cardinal) throws(JSON.Error) -> JSON {
        .number(UInt(copy output))
    }
}

extension JSON.Count: JSON.Keying {

    @inlinable
    public func name(_ output: borrowing Cardinal) throws(JSON.Error) -> Swift::String {
        Swift::String(UInt(copy output))
    }

    @inlinable
    public func parse(name: Swift::String) throws(JSON.Error) -> Cardinal {
        let value = try JSON.Number<UInt>().parse(name: name)
        return try Cardinal.counted(IETF.RFC.`8259`.Number(value))
    }
}

extension Cardinal: JSON.Coded {

    @inlinable
    public static var coder: JSON.Count { JSON.Count() }
}

extension JSON.Count: Swift.Equatable {}
extension JSON.Count: Swift.Hashable {}
