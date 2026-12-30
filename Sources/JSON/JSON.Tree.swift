public import Byte
import Coder

extension JSON {

    @frozen public struct Tree {
        @inlinable
        public init() {}
    }
}

extension JSON.Tree: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = JSON
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> JSON {
        try JSON.Assemble.from(&input)
    }

    @inlinable
    public func serialize(_ output: borrowing JSON, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(output.value, into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing JSON) throws(JSON.Error) -> JSON {
        copy output
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> JSON {
        json
    }
}

extension JSON: JSON.Coded {

    @inlinable
    public static var coder: JSON.Tree { JSON.Tree() }
}

extension JSON.Tree: Swift.Equatable {}
extension JSON.Tree: Swift.Hashable {}
