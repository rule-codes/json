public import IETF_RFC_8259

extension JSON {

    @frozen public enum Encode {}
}

extension JSON.Encode {

    @inlinable
    public static func encode(
        _ value: IETF.RFC.`8259`.Value,
        options: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
    ) -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(value, options: options)
    }

    @inlinable
    public static func encode<Buffer: Swift.RangeReplaceableCollection>(
        _ value: IETF.RFC.`8259`.Value,
        into buffer: inout Buffer,
        options: IETF.RFC.`8259`.Encode.Options = IETF.RFC.`8259`.Encode.Options()
    ) where Buffer.Element == UInt8 {
        IETF.RFC.`8259`.Encode.encode(value, into: &buffer, options: options)
    }
}
