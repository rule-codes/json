extension Cardinal {

    @usableFromInline
    internal static func counted(_ number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Cardinal {
        guard let value = UInt(exactly: number) else {
            throw .typeMismatch(expected: "a count", got: "\(number) (not a whole number from 0)")
        }
        return Cardinal(value)
    }
}
