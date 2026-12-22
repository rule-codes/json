#if IETF_RFC_3339
    public import IETF_RFC_3339
    public import Coder
    public import JSON

    extension IETF.RFC.`3339`.DateTime: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`3339`.DateTime {
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(copy text)
            } catch {
                throw .typeMismatch(expected: "RFC 3339 date-time", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing IETF.RFC.`3339`.DateTime) throws(JSON.Error) -> String {
            value.rawValue
        }

        @inlinable
        public static var coder: Map<String, IETF.RFC.`3339`.DateTime, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
