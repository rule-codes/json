#if Foundation
    import IETF_RFC_8259
    import JSON
    import JSON_Standard_Library_Integration

    extension Swift.String {

        internal init(represented value: IETF.RFC.`8259`.Value, for type: Any.Type) throws(JSON.Unreadable) {
            guard case .string(let text) = value else {
                throw .mismatch(value.isNull ? type : Swift.String.self)
            }
            self = text
        }
    }
#endif
