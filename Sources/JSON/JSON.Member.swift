public import ASCII
public import Byte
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
    internal func add(to count: inout Int) { count &+= 1 }

    @inlinable
    internal func read(
        _ key: Swift::String,
        from input: inout JSON.Span.Stream,
        into slot: consuming Value.Output?,
        found: inout Swift::Bool
    ) throws(JSON.Error) -> Value.Output? {
        guard !found else { return slot }
        found = try read(key, from: &input, into: &slot)
        return slot
    }

    @inlinable
    public func read(
        _ key: Swift::String,
        from input: inout JSON.Span.Stream,
        into slot: inout Value.Output?
    ) throws(JSON.Error) -> Swift::Bool {
        guard IETF.RFC.`8259`.Object.Name(key) == IETF.RFC.`8259`.Object.Name(self.key) else { return false }
        do throws(JSON.Error) {
            slot = try value.parse(&input)
        } catch {
            throw JSON.Error(error, under: .member(key), at: input.position())
        }
        return true
    }

    @inlinable
    public func resolve(
        _ slot: consuming Value.Output?,
        at input: borrowing JSON.Span.Stream
    ) throws(JSON.Error) -> Value.Output {
        guard let output = slot ?? absent else { throw JSON.Error(.missingKey(key), under: nil, at: input.position()) }
        return output
    }

    @inlinable
    public var shape: JSON.Shape.Member {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape.Member {
        JSON.Shape.Member(key: key, shape: value.shape(in: &trail), isRequired: absent == nil, description: description)
    }

    @inlinable
    public func write(
        _ output: borrowing Value.Output,
        into buffer: inout [Byte],
        separator: inout Byte
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        buffer.append(separator)
        separator = ASCII.Code.comma.byte
        JSON.Encode.encode(.string(key), into: &buffer)
        buffer.append(ASCII.Code.colon.byte)
        try value.serialize(output, into: &buffer)
    }

    @inlinable
    internal func write(
        _ output: borrowing Value.Output,
        into members: inout [(key: Swift::String, value: IETF.RFC.`8259`.Value)]
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        members.append((key, try value.json(output).value))
    }

    @inlinable
    public func write(
        _ output: borrowing Value.Output,
        into members: inout [(Swift::String, JSON)]
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        members.append((key, try value.json(output)))
    }
}
