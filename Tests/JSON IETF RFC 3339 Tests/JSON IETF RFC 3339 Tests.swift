#if IETF_RFC_3339
    import Coder_Macros
    import IETF_RFC_3339
    import JSON
    import JSON_IETF_RFC_3339
    import JSON_Macros
    import Testing

    enum `JSON IETF RFC 3339 Tests` {}

    extension `JSON IETF RFC 3339 Tests` {
        @Coded
        struct Post: Equatable, Sendable {
            var published: IETF.RFC.`3339`.DateTime
            var edited: IETF.RFC.`3339`.DateTime?
        }

        @Suite
        struct Test {
            @Test
            func `a date-time is coded as its text`() throws {
                let post = Post(published: try IETF.RFC.`3339`.DateTime("2026-12-12T08:30:00Z"), edited: nil)
                let text = #"{"published":"2026-12-12T08:30:00Z","edited":null}"#
                #expect(String(decoding: try Post.coder.serialize(post), as: UTF8.self) == text)
                #expect(try Post.coder.parse(text) == post)
            }

            @Test
            func `a text that is no date-time is refused`() {
                #expect(throws: JSON.Error.self) { try Post.coder.parse(#"{"published":"12 December 2026"}"#) }
            }
        }
    }
#endif
