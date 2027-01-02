public import Byte
import Coder
import IETF_RFC_8259

extension JSON {

    @frozen public struct Choice<Value: Swift.LosslessStringConvertible & Swift.Equatable> {
        public let values: [Value]

        @inlinable
        public init(_ values: [Value]) {
            self.values = values
        }
    }
}

extension JSON.Choice where Value: Swift.CaseIterable {

    @inlinable
    public init() {
        self.init(Swift.Array(Value.allCases))
    }
}

extension JSON.Choice: Sendable where Value: Sendable {}

extension JSON.Choice: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Value
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .choice(values.map { $0.description }) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Value {
        try parse(name: try JSON.String().parse(&input))
    }

    @inlinable
    public func parse(name text: Swift::String) throws(JSON.Error) -> Value {
        guard let value = Value(text), let choice = values.first(where: { $0 == value }),
            choice.description != text || IETF.RFC.`8259`.Object.Name(choice.description) == IETF.RFC.`8259`.Object.Name(text)
        else {
            throw .typeMismatch(expected: "one of \(values)", got: "\"\(text)\"")
        }
        return value
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout [Byte]) throws(JSON.Error) {
        JSON.Encode.encode(.string((copy output).description), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Value) throws(JSON.Error) -> JSON {
        .string((copy output).description)
    }
}

extension JSON.Choice: JSON.Keying {

    @inlinable
    public func name(_ output: borrowing Value) throws(JSON.Error) -> Swift::String {
        (copy output).description
    }
}

extension JSON.Choice: Swift.Equatable where Value: Swift.Equatable {}
extension JSON.Choice: Swift.Hashable where Value: Swift.Hashable {}
