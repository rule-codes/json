#if IETF_RFC_3986
    public import IETF_RFC_3986
    public import Coder
    public import JSON

    extension IETF.RFC.`3986`.URI: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`3986`.URI {
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI(copy text)
            } catch {
                throw .typeMismatch(expected: "RFC 3986 URI", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing IETF.RFC.`3986`.URI) throws(JSON.Error) -> String {
            value.value
        }

        @inlinable
        public static var coder: Map<String, IETF.RFC.`3986`.URI, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
