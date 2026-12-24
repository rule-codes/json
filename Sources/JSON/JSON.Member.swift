public import Coder
public import IETF_RFC_8259

extension JSON {

    // UNFROZEN: member options sit next to the key; more may join them, such as other keys
    public struct Member<Value: JSON.Coding> {
        public let key: Swift::String
        public let value: Value
        public let absent: Value.Output?
        public let description: Swift::String?

        @inlinable
        public init(_ key: Swift::String, _ value: Value, absent: Value.Output? = nil, description: Swift::String? = nil) {
            self.key = key
            self.value = value
            self.absent = absent
            self.description = description
        }
    }
}

extension JSON.Member: Sendable where Value: Sendable, Value.Output: Sendable {}

extension JSON.Member {

    @inlinable
    internal var unread: Value.Output? { nil }

    @inlinable
    internal func read(
        _ key: Swift::String,
        from input: inout JSON.Span.Stream,
        into slot: consuming Value.Output?,
        found: inout Swift::Bool
    ) throws(JSON.Error) -> Value.Output? {
        guard !found, IETF.RFC.`8259`.Object.Name(key) == IETF.RFC.`8259`.Object.Name(self.key) else { return slot }
        found = true
        do throws(JSON.Error) {
            return try value.parse(&input)
        } catch {
            throw JSON.Error(error, under: .member(key), at: input.position())
        }
    }

    @inlinable
    internal func resolve(_ slot: consuming Value.Output?) throws(JSON.Error) -> Value.Output {
        guard let output = slot ?? absent else { throw .missingKey(key) }
        return output
    }

    @inlinable
    internal func write(
        _ output: borrowing Value.Output,
        into buffer: inout [UInt8],
        separator: inout UInt8
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        buffer.append(separator)
        separator = UInt8(ascii: ",")
        JSON.Encode.encode(.string(key), into: &buffer)
        buffer.append(UInt8(ascii: ":"))
        try value.serialize(output, into: &buffer)
    }

    @inlinable
    internal func write(
        _ output: borrowing Value.Output,
        into members: inout [(key: Swift::String, value: IETF.RFC.`8259`.Value)]
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        members.append((key: key, value: try value.json(output).value))
    }
}
