import IETF_RFC_8259
import JSON

extension JSON.Decoder {

    internal struct Document {

        internal let bytes: [Byte]

        internal let depth: Int

        internal let tally: Tally?

        internal init(_ bytes: [Byte], depth: Int, tally: Tally? = nil) throws(IETF.RFC.`8259`.Error) {
            try bytes.withUnsafeBufferPointer { (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) in
                try unsafe JSON.Decode.Implementation.check(buffer.span, depth: depth)
            }
            self.bytes = bytes
            self.depth = depth
            self.tally = tally
        }
    }
}

extension JSON.Decoder.Document {

    internal var all: Range<Int> { 0..<bytes.count }

    internal func first(_ range: Range<Int>) -> UInt8? {
        bytes[range].first { ![0x20, 0x09, 0x0A, 0x0D].contains($0.underlying) }?.underlying
    }

    internal func value(_ range: Range<Int>) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let value = try bytes.withUnsafeBufferPointer { (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) in
            try unsafe JSON.Decode.Implementation.parse(UnsafeBufferPointer(rebasing: buffer[range]).span, depth: depth)
        }
        tally?.built += value.size
        return value
    }

    internal func members(_ range: Range<Int>) throws(IETF.RFC.`8259`.Error) -> [(key: Swift::String, range: Range<Int>)]? {
        guard first(range) == 0x7B else { return nil }
        let members = try bytes.withUnsafeBufferPointer { (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) in
            try unsafe JSON.Decode.Implementation.members(
                UnsafeBufferPointer(rebasing: buffer[range]).span,
                depth: depth,
                offsetBy: range.lowerBound
            )
        }
        tally?.built += members.count
        return members
    }

    internal func elements(_ range: Range<Int>) throws(IETF.RFC.`8259`.Error) -> [Range<Int>]? {
        guard first(range) == 0x5B else { return nil }
        return try bytes.withUnsafeBufferPointer { (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) in
            try unsafe JSON.Decode.Implementation.elements(
                UnsafeBufferPointer(rebasing: buffer[range]).span,
                depth: depth,
                offsetBy: range.lowerBound
            )
        }
    }
}

extension IETF.RFC.`8259`.Value {

    internal var size: Int {
        switch self {
        case .null, .bool, .number, .string: 1
        case .array(let array): array.reduce(1) { $0 + $1.size }
        case .object(let object): object.reduce(1) { $0 + $1.value.size }
        }
    }
}
