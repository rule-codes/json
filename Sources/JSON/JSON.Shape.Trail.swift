public import Coder

extension JSON.Shape {

    public struct Trail {
        @usableFromInline internal var base = Coder::Coder.Trail()

        @inlinable
        public init() {}
    }
}

extension JSON.Shape.Trail {

    @inlinable
    public mutating func record<Record>(
        _ record: Record.Type,
        named name: Swift::String,
        members: (inout Self) -> [JSON.Shape.Member]
    ) -> JSON.Shape {
        if let name = base.enter(ObjectIdentifier(record), named: name) { return .reference(name) }
        let shape = JSON.Shape.object(members(&self))
        guard let name = base.leave(named: name) else { return shape }
        return .named(name, shape)
    }

    @inlinable
    public mutating func name(_ name: Swift::String, for identity: ObjectIdentifier) -> Swift::String {
        base.name(name, for: identity)
    }
}

extension JSON.Shape.Trail: Swift.Sendable {}
