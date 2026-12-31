#if ISO_3166
    public import Coder
    public import ISO_3166_1
    public import JSON

    extension ISO.`3166`.`1`.Code: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`3166`.`1`.Code {
            do throws(ISO.`3166`.`1`.Error) {
                return try ISO.`3166`.`1`.Code(copy text)
            } catch {
                throw .typeMismatch(expected: "ISO 3166-1 country code", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ code: borrowing ISO.`3166`.`1`.Code) throws(JSON.Error) -> String {
            code.description
        }

        @inlinable
        public static var coder: Map<String, ISO.`3166`.`1`.Code, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
