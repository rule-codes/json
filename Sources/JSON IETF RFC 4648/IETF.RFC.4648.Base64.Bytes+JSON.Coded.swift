#if IETF_RFC_4648
    public import Coder
    public import IETF_RFC_4648
    public import JSON

    extension IETF.RFC.`4648`.Base64.Bytes {

        @usableFromInline
        internal static func validated(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`4648`.Base64.Bytes {
            do throws(IETF.RFC.`4648`.Base64.Bytes.Error) {
                return try IETF.RFC.`4648`.Base64.Bytes(copy text)
            } catch {
                throw .typeMismatch(expected: "padded Base64 text", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`4648`.Base64.Bytes) throws(JSON.Error) -> Swift::String {
            value.text
        }
    }

    extension IETF.RFC.`4648`.Base64.Bytes: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`4648`.Base64.Bytes, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: jsonText)
        }
    }
#endif
