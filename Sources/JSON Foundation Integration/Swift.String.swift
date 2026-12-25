#if Foundation
    import IETF_RFC_8259

    extension Swift.String {

        internal init(
            represented value: IETF.RFC.`8259`.Value,
            for type: Any.Type,
            codingPath: [any CodingKey]
        ) throws(Swift.DecodingError) {
            guard case .string(let text) = value else {
                throw .mismatch(value.isNull ? type : Swift.String.self, found: value, codingPath: codingPath)
            }
            self = text
        }
    }
#endif
