#if ISO_8601
    public import Coder
    public import ISO_8601_1
    public import JSON

    extension ISO.`8601`.`1`.DateTime: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`8601`.`1`.DateTime {
            do throws(ISO.`8601`.`1`.DateTime.Parser.Error) {
                return try ISO.`8601`.`1`.DateTime(copy text)
            } catch {
                throw .typeMismatch(expected: "ISO 8601 date and time", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing ISO.`8601`.`1`.DateTime) throws(JSON.Error) -> String {
            value.description
        }

        @inlinable
        public static var coder: Map<String, ISO.`8601`.`1`.DateTime, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
