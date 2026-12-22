#if IETF_RFC_6838
    import Coder_Macros
    import IETF_RFC_6838
    import JSON
    import JSON_IETF_RFC_6838
    import JSON_Macros
    import Testing

    enum `JSON IETF RFC 6838 Tests` {}

    extension `JSON IETF RFC 6838 Tests` {
        @Coded
        struct Part: Equatable, Sendable {
            var type: IETF.RFC.`6838`.MediaType
        }

        @Suite
        struct Test {
            @Test
            func `a media type is coded as its text`() throws {
                let part = Part(type: try IETF.RFC.`6838`.MediaType("text/plain; charset=utf-8"))
                let text = #"{"type":"text/plain; charset=utf-8"}"#
                #expect(String(decoding: try Part.coder.serialize(part), as: UTF8.self) == text)
                #expect(try Part.coder.parse(text) == part)
            }

            @Test
            func `a text that is not a media type is refused`() {
                #expect(throws: JSON.Error.self) { try Part.coder.parse(#"{"type":"text"}"#) }
            }
        }
    }
#endif
