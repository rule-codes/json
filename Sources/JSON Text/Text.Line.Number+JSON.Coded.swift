#if Text
    public import Coder
    public import JSON
    public import Text

    extension Text.Line.Number: JSON.Coded {

        @usableFromInline
        internal static func validated(_ value: consuming Int) throws(JSON.Error) -> Text.Line.Number {
            guard let number = Text.Line.Number(exactly: copy value) else { throw .typeMismatch(expected: "line number", got: "\(value)") }
            return number
        }

        @usableFromInline
        internal static func value(_ number: borrowing Text.Line.Number) throws(JSON.Error) -> Int {
            Int(clamping: number.underlying)
        }

        @inlinable
        public static var coder: Map<Int, Text.Line.Number, JSON.Error>.Coder<JSON.Number<Int>> {
            Map.Coder(upstream: JSON.Number<Int>(), forward: validated, backward: value)
        }
    }
#endif
