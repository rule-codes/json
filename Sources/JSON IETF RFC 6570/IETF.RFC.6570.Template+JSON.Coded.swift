#if IETF_RFC_6570
    public import Coder
    public import IETF_RFC_6570
    public import JSON

    extension IETF.RFC.`6570`.Template {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON.Error) -> IETF.RFC.`6570`.Template {
            let text = copy text
            do throws(IETF.RFC.`6570`.Error) {
                return try IETF.RFC.`6570`.Template(text)
            } catch {
                throw .typeMismatch(expected: "RFC 6570 URI template", got: "\"\(text)\"")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`6570`.Template) throws(JSON.Error) -> Swift::String {
            value.value
        }
    }

    extension IETF.RFC.`6570`.Template: JSON.Coded {

        @inlinable
        public static var coder: Map<Swift::String, IETF.RFC.`6570`.Template, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
