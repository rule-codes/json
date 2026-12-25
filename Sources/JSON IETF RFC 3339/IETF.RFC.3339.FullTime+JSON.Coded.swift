#if IETF_RFC_3339
    public import Coder
    public import IETF_RFC_3339
    public import JSON

    extension IETF.RFC.`3339`.FullTime {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`3339`.FullTime {
            let text = copy text
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.FullTime(text)
            } catch {
                throw .typeMismatch(expected: "RFC 3339 full-time", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`3339`.FullTime) throws(JSON.Error) -> Swift::String {
            value.rawValue
        }
    }

    extension IETF.RFC.`3339`.FullTime: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`3339`.FullTime, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
