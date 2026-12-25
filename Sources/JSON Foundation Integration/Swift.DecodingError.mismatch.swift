#if Foundation
    import IETF_RFC_8259

    extension Swift.DecodingError {

        internal static func mismatch(
            _ type: Any.Type,
            found value: IETF.RFC.`8259`.Value,
            codingPath: [any CodingKey]
        ) -> Swift.DecodingError {
            let context = Context(codingPath: codingPath, debugDescription: "Expected to decode \(type).")
            if value.isNull { return .valueNotFound(type, context) }
            return .typeMismatch(type, context)
        }
    }
#endif
