#if IETF_RFC_5322
    public import Coder
    public import IETF_RFC_5322
    public import JSON
    import Byte
    import Cursor

    extension IETF.RFC.`5322`.DateTime {

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`5322`.DateTime) throws(JSON.Error) -> String {
            value.description
        }

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`5322`.DateTime {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                var input = ArraySlice([Byte](bitPatterns: text.utf8))
                return try IETF.RFC.`5322`.DateTime.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
            } catch {
                throw .typeMismatch(expected: "RFC 5322 date-time", got: "\"\(text)\" (\(error))")
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime: JSON.Coded {

        @inlinable
        public static var coder: Map<String, IETF.RFC.`5322`.DateTime, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: jsonText)
        }
    }
#endif
