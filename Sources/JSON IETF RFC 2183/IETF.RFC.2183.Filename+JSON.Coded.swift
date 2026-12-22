#if IETF_RFC_2183
    public import IETF_RFC_2183
    public import Coder
    public import JSON

    extension IETF.RFC.`2183`.Filename: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: String) throws(JSON.Error) -> IETF.RFC.`2183`.Filename {
            do throws(IETF.RFC.`2183`.Filename.Error) {
                return try IETF.RFC.`2183`.Filename(text)
            } catch {
                throw .typeMismatch(expected: "RFC 2183 file name", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing IETF.RFC.`2183`.Filename) throws(JSON.Error) -> String {
            value.value
        }

        @inlinable
        public static var coder: Map<String, IETF.RFC.`2183`.Filename, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
