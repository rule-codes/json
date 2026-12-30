#if Foundation
    public import Foundation
    import IETF_RFC_8259
    public import JSON
    import JSON_Standard_Library_Integration

    extension JSON.Foundation {

        public static func encode<T: Swift.Encodable>(_ value: T) throws(Swift.EncodingError) -> Data {
            let json = try JSON(encoding: value, form: .represented)
            let options = IETF.RFC.`8259`.Encode.Options(escapeSlashes: true)
            return unsafe IETF.RFC.`8259`.Encode.encode(json.value, options: options).withUnsafeBytes { unsafe Data($0) }
        }
    }
#endif
