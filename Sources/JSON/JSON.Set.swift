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
    public typealias Buffer = [UInt8]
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
    public func serialize(_ output: borrowing Swift::Set<Element.Output>, into buffer: inout [UInt8]) throws(JSON.Error) {
        var texts: [[UInt8]] = []
        texts.reserveCapacity(output.count)
        for value in copy output {
            var text: [UInt8] = []
            try element.serialize(value, into: &text)
            texts.append(text)
        }
        texts.sort { $0.lexicographicallyPrecedes($1) }
        buffer.append(UInt8(ascii: "["))
        var separator: UInt8? = nil
        for text in texts {
            if let separator { buffer.append(separator) }
            separator = UInt8(ascii: ",")
            buffer.append(contentsOf: text)
        }
        buffer.append(UInt8(ascii: "]"))
    }
}

extension JSON.Set: Swift.Equatable where Element: Swift.Equatable {}
extension JSON.Set: Swift.Hashable where Element: Swift.Hashable {}
