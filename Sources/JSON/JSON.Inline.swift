public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Inline<let count: Int, Element: JSON.Coding> {
        public let element: Element

        @inlinable
        public init(_ element: Element) {
            self.element = element
        }
    }
}

extension JSON.Inline: Sendable where Element: Sendable {}

extension JSON.Inline: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = Swift::InlineArray<count, Element.Output>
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
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Swift::InlineArray<count, Element.Output> {
        try input.expect(.arrayStart)
        let elements = try Swift::InlineArray<count, Element.Output> { (index: Int) throws(JSON.Error) -> Element.Output in
            try element(at: index, from: &input)
        }
        switch try input.next() {
        case .arrayEnd: return elements
        default: throw .typeMismatch(expected: "an array of \(count) elements", got: "more elements")
        }
    }

    @inlinable
    internal func element(at index: Int, from input: inout JSON.Span.Stream) throws(JSON.Error) -> Element.Output {
        if index > 0 {
            switch try input.next() {
            case .comma: break
            case .arrayEnd: throw .typeMismatch(expected: "an array of \(count) elements", got: "\(index) elements")
            default: throw .invalidSyntax(message: "expected ',' or ']' in an array", location: input.position().location)
            }
        } else if input.peek() == UInt8(ascii: "]") {
            throw .typeMismatch(expected: "an array of \(count) elements", got: "0 elements")
        }
        do throws(JSON.Error) {
            return try element.parse(&input)
        } catch {
            throw JSON.Error(error, under: .index(index), at: input.position())
        }
    }

    @inlinable
    public func serialize(_ output: borrowing Swift::InlineArray<count, Element.Output>, into buffer: inout [Byte]) throws(JSON.Error) {
        buffer.append(ASCII.Code.leftBracket.byte)
        for index in output.indices {
            if index > 0 { buffer.append(ASCII.Code.comma.byte) }
            do throws(JSON.Error) {
                try element.serialize(output[index], into: &buffer)
            } catch {
                throw JSON.Error(error, under: .index(index))
            }
        }
        buffer.append(ASCII.Code.rightBracket.byte)
    }

    @inlinable
    public func json(_ output: borrowing Swift::InlineArray<count, Element.Output>) throws(JSON.Error) -> JSON {
        var elements: [IETF.RFC.`8259`.Value] = []
        elements.reserveCapacity(count)
        for index in output.indices {
            do throws(JSON.Error) {
                elements.append(try element.json(output[index]).value)
            } catch {
                throw JSON.Error(error, under: .index(index))
            }
        }
        return JSON(.array(IETF.RFC.`8259`.Array(elements)))
    }
}

extension JSON.Inline: Swift.Equatable where Element: Swift.Equatable {}
extension JSON.Inline: Swift.Hashable where Element: Swift.Hashable {}
