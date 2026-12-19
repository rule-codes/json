extension Cardinal {

    @usableFromInline
    internal static func counted(_ number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Cardinal {
        if let unsigned = number.uint64, let value = UInt(exactly: unsigned) { return Cardinal(value) }
        if let signed = number.int64, let value = UInt(exactly: signed) { return Cardinal(value) }
        throw .typeMismatch(expected: "a count", got: "\(number) (not a whole number from 0)")
    }
}
