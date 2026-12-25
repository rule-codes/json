#if IETF_RFC_9562
    public import Coder
    public import IETF_RFC_9562
    public import JSON

    extension IETF.RFC.`9562`.UUID {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`9562`.UUID {
            let text = copy text
            do throws(IETF.RFC.`9562`.UUID.Error) {
                return try IETF.RFC.`9562`.UUID(text)
            } catch {
                throw .typeMismatch(expected: "RFC 9562 UUID", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`9562`.UUID) throws(JSON.Error) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`9562`.UUID: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`9562`.UUID, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
