#if IETF_RFC_791
    public import Coder
    public import IETF_RFC_791
    public import JSON

    extension IETF.RFC.`791`.IPv4.Address {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`791`.IPv4.Address {
            let text = copy text
            do throws(IETF.RFC.`791`.IPv4.Address.Error) {
                return try IETF.RFC.`791`.IPv4.Address(text)
            } catch {
                throw .typeMismatch(expected: "IPv4 address", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`791`.IPv4.Address) throws(JSON.Error) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`791`.IPv4.Address: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`791`.IPv4.Address, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
