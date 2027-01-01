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
        shape(of: record, named: name) { trail in .object(members(&trail)) }
    }

    @inlinable
    public mutating func union<Union>(
        _ union: Union.Type,
        named name: Swift::String,
        names: [Swift::String],
        members: (inout Self) -> [JSON.Shape.Member]
    ) -> JSON.Shape {
        shape(of: union, named: name) { trail in
            let shapes = (names.isEmpty ? [] : [JSON.Shape.choice(names)]) + members(&trail).map { .object([$0]) }
            return shapes.count == 1 ? shapes[0] : .union(shapes)
        }
    }

    @inlinable
    internal mutating func shape<Value>(
        of value: Value.Type,
        named name: Swift::String,
        _ made: (inout Self) -> JSON.Shape
    ) -> JSON.Shape {
        if let name = base.enter(ObjectIdentifier(value), named: name) { return .reference(name) }
        let shape = made(&self)
        guard let name = base.leave(named: name) else { return shape }
        return .named(name, shape)
    }

    @inlinable
    public mutating func name(_ name: Swift::String, for identity: ObjectIdentifier) -> Swift::String {
        base.name(name, for: identity)
    }
}

extension JSON.Shape.Trail: Swift.Sendable {}
