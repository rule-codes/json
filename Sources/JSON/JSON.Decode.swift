public import RFC_8259

extension JSON {

    public enum Decode {}
}

extension JSON.Decode {

    @inlinable
    public static func parse<C: Swift.Collection & Sendable>(
        _ bytes: C,
        maxDepth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value
    where C.Element == Byte, C.Index: Sendable {
        let maxDepth = Int(clamping: maxDepth)
        var parserError: IETF.RFC.`8259`.Error? = nil
        let fastResult: IETF.RFC.`8259`.Value? =
            bytes.withContiguousStorageIfAvailable {
                (buffer: UnsafeBufferPointer<Byte>) -> IETF.RFC.`8259`.Value? in
                let span = unsafe buffer.span
                do {
                    return try Implementation.parse(span, maxDepth: maxDepth)
                } catch let error as IETF.RFC.`8259`.Error {
                    parserError = error
                    return nil
                } catch {
                    parserError = nil
                    return nil
                }
            }
            .flatMap { $0 }
        if let value = fastResult { return value }
        if let err = parserError { throw err }
        let array = Swift.Array(bytes)
        return try array.withUnsafeBufferPointer {
            (buffer: UnsafeBufferPointer<Byte>) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value in
            try unsafe Implementation.parse(buffer.span, maxDepth: maxDepth)
        }
    }
}

extension JSON.Decode {

    @inlinable
    public static func parse(
        _ string: String,
        maxDepth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let byteArray = [Byte](utf8: string)
        return try parse(byteArray, maxDepth: maxDepth)
    }
}

extension JSON.Decode {

    @inlinable
    public static func parse(
        _ string: Substring,
        maxDepth: Cardinal = 512
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        let byteArray: [Byte] = string.utf8.map(Byte.init(bitPattern:))
        return try parse(byteArray, maxDepth: maxDepth)
    }
}

extension JSON.Decode {

    @available(*, deprecated, message: "rewrite: parse($0, maxDepth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse<C: Swift.Collection & Sendable>(
        _ bytes: C,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value
    where C.Element == Byte, C.Index: Sendable {
        try parse(bytes, maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, message: "rewrite: parse($0, maxDepth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse(
        _ string: String,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }

    @available(*, deprecated, message: "rewrite: parse($0, maxDepth: Cardinal(UInt(clamping: $1)))")
    @_disfavoredOverload
    @inlinable
    public static func parse(
        _ string: Substring,
        maxDepth: some BinaryInteger
    ) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try parse(string, maxDepth: Cardinal(UInt(clamping: maxDepth)))
    }
}
