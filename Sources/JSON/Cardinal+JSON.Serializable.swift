extension Cardinal: JSON.Serializable {

    @inlinable
    public static var shape: JSON.Shape { .integer }

    @inlinable
    public static func serialize(_ value: Cardinal) -> JSON {
        let number = IETF.RFC.`8259`.Number(UInt64(value.rawValue), original: .init(utf8: value.description))
        return JSON(.number(number))
    }

    @inlinable
    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Cardinal {
        guard case .number(let number) = json.raw else {
            throw .typeMismatch(expected: "a count", got: json.typeName)
        }
        return try counted(number)
    }

    @inlinable
    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Cardinal {
        guard let token = try events.next() else {
            throw .typeMismatch(expected: "a count", got: "end of input")
        }
        guard token == .number else {
            throw .typeMismatch(expected: "a count", got: token.description)
        }
        return try counted(try events.number())
    }

    @usableFromInline
    internal static func counted(_ number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Cardinal {
        if let unsigned = number.uint64, let value = UInt(exactly: unsigned) { return Cardinal(value) }
        if let signed = number.int64, let value = UInt(exactly: signed) { return Cardinal(value) }
        throw .typeMismatch(expected: "a count", got: "\(number) (not a whole number from 0)")
    }
}
