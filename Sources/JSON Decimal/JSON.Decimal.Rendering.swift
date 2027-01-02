#if Decimal
    import Decimal
    import JSON

    extension JSON.Decimal {

        internal struct Rendering: Swift::RangeReplaceableCollection {

            internal var text: Swift::String = ""
        }
    }

    extension JSON.Decimal.Rendering {

        internal var startIndex: Swift::String.Index { text.startIndex }

        internal var endIndex: Swift::String.Index { text.endIndex }

        internal subscript(position: Swift::String.Index) -> UInt8 { text.utf8[position] }

        internal func index(after position: Swift::String.Index) -> Swift::String.Index {
            text.utf8.index(after: position)
        }

        internal mutating func append(_ unit: UInt8) {
            text.append(Swift::Character(Swift::Unicode.Scalar(unit)))
        }

        internal mutating func replaceSubrange<Units: Swift::Collection<UInt8>>(
            _ range: Swift::Range<Swift::String.Index>,
            with units: Units
        ) {
            text.replaceSubrange(range, with: units.lazy.map { Swift::Character(Swift::Unicode.Scalar($0)) })
        }
    }
#endif
