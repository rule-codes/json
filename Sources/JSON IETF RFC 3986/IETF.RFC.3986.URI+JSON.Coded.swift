#if IETF_RFC_3986
    public import IETF_RFC_3986
    public import JSON

    extension IETF.RFC.`3986`.URI: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: IETF.RFC.`3986`.URI) -> JSON {
            .string(value.value)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI(text)
            } catch {
                throw .typeMismatch(expected: "RFC 3986 URI", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension IETF.RFC.`3986`.URI: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<IETF.RFC.`3986`.URI> { JSON.Serialized() }
    }
#endif
