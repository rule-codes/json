public import IETF_RFC_8259

extension JSON {

    @frozen public enum Decode {}
}

extension JSON.Decode {

    @inlinable
    public static func parse<C: Swift.Collection & Sendable>(
        _ bytes: C,
        depth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value
    where C.Element == Byte, C.Index: Sendable {
        let depth = Int(clamping: depth)
        let fast: Result<IETF.RFC.`8259`.Value, IETF.RFC.`8259`.Error>? =
            bytes.withContiguousStorageIfAvailable { (buffer: UnsafeBufferPointer<Byte>) in
                do throws(IETF.RFC.`8259`.Error) {
                    return .success(try Implementation.parse(unsafe buffer.span, depth: depth))
                } catch {
                    return .failure(error)
                }
            }
        if let fast { return try fast.get() }
        let array = Swift.Array(bytes)
        return try array.withUnsafeBufferPointer {
            (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value in
            try unsafe Implementation.parse(buffer.span, depth: depth)
        }
    }
}

extension JSON.Decode {

    @inlinable
    public static func parse(
        _ string: Swift::String,
        depth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let depth = Int(clamping: depth)
        return try string.utf8.span.bytes { (bytes: borrowing Swift::Span<Byte>) throws(IETF.RFC.`8259`.Error) in
            try Implementation.parse(bytes, depth: depth)
        }
    }
}

extension JSON.Decode {

    @inlinable
    public static func parse(
        _ string: Substring,
        depth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let depth = Int(clamping: depth)
        return try string.utf8.span.bytes { (bytes: borrowing Swift::Span<Byte>) throws(IETF.RFC.`8259`.Error) in
            try Implementation.parse(bytes, depth: depth)
        }
    }
}

extension JSON.Decode {

    @available(*, deprecated, message: "rewrite: parse($0, depth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse<C: Swift.Collection & Sendable>(
        _ bytes: C,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value
    where C.Element == Byte, C.Index: Sendable {
        try parse(bytes, depth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, message: "rewrite: parse($0, depth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse(
        _ string: Swift::String,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, depth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, message: "rewrite: parse($0, depth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse(
        _ string: Substring,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, depth: Cardinal(UInt(clamping: maxDepth)))
    }
}

extension JSON.Decode {

    @available(*, deprecated, renamed: "parse(_:depth:)")
    @inlinable
    public static func parse<C: Swift.Collection & Sendable>(
        _ bytes: C,
        maxDepth: Cardinal
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value
    where C.Element == Byte, C.Index: Sendable {
        try parse(bytes, depth: maxDepth)
    }

    @available(*, deprecated, renamed: "parse(_:depth:)")
    @inlinable
    public static func parse(
        _ string: Swift::String,
        maxDepth: Cardinal
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, depth: maxDepth)
    }

    @available(*, deprecated, renamed: "parse(_:depth:)")
    @inlinable
    public static func parse(
        _ string: Substring,
        maxDepth: Cardinal
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, depth: maxDepth)
    }
}
