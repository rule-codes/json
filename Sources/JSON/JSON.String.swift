public import Byte
import Coder

extension JSON {

    @frozen public struct String {
        @inlinable
        public init() {}
    }
}

extension JSON.String: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::String
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .string }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::String {
        guard let token = try input.next() else {
            throw .typeMismatch(expected: "string", got: "end of input")
        }
        guard token == .string else {
            throw .typeMismatch(expected: "string", got: token.description)
        }
        return try input.string()
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::String, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(.string(copy output), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Swift::String) throws(JSON.Error) -> JSON {
        .string(copy output)
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Swift::String {
        guard let value = json.value.string else { throw .typeMismatch(expected: "string", got: json.typeName) }
        return value
    }
}

extension JSON.String: JSON.Keying {

    @inlinable
    public func name(_ output: borrowing Swift::String) throws(JSON.Error) -> Swift::String {
        copy output
    }

    @inlinable
    public func parse(name: Swift::String) throws(JSON.Error) -> Swift::String {
        name
    }
}

extension JSON.String: Swift.Equatable {}
extension JSON.String: Swift.Hashable {}
