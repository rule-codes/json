import Cardinal
import IETF_RFC_8259
import JSON

extension JSON.Decoder {

    internal struct Document {

        internal let bytes: ArraySlice<Byte>

        internal let tally: Tally?
    }
}

extension JSON.Decoder.Document {

    internal static var depth: Int { 512 }

    internal init(checking bytes: ArraySlice<Byte>, tally: Tally? = nil) throws(IETF.RFC.`8259`.Error) {
        try JSON.Decode.Implementation.check(bytes.span, depth: Self.depth)
        self.init(bytes: bytes, tally: tally)
    }

    internal func part(from start: UInt64, to end: UInt64) -> Self {
        Self(bytes: bytes.prefix(Int(clamping: end)).dropFirst(Int(clamping: start)), tally: tally)
    }

    internal var first: UInt8? {
        let byte = bytes.first { byte in
            switch byte.underlying {
            case 0x20, 0x09, 0x0A, 0x0D: false
            default: true
            }
        }
        return byte?.underlying
    }

    internal func value() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let value = try JSON.Decode.Implementation.parse(bytes.span, depth: Self.depth)
        tally?.add(value.size)
        return value
    }

    internal func members() throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, source: JSON.Decoder.Source)]? {
        guard first == 0x7B else { return nil }
        let members = try JSON.Decode.Implementation.members(bytes.span, depth: Self.depth)
        tally?.add(Cardinal(UInt(clamping: members.count)))
        return members.map { (key: $0.key, source: .text(part(from: $0.start, to: $0.end))) }
    }

    internal func elements() throws(IETF.RFC.`8259`.Error) -> [JSON.Decoder.Source]? {
        guard first == 0x5B else { return nil }
        return try JSON.Decode.Implementation.elements(bytes.span, depth: Self.depth).map { .text(part(from: $0.start, to: $0.end)) }
    }
}

extension IETF.RFC.`8259`.Value {

    internal var size: Cardinal {
        switch self {
        case .null, .bool, .number, .string: .one
        case .array(let array): array.reduce(.one) { $0.add.saturating($1.size) }
        case .object(let object): object.reduce(.one) { $0.add.saturating($1.value.size) }
        }
    }
}
