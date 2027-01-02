public import ASCII
public import Byte
public import Coder

extension JSON {

    @frozen public struct Set<Element: JSON.Coding> where Element.Output: Hashable {
        public let element: Element

        @inlinable
        public init(_ element: Element) {
            self.element = element
        }
    }
}

extension JSON.Set: Sendable where Element: Sendable {}

extension JSON.Set: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::Set<Element.Output>
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { .array(element.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::Set<Element.Output> {
        Swift::Set(try JSON.Array(element).parse(&input))
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Swift::Set<Element.Output> {
        Swift::Set(try JSON.Array(element).parse(json: json))
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::Set<Element.Output>, into buffer: inout [Byte]) throws(JSON.Error) {
        var texts: [[Byte]] = []
        texts.reserveCapacity(output.count)
        for value in copy output {
            var text: [Byte] = []
            try element.serialize(value, into: &text)
            texts.append(text)
        }
        texts.sort { $0.lexicographicallyPrecedes($1) { $0.bitPattern < $1.bitPattern } }
        buffer.append(ASCII.Code.leftBracket.byte)
        var separator: Byte? = nil
        for text in texts {
            if let separator { buffer.append(separator) }
            separator = ASCII.Code.comma.byte
            buffer.append(contentsOf: text)
        }
        buffer.append(ASCII.Code.rightBracket.byte)
    }
}

extension JSON.Set: Swift.Equatable where Element: Swift.Equatable {}
extension JSON.Set: Swift.Hashable where Element: Swift.Hashable {}
