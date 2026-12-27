import IETF_RFC_8259

extension JSON.Encode {

    package struct Bytes {
        package var storage: [Byte] = []

        package init() {}
    }
}

extension JSON.Encode.Bytes: Swift.RangeReplaceableCollection {
    package var startIndex: Int { 0 }

    package var endIndex: Int { storage.endIndex }

    package subscript(position: Int) -> UInt8 { storage[position].bitPattern }

    package func index(after position: Int) -> Int { storage.index(after: position) }

    package mutating func replaceSubrange<Replacement: Swift.Collection<UInt8>>(
        _ subrange: Range<Int>,
        with replacement: Replacement
    ) {
        storage.replaceSubrange(subrange, with: replacement.lazy.map(Byte.init(bitPattern:)))
    }

    package mutating func append(_ unit: UInt8) {
        storage.append(Byte(bitPattern: unit))
    }

    package mutating func append<Units: Swift.Sequence<UInt8>>(contentsOf units: Units) {
        storage.append(contentsOf: units.lazy.map(Byte.init(bitPattern:)))
    }
}
