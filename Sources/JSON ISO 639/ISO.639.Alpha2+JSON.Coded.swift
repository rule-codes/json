#if ISO_639
    public import Either
    public import ISO_639
    public import JSON
    public import Coder

    extension ISO.`639`.Alpha2 {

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
            events: inout JSON.Span.Stream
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

    extension ISO.`639`.Alpha2 {

        @usableFromInline
        internal static func text(_ code: borrowing ISO.`639`.Alpha2) throws(JSON.Error) -> String {
            code.value
        }
    }

    extension ISO.`639`.Alpha2: JSON.Coded {

        @inlinable
        public static var coder: Map<String, ISO.`639`.Alpha2, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
