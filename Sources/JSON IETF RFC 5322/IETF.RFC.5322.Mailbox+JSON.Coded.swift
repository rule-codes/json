#if IETF_RFC_5322
    public import Coder
    public import IETF_RFC_5322
    public import JSON

    extension IETF.RFC.`5322`.Mailbox {

        @usableFromInline
        internal static func validated(_ text: consuming String) throws(JSON.Error) -> IETF.RFC.`5322`.Mailbox {
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                return try IETF.RFC.`5322`.Mailbox(copy text)
            } catch {
                throw .typeMismatch(expected: "RFC 5322 mailbox", got: "\"\(text)\" (\(error))")
            }
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing IETF.RFC.`5322`.Mailbox) throws(JSON.Error) -> String {
            value.description
        }
    }

    extension IETF.RFC.`5322`.Mailbox: JSON.Coded {

        @inlinable
        public static var coder: Map<String, IETF.RFC.`5322`.Mailbox, JSON.Error>.Coder<JSON.String> {
            Map.Coder(upstream: JSON.String(), forward: validated, backward: jsonText)
        }
    }
#endif
