#if IETF_RFC_5646
    public import IETF_RFC_5646
    public import Coder
    public import JSON

    extension IETF.RFC.`5646`.Tag: JSON.Coded {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`5646`.Tag {
            do throws(IETF.RFC.`5646`.Error) {
                return try IETF.RFC.`5646`.Tag(copy text)
            } catch {
                throw .typeMismatch(expected: "RFC 5646 language tag", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func text(_ value: borrowing IETF.RFC.`5646`.Tag) throws(JSON.Error) -> String {
            value.value
        }

        @inlinable
        public static var coder: Map<String, IETF.RFC.`5646`.Tag, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
        }
    }
#endif
