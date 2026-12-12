#if IETF_RFC_5646
    import Coder_Macros
    import IETF_RFC_5646
    import JSON
    import JSON_IETF_RFC_5646
    import JSON_Macros
    import Testing

    enum `JSON IETF RFC 5646 Tests` {}

    extension `JSON IETF RFC 5646 Tests` {
        @Coded
        struct Caption: Equatable, Sendable {
            var language: IETF.RFC.`5646`.Tag
            var audio: IETF.RFC.`5646`.Tag?
        }

        @Suite
        struct Test {
            @Test
            func `a language tag is coded as its text`() throws {
                let caption = Caption(language: try IETF.RFC.`5646`.Tag("en-US"), audio: nil)
                let text = #"{"language":"en-US","audio":null}"#
                #expect(String(decoding: try Caption.coder.serialize(caption), as: UTF8.self) == text)
                #expect(try Caption.coder.parse(text) == caption)
            }

            @Test
            func `a text that is no language tag is refused`() {
                #expect(throws: JSON.Error.self) { try Caption.coder.parse(#"{"language":"en US"}"#) }
            }
        }
    }
#endif
