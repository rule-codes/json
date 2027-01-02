public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Object<each Value: JSON.Coding> {

        public let members: (repeat JSON.Member<each Value>)

        @inlinable
        public init(_ members: repeat JSON.Member<each Value>) {
            self.members = (repeat each members)
        }
    }
}

extension JSON.Object: Sendable where repeat JSON.Member<each Value>: Sendable {}

extension JSON.Object {

    @inlinable
    internal var count: Int {
        var count = 0
        repeat (each members).add(to: &count)
        return count
    }
}

extension JSON.Object: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape {
        var members: [JSON.Shape.Member] = []
        members.reserveCapacity(count)
        repeat members.append((each self.members).shape(in: &trail))
        return .object(members)
    }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Output {
        var slots: (repeat (each Value).Output?) = (repeat (each members).unread)
        var place = JSON.Span.Stream.Place.first
        while let key = try input.member(at: &place) {
            var found = false
            slots = (repeat try (each members).read(key, from: &input, into: each slots, found: &found))
            if !found { try input.skip() }
        }
        return (repeat try (each members).resolve(each slots, at: input))
    }

    @inlinable
    public func parse(json: JSON) throws(JSON.Error) -> Output {
        guard case .object(let object) = json.value else { throw .typeMismatch(expected: "object", got: json.typeName) }
        var slots: (repeat (each Value).Output?) = (repeat (each members).unread)
        for (name, value) in object {
            var found = false
            slots = (repeat try (each members).read(name, from: JSON(value), into: each slots, found: &found))
        }
        return (repeat try (each members).resolve(each slots))
    }

    @inlinable
    public func serialize(
        _ output: borrowing Output,
        into buffer: inout [Byte]
    ) throws(JSON.Error) {
        var separator = ASCII.Code.leftBrace.byte
        repeat try (each members).write(each output, into: &buffer, separator: &separator)
        if separator == ASCII.Code.leftBrace.byte { buffer.append(separator) }
        buffer.append(ASCII.Code.rightBrace.byte)
    }

    @inlinable
    public func json(_ output: borrowing Output) throws(JSON.Error) -> JSON {
        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(count)
        repeat try (each self.members).write(each output, into: &members)
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}

extension JSON.Object {
    public typealias Output = (repeat (each Value).Output)
}
