#if IETF_RFC_6838
    public import IETF_RFC_6838
    public import Coder
    public import JSON

    extension IETF.RFC.`6838`.MediaType: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`6838`.MediaType {
            do throws(IETF.RFC.`6838`.MediaType.Error) {
                return try IETF.RFC.`6838`.MediaType(copy text)
            } catch {
                throw .typeMismatch(expected: "RFC 6838 media type", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing IETF.RFC.`6838`.MediaType) throws(JSON.Error) -> String {
            value.description
        }

        @inlinable
        public static var coder: Map<String, IETF.RFC.`6838`.MediaType, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
