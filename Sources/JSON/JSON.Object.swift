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

extension JSON.Object: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape {
        var count = 0
        for _ in repeat each self.members { count += 1 }
        var members: [JSON.Shape.Member] = []
        members.reserveCapacity(count)
        for member in repeat each self.members { members.append(member.shape(in: &trail)) }
        return .object(members)
    }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Output {
        var slots: (repeat (each Value).Output?) = (repeat (each members).unread)
        var isFirst = true
        while let key = try input.member(isFirst: &isFirst) {
            var found = false
            slots = (repeat try (each members).read(key, from: &input, into: each slots, found: &found))
            if !found { try input.skip() }
        }
        return (repeat try (each members).resolve(each slots, at: input))
    }

    @inlinable
    public func serialize(
        _ output: borrowing Output,
        into buffer: inout [UInt8]
    ) throws(JSON.Error) {
        var separator = UInt8(ascii: "{")
        repeat try (each members).write(each output, into: &buffer, separator: &separator)
        if separator == UInt8(ascii: "{") { buffer.append(separator) }
        buffer.append(UInt8(ascii: "}"))
    }

    @inlinable
    public func json(_ output: borrowing Output) throws(JSON.Error) -> JSON {
        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []
        var count = 0
        for _ in repeat each self.members { count += 1 }
        members.reserveCapacity(count)
        repeat try (each self.members).write(each output, into: &members)
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}

extension JSON.Object {
    public typealias Output = (repeat (each Value).Output)
}
