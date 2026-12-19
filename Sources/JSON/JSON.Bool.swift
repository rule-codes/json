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
    public func serialize(_ output: borrowing Output, into buffer: inout [UInt8]) throws(JSON.Error) {
        JSON.Encode.encode(.bool(copy output), into: &buffer)
    }
}
