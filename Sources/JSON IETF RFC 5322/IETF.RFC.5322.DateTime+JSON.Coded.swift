#if IETF_RFC_5322
    public import IETF_RFC_5322
    public import JSON

    extension IETF.RFC.`5322`.DateTime: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: IETF.RFC.`5322`.DateTime) -> JSON {
            .string(value.description)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`5322`.DateTime {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> IETF.RFC.`5322`.DateTime {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`5322`.DateTime {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                return try IETF.RFC.`5322`.DateTime(text)
            } catch {
                throw .typeMismatch(expected: "RFC 5322 date-time", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<IETF.RFC.`5322`.DateTime> { JSON.Serialized() }
    }
#endif
