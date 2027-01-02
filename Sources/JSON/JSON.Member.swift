public import Byte
public import Coder
public import IETF_RFC_8259

extension JSON {

    // UNFROZEN: member options sit next to the key; more may join them, such as other keys
    public struct Member<Value: JSON.Coding> {
        public let part: JSON.Format.Part<Value>
        public let absent: Value.Output?
        public let description: Swift::String?

        @inlinable
        public init(_ key: Swift::String, _ value: Value, absent: Value.Output? = nil, description: Swift::String? = nil) {
            self.part = JSON.Format.Part(Coder::Coder.Name(key), value)
            self.absent = absent
            self.description = description
        }
    }
}

extension JSON.Member: Sendable where Value: Sendable, Value.Output: Sendable {}

extension JSON.Member {

    @inlinable
    public var key: Swift::String { part.name.text }

    @inlinable
    public var value: Value { part.value }

    @inlinable
    public var unread: Value.Output? { nil }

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
        try part.read(key, from: &input, into: &slot)
    }

    @inlinable
    public func resolve(
        _ slot: consuming Value.Output?,
        at input: borrowing JSON.Span.Stream
    ) throws(JSON.Error) -> Value.Output {
        try part.resolve(slot, absent: absent, at: input)
    }

    @inlinable
    internal func read(
        _ key: Swift::String,
        from json: JSON,
        into slot: consuming Value.Output?,
        found: inout Swift::Bool
    ) throws(JSON.Error) -> Value.Output? {
        guard !found, JSON.Format.matches(key, part.name) else { return slot }
        found = true
        do throws(JSON.Error) {
            return try value.parse(json: json)
        } catch {
            throw JSON.Error(error, under: .member(self.key))
        }
    }

    @inlinable
    internal func resolve(_ slot: consuming Value.Output?) throws(JSON.Error) -> Value.Output {
        if let output = consume slot { return output }
        if let absent { return absent }
        throw JSON.Error(.missingKey(key), under: nil)
    }

    @inlinable
    public var shape: JSON.Shape.Member {
        var trail = JSON.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout JSON.Shape.Trail) -> JSON.Shape.Member {
        part.shape(in: &trail, presence: absent == nil ? .required : .optional, description: description)
    }

    @inlinable
    public func write(
        _ output: borrowing Value.Output,
        into buffer: inout [Byte],
        separator: inout Byte
    ) throws(JSON.Error) {
        try part.write(output, &separator, into: &buffer)
    }

    @inlinable
    internal func write(
        _ output: borrowing Value.Output,
        into members: inout [(key: Swift::String, value: IETF.RFC.`8259`.Value)]
    ) throws(JSON.Error) {
        guard !value.omits(output) else { return }
        do throws(JSON.Error) {
            members.append((key, try value.json(output).value))
        } catch {
            throw JSON.Error(error, under: .member(key))
        }
    }

    @inlinable
    public func write(
        _ output: borrowing Value.Output,
        into members: inout [(Swift::String, JSON)]
    ) throws(JSON.Error) {
        try part.write(output, into: &members)
    }
}
