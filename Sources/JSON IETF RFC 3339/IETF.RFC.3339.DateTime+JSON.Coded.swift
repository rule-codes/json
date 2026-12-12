#if IETF_RFC_3339
    public import IETF_RFC_3339
    public import JSON

    extension IETF.RFC.`3339`.DateTime: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: IETF.RFC.`3339`.DateTime) -> JSON {
            .string(value.rawValue)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(text)
            } catch {
                throw .typeMismatch(expected: "RFC 3339 date-time", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension IETF.RFC.`3339`.DateTime: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<IETF.RFC.`3339`.DateTime> { JSON.Serialized() }
    }
#endif
