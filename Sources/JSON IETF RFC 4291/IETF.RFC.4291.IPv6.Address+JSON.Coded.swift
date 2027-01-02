#if IETF_RFC_4291
    public import Coder
    public import IETF_RFC_4291
    public import JSON
    import Byte

    extension IETF.RFC.`4291`.IPv6.Address {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`4291`.IPv6.Address {
            let text = copy text
            do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
                return try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](bitPatterns: text.utf8))
            } catch {
                throw .typeMismatch(expected: "IPv6 address", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`4291`.IPv6.Address) throws(JSON.Error) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`4291`.IPv6.Address: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`4291`.IPv6.Address, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
