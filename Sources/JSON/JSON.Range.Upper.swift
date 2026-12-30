public import Byte
public import Coder

extension JSON.Range {

    @frozen public struct Upper {
        public let bound: Bound

        @inlinable
        public init(_ bound: Bound) {
            self.bound = bound
        }
    }
}

extension JSON.Range.Upper: Sendable where Bound: Sendable {}

extension JSON.Range.Upper: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::PartialRangeUpTo<Bound.Output>
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { .array(bound.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::PartialRangeUpTo<Bound.Output> {
        ..<(try JSON.Inline<1, Bound>(bound).parse(&input))[0]
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::PartialRangeUpTo<Bound.Output>, into buffer: inout [Byte]) throws(JSON.Error) {
        try JSON.Inline<1, Bound>(bound).serialize([(copy output).upperBound], into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Swift::PartialRangeUpTo<Bound.Output>) throws(JSON.Error) -> JSON {
        try JSON.Inline<1, Bound>(bound).json([(copy output).upperBound])
    }
}
