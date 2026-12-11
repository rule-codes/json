#if ISO_4217
    public import ISO_4217
    public import JSON

    extension ISO.`4217`.Code: JSON.Serializable {

        @inlinable
        public static var shape: JSON.Shape { .string }

        @inlinable
        public static func serialize(_ value: ISO.`4217`.Code) -> JSON {
            .string(value.value)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> ISO.`4217`.Code {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> ISO.`4217`.Code {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> ISO.`4217`.Code {
            do throws(ISO.`4217`.Code.Error) {
                return try ISO.`4217`.Code(text)
            } catch {
                throw .typeMismatch(expected: "ISO 4217 currency code", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension ISO.`4217`.Code: JSON.Coded {

        @inlinable
        public static var coder: JSON.Serialized<ISO.`4217`.Code> { JSON.Serialized() }
    }
#endif
