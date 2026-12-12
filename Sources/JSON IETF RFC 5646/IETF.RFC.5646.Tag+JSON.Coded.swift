#if IETF_RFC_5646
    public import IETF_RFC_5646
    public import JSON

    extension IETF.RFC.`5646`.Tag: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: IETF.RFC.`5646`.Tag) -> JSON {
            .string(value.value)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`5646`.Tag {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> IETF.RFC.`5646`.Tag {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`5646`.Tag {
            do throws(IETF.RFC.`5646`.Error) {
                return try IETF.RFC.`5646`.Tag(text)
            } catch {
                throw .typeMismatch(expected: "RFC 5646 language tag", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension IETF.RFC.`5646`.Tag: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<IETF.RFC.`5646`.Tag> { JSON.Serialized() }
    }
#endif
