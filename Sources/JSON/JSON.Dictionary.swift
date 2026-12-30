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
    public typealias Buffer = [UInt8]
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
    public func serialize(_ output: borrowing [Key.Output: Value.Output], into buffer: inout [UInt8]) throws(JSON.Error) {
        try JSON.Pairs(value).serialize(try named(output), into: &buffer)
    }

    @inlinable
    public func json(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> JSON {
        try JSON.Pairs(value).json(try named(output))
    }
}

extension JSON.Dictionary {

    @inlinable
    internal func named(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> [(Swift::String, Value.Output)] {
        var members: [(Swift::String, Value.Output)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            members.append((try key.name(name), element))
        }
        members.sort { $0.0.utf8.lexicographicallyPrecedes($1.0.utf8) }
        return members
    }
}

extension JSON.Dictionary: Swift.Equatable where Key: Swift.Equatable, Value: Swift.Equatable {}
extension JSON.Dictionary: Swift.Hashable where Key: Swift.Hashable, Value: Swift.Hashable {}
