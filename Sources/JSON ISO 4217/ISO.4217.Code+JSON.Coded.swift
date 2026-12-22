#if ISO_4217
    public import ISO_4217
    public import Coder
    public import JSON

    extension ISO.`4217`.Code: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`4217`.Code {
            do throws(ISO.`4217`.Code.Error) {
                return try ISO.`4217`.Code(copy text)
            } catch {
                throw .typeMismatch(expected: "ISO 4217 currency code", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing ISO.`4217`.Code) throws(JSON.Error) -> String {
            value.value
        }

        @inlinable
        public static var coder: Map<String, ISO.`4217`.Code, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
