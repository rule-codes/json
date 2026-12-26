extension JSON.Shape {

    public struct Trail {
        @usableFromInline internal var open: [ObjectIdentifier] = []
        @usableFromInline internal var names: [ObjectIdentifier: Swift::String] = [:]
        @usableFromInline internal var taken: Swift::Set<Swift::String> = []
        @usableFromInline internal var named: Swift::Set<ObjectIdentifier> = []
        @usableFromInline internal var referred: Swift::Set<ObjectIdentifier> = []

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
        let identity = ObjectIdentifier(record)
        if open.contains(identity) {
            referred.insert(identity)
            return .reference(unique(name, for: identity))
        }
        if named.contains(identity) { return .reference(unique(name, for: identity)) }

        let outer = referred
        referred = []
        open.append(identity)
        let shape = JSON.Shape.object(members(&self))
        open.removeLast()
        let isCircular = !referred.isEmpty
        referred.remove(identity)
        referred.formUnion(outer)

        guard isCircular else { return shape }
        named.insert(identity)
        return .named(unique(name, for: identity), shape)
    }

    @usableFromInline
    internal mutating func unique(_ name: Swift::String, for identity: ObjectIdentifier) -> Swift::String {
        if let known = names[identity] { return known }
        var candidate = name
        var number = 1
        while !taken.insert(candidate).inserted {
            number += 1
            candidate = "\(name)_\(number)"
        }
        names[identity] = candidate
        return candidate
    }
}
