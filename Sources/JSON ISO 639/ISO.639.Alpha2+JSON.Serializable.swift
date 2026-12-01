#if ISO_639
    public import Either
    public import ISO_639
    public import JSON

    extension ISO.`639`.Alpha2 {

        /// The language code a JSON string spells. A value that is not a string fails with the JSON
        /// error, and a string that is not an ISO 639-1 code fails with the code's own error.
        @inlinable
        public init(
            _ json: JSON
        ) throws(Either<JSON.Error, ISO.`639`.Alpha2.Error>) {
            let text: String
            do throws(JSON.Error) {
                text = try String.deserialize(json)
            } catch {
                throw .left(error)
            }
            do throws(ISO.`639`.Alpha2.Error) {
                try self.init(text)
            } catch {
                throw .right(error)
            }
        }
    }

    extension ISO.`639`.Alpha2: JSON.Serializable {

        @inlinable
        public static func serialize(_ value: ISO.`639`.Alpha2) -> JSON {
            .string(value.value)
        }

        @inlinable
        public static func deserialize(_ json: JSON) throws(JSON.Error) -> ISO.`639`.Alpha2 {
            try validated(try String.deserialize(json))
        }

        @inlinable
        public static func deserialize(
            events: inout JSON.Span.EventStream
        ) throws(JSON.Error) -> ISO.`639`.Alpha2 {
            try validated(try String.deserialize(events: &events))
        }

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> ISO.`639`.Alpha2 {
            do throws(ISO.`639`.Alpha2.Error) {
                return try ISO.`639`.Alpha2(text)
            } catch {
                throw .typeMismatch(expected: "ISO 639-1 language code", got: "\"\(text)\" (\(error))")
            }
        }
    }
#endif
