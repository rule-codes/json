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
            guard case .string(let text) = json.value else {
                throw .left(.typeMismatch(expected: "string", got: json.typeName))
            }
            do throws(ISO.`639`.Alpha2.Error) {
                try self.init(text)
            } catch {
                throw .right(error)
            }
        }
    }

    extension ISO.`639`.Alpha2: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`639`.Alpha2 {
            do throws(ISO.`639`.Alpha2.Error) {
                return try ISO.`639`.Alpha2(copy text)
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

    extension ISO.`639`.Alpha2 {

        @inlinable
        public static var coder: Map<String, ISO.`639`.Alpha2, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
