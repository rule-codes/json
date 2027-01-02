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
        let lower = ends[0]
        let upper = ends[1]
        guard lower <= upper else {
            throw .typeMismatch(expected: "a lower bound not above the upper bound", got: "\(lower) above \(upper)")
        }
        return lower..<upper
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
