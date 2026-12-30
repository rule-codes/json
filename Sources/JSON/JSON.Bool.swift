public import Byte
import Coder

extension JSON {

    @frozen public struct Bool {
        @inlinable
        public init() {}
    }
}

extension JSON.Bool: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::Bool
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .boolean }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::Bool {
        guard let token = try input.next() else {
            throw .typeMismatch(expected: "bool", got: "end of input")
        }
        switch token {
        case .`true`: return true
        case .`false`: return false

        default:
            throw .typeMismatch(expected: "bool", got: token.description)
        }
    }

    @inlinable
    public func serialize(_ output: borrowing Output, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(.bool(copy output), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Swift::Bool) throws(JSON.Error) -> JSON {
        .bool(copy output)
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Swift::Bool {
        guard let value = json.value.bool else { throw .typeMismatch(expected: "bool", got: json.typeName) }
        return value
    }
}

extension JSON.Bool: Swift.Equatable {}
extension JSON.Bool: Swift.Hashable {}
