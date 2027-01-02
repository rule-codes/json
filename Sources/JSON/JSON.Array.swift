public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Array<Element: JSON.Coding> {
        public let element: Element

        @inlinable
        public init(_ element: Element) {
            self.element = element
        }
    }
}

extension JSON.Array: Sendable where Element: Sendable {}

extension JSON.Array: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = [Element.Output]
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
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> [Element.Output] {
        try input.expect(.arrayStart)
        if input.peek() == UInt8(ascii: "]") {
            try input.expect(.arrayEnd)
            return []
        }
        var elements: [Element.Output] = []
        elements.reserveCapacity(4)
        while true {
            do throws(JSON.Error) {
                elements.append(try element.parse(&input))
            } catch {
                throw JSON.Error(error, under: .index(elements.count), at: input.position())
            }
            switch try input.next() {
            case .comma: continue
            case .arrayEnd: return elements
            default: throw .invalidSyntax(message: "expected ',' or ']' in an array", location: input.position().location)
            }
        }
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> [Element.Output] {
        guard case .array(let values) = json.value else { throw .typeMismatch(expected: "array", got: json.typeName) }
        var elements: [Element.Output] = []
        elements.reserveCapacity(values.count)
        for value in values {
            do throws(JSON.Error) {
                elements.append(try element.parse(json: JSON(value)))
            } catch {
                throw JSON.Error(error, under: .index(elements.count))
            }
        }
        return elements
    }

    @inlinable
    public func serialize(_ output: borrowing [Element.Output], into buffer: inout [Byte]) throws(JSON.Error) {
        buffer.append(ASCII.Code.leftBracket.byte)
        var separator: Byte? = nil
        var index = 0
        for value in copy output {
            if let separator { buffer.append(separator) }
            separator = ASCII.Code.comma.byte
            do throws(JSON.Error) {
                try element.serialize(value, into: &buffer)
            } catch {
                throw JSON.Error(error, under: .index(index))
            }
            index += 1
        }
        buffer.append(ASCII.Code.rightBracket.byte)
    }

    @inlinable
    public func json(_ output: borrowing [Element.Output]) throws(JSON.Error) -> JSON {
        var elements: [IETF.RFC.`8259`.Value] = []
        elements.reserveCapacity(output.count)
        for value in copy output {
            do throws(JSON.Error) {
                elements.append(try element.json(value).value)
            } catch {
                throw JSON.Error(error, under: .index(elements.count))
            }
        }
        return JSON(.array(IETF.RFC.`8259`.Array(elements)))
    }
}

extension JSON.Array: Swift.Equatable where Element: Swift.Equatable {}
extension JSON.Array: Swift.Hashable where Element: Swift.Hashable {}
