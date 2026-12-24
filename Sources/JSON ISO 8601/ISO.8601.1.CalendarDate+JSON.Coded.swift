#if ISO_8601
    public import Coder
    public import ISO_8601_1
    public import JSON

    extension ISO.`8601`.`1`.CalendarDate: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> ISO.`8601`.`1`.CalendarDate {
            guard let date = ISO.`8601`.`1`.CalendarDate(extended: copy text) else {
                throw .typeMismatch(expected: "ISO 8601 calendar date (yyyy-mm-dd)", got: "\"\(text)\"")
            }
            return date
        }

        @usableFromInline
        internal static func text(_ value: borrowing ISO.`8601`.`1`.CalendarDate) throws(JSON.Error) -> String {
            value.extended
        }

        @inlinable
        public static var coder: Map<String, ISO.`8601`.`1`.CalendarDate, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
