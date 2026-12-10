public import Coder

extension JSON {

    @frozen public struct Dictionary<Value: JSON.Coding> {
        public let value: Value

        @inlinable
        public init(_ value: Value) {
            self.value = value
        }
    }
}

extension JSON.Dictionary: Sendable where Value: Sendable {}

extension JSON.Dictionary: JSON.Coding {
    public typealias Input = JSON.Span.Stream
    public typealias Output = [Swift::String: Value.Output]
    public typealias Buffer = [UInt8]
    public typealias Failure = JSON.Error

    @inlinable
    public var shape: JSON.Shape { .dictionary(value.shape) }

    @inlinable
    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> [Swift::String: Value.Output] {
        try input.expect(.objectStart)
        var members: [Swift::String: Value.Output] = [:]
        if input.peek() == UInt8(ascii: "}") {
            try input.expect(.objectEnd)
            return members
        }
        while true {
            try input.expect(.string)
            let key = try input.string()
            try input.expect(.colon)
            members[key] = try value.parse(&input)
            switch try input.next() {
            case .comma: continue
            case .objectEnd: return members
            default: throw .invalidSyntax(message: "expected ',' or '}' in an object", location: input.position().location)
            }
        }
    }

    @inlinable
    public func serialize(_ output: borrowing [Swift::String: Value.Output], into buffer: inout [UInt8]) throws(JSON.Error) {
        var separator = UInt8(ascii: "{")
        for (key, element) in (copy output).sorted(by: { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }) {
            buffer.append(separator)
            separator = UInt8(ascii: ",")
            JSON.Encode.encode(.string(key), into: &buffer)
            buffer.append(UInt8(ascii: ":"))
            try value.serialize(element, into: &buffer)
        }
        if separator == UInt8(ascii: "{") { buffer.append(separator) }
        buffer.append(UInt8(ascii: "}"))
    }
}
