#if Foundation
    import IETF_RFC_8259
    import JSON_Standard_Library_Integration

    extension Swift.DecodingError {

        internal static func mismatch(
            _ type: Any.Type,
            found value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) -> Swift.DecodingError {
            let context = Context(codingPath: codingPath, debugDescription: "Expected to decode \(type).")
            return value.isNull ? .missing(type, context) : .mismatch(type, context)
        }
    }
#endif
