#if IETF_RFC_5322
    public import IETF_RFC_5322
    public import JSON
    import Byte
    import Cursor

    extension IETF.RFC.`5322`.DateTime: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: IETF.RFC.`5322`.DateTime) -> JSON {
            .string(text(of: value))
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
        internal static func text(of value: IETF.RFC.`5322`.DateTime) -> String {
            var bytes: [Byte] = []
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                try IETF.RFC.`5322`.DateTime.Coder<ArraySlice<Byte>, [Byte]>().serialize(value, into: &bytes)
            } catch {
                preconditionFailure("an RFC 5322 date-time did not serialize: \(error)")
            }
            return String(decoding: bytes.map { $0.bitPattern }, as: UTF8.self)
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`5322`.DateTime {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                var input = ArraySlice(text.utf8.map { Byte($0) })
                return try IETF.RFC.`5322`.DateTime.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
            } catch {
                throw .typeMismatch(expected: "RFC 5322 date-time", got: "\"\(text)\" (\(error))")
            }
        }
    }
#endif

#if IETF_RFC_5322
    extension IETF.RFC.`5322`.DateTime {

        /// The JSON coder of an RFC 5322 date-time: a string, as `JSON.Serializable` reads it.
        ///
        /// The type has a coder of its own, for bytes. This one differs in its type, so that
        /// `JSON.Coded` members and `JSON.Optional` take the JSON one.
        @inlinable
        public static var coder: JSON.Serialized<IETF.RFC.`5322`.DateTime> { JSON.Serialized() }
    }
#endif
