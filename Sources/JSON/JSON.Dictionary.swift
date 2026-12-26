public import Coder
public import IETF_RFC_8259

extension JSON {

    @frozen public struct Dictionary<Key: JSON.Coding, Value: JSON.Coding> where Key.Output: Hashable {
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
        var members: [Key.Output: Value.Output] = [:]
        if input.peek() == UInt8(ascii: "}") {
            try input.expect(.objectEnd)
            return members
        }
        while true {
            let name = try key.parse(&input)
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
        var separator = UInt8(ascii: "{")
        if Key.Output.self == Swift::String.self {
            var members: [(text: Swift::String, name: Key.Output, element: Value.Output)] = []
            members.reserveCapacity(output.count)
            for (name, element) in copy output {
                let written = try key.json(name)
                guard let text = written.value.string else {
                    throw .typeMismatch(expected: "a key written as a string", got: written.typeName)
                }
                members.append((text, name, element))
            }
            members.sort { $0.text.utf8.lexicographicallyPrecedes($1.text.utf8) }
            for (_, name, element) in members {
                buffer.append(separator)
                separator = UInt8(ascii: ",")
                try key.serialize(name, into: &buffer)
                buffer.append(UInt8(ascii: ":"))
                try value.serialize(element, into: &buffer)
            }
        } else {
            var members: [([UInt8], Value.Output)] = []
            members.reserveCapacity(output.count)
            for (name, element) in copy output {
                var text: [UInt8] = []
                try key.serialize(name, into: &text)
                guard text.first == UInt8(ascii: "\"") else {
                    throw .typeMismatch(expected: "a key written as a string", got: Swift::String(decoding: text, as: UTF8.self))
                }
                members.append((text, element))
            }
            members.sort { $0.0.lexicographicallyPrecedes($1.0) }
            for (text, element) in members {
                buffer.append(separator)
                separator = UInt8(ascii: ",")
                buffer.append(contentsOf: text)
                buffer.append(UInt8(ascii: ":"))
                try value.serialize(element, into: &buffer)
            }
        }
        if separator == UInt8(ascii: "{") { buffer.append(separator) }
        buffer.append(UInt8(ascii: "}"))
    }

    @inlinable
    public func json(_ output: borrowing [Key.Output: Value.Output]) throws(JSON.Error) -> JSON {
        var members: [(key: Swift::String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(output.count)
        for (name, element) in copy output {
            let name = try key.json(name)
            guard let text = name.value.string else {
                throw .typeMismatch(expected: "a key written as a string", got: name.typeName)
            }
            members.append((key: text, value: try value.json(element).value))
        }
        members.sort { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
        return JSON(.object(IETF.RFC.`8259`.Object(members)))
    }
}
