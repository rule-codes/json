#if IETF_RFC_3986
    import Coder_Macros
    import IETF_RFC_3986
    import JSON
    import JSON_IETF_RFC_3986
    import JSON_Macros
    import Testing

    enum `JSON IETF RFC 3986 Tests` {}

    extension `JSON IETF RFC 3986 Tests` {
        @Coded
        struct Link: Equatable, Sendable {
            var target: IETF.RFC.`3986`.URI
            var fallback: IETF.RFC.`3986`.URI?
        }

        @Suite
        struct Test {
            @Test
            func `a URI is coded as its text`() throws {
                let link = Link(target: try IETF.RFC.`3986`.URI("https://example.com/done?session=1"), fallback: nil)
                let text = #"{"target":"https://example.com/done?session=1","fallback":null}"#
                #expect(String(decoding: try Link.coder.serialize(link), as: UTF8.self) == text)
                #expect(try Link.coder.parse(text) == link)
            }

            @Test
            func `a text that is no URI is refused`() {
                #expect(throws: JSON.Error.self) { try Link.coder.parse(#"{"target":"https://exa mple.com"}"#) }
            }
        }
    }
#endif
