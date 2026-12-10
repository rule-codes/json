import IETF_RFC_8259

extension JSON.Encode {

    internal struct Bytes {
        internal var storage: [Byte] = []
    }
}

extension JSON.Encode.Bytes: Swift.RangeReplaceableCollection {
    internal var startIndex: Int { storage.startIndex }

    internal var endIndex: Int { storage.endIndex }

    internal subscript(position: Int) -> UInt8 { storage[position].bitPattern }

    internal func index(after position: Int) -> Int { position + 1 }

    internal mutating func replaceSubrange<Replacement: Swift.Collection<UInt8>>(
        _ subrange: Range<Int>,
        with replacement: Replacement
    ) {
        storage.replaceSubrange(subrange, with: replacement.lazy.map(Byte.init(bitPattern:)))
    }

    internal mutating func append(_ unit: UInt8) {
        storage.append(Byte(bitPattern: unit))
    }

    internal mutating func append<Units: Swift.Sequence<UInt8>>(contentsOf units: Units) {
        storage.append(contentsOf: units.lazy.map(Byte.init(bitPattern:)))
    }

    internal mutating func reserveCapacity(_ capacity: Int) {
        storage.reserveCapacity(capacity)
    }
}
