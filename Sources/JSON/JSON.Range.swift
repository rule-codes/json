public import Byte
public import Coder

extension JSON {

    @frozen public struct Range<Bound: JSON.Coding> where Bound.Output: Comparable {
        public let bound: Bound

        @inlinable
        public init(_ bound: Bound) {
            self.bound = bound
        }
    }
}

extension JSON.Range: Sendable where Bound: Sendable {}

extension JSON.Range: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::Range<Bound.Output>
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
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::Range<Bound.Output> {
        let ends = try JSON.Inline<2, Bound>(bound).parse(&input)
        guard ends[0] <= ends[1] else {
            throw .typeMismatch(expected: "a lower bound not above the upper bound", got: "\(ends[0]) above \(ends[1])")
        }
        return ends[0]..<ends[1]
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::Range<Bound.Output>, into buffer: inout [Byte]) throws(JSON.Error) {
        let range = copy output
        try JSON.Inline<2, Bound>(bound).serialize([range.lowerBound, range.upperBound], into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing Swift::Range<Bound.Output>) throws(JSON.Error) -> JSON {
        let range = copy output
        return try JSON.Inline<2, Bound>(bound).json([range.lowerBound, range.upperBound])
    }
}
