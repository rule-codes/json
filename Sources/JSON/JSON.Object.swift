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
        var count = 0
        for _ in repeat each self.members { count += 1 }
        var members: [JSON.Shape.Member] = []
        members.reserveCapacity(count)
        for member in repeat each self.members {
            members.append(JSON.Shape.Member(key: member.key, shape: member.value.shape, isRequired: member.absent == nil, description: member.description))
        }
        return .object(members)
    }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Output {
        try input.expect(.objectStart)
        var slots: (repeat (each Value).Output?) = (repeat (each members).unread)
        if input.peek() == UInt8(ascii: "}") {
            try input.expect(.objectEnd)
            do throws(JSON.Error) {
                return (repeat try (each members).resolve(each slots))
            } catch {
                throw JSON.Error(error, under: nil, at: input.position())
            }
        }
        while true {
            try input.expect(.string)
            let key = try input.string()
            try input.expect(.colon)
            var found = false
            slots = (repeat try (each members).read(key, from: &input, into: each slots, found: &found))
            if !found { try input.skip() }
            switch try input.next() {
            case .comma: continue

            case .objectEnd:
                do throws(JSON.Error) {
                    return (repeat try (each members).resolve(each slots))
                } catch {
                    throw JSON.Error(error, under: nil, at: input.position())
                }

            default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: input.position().location)
            }
        }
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
