public import ASCII
public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Dictionary<Key: JSON.Keying, Value: JSON.Coding> where Key.Output: Hashable {
        public let key: Key
        public let value: Value

        @inlinable
        public init(key: Key, value: Value) {
            self.key = key
            self.value = value
        }
    }
}

extension JSON.Dictionary where Key == JSON.String {

    @inlinable
    public init(_ value: Value) {
        self.init(key: JSON.String(), value: value)
    }
}

extension JSON.Dictionary: Sendable where Key: Sendable, Value: Sendable {}

extension JSON.Dictionary: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = [Key.Output: Value.Output]
    public typealias Buffer = [Byte]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape { .dictionary(value.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> [Key.Output: Value.Output] {
        try input.expect(.objectStart)
        if input.peek() == UInt8(ascii: "}") {
            try input.expect(.objectEnd)
            return [:]
        }
        var members: [Key.Output: Value.Output] = [:]
        while true {
            let name = try key.parse(name: try JSON.String().parse(&input))
            try input.expect(.colon)
            members[name] = try value.parse(&input)
            switch try input.next() {
            case .comma: continue
            case .objectEnd: return members
            default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: input.position().location)
            }
        }
    }

    @inlinable
    public func serialize(_ output: borrowing [Key.Output: Value.Output], into buffer: inout [Byte]) throws(JSON.Error) {
        var members: [(name: Swift::String, element: Value.Output)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            members.append((try key.name(name), element))
        }
        members.sort { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
        var separator = ASCII.Code.leftBrace.byte
        for (name, element) in members {
            buffer.append(separator)
            separator = ASCII.Code.comma.byte
            JSON.Encode.encode(.string(name), into: &buffer)
            buffer.append(ASCII.Code.colon.byte)
            try value.serialize(element, into: &buffer)
        }
        if separator == ASCII.Code.leftBrace.byte { buffer.append(separator) }
        buffer.append(ASCII.Code.rightBrace.byte)
    }

    @inlinable
    public func json(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> JSON {
        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            members.append((key: try key.name(name), value: try value.json(element).value))
        }
        members.sort { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}

extension JSON.Dictionary: Swift.Equatable where Key: Swift.Equatable, Value: Swift.Equatable {}
extension JSON.Dictionary: Swift.Hashable where Key: Swift.Hashable, Value: Swift.Hashable {}
