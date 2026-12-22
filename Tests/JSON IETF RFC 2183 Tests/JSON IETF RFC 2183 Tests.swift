#if IETF_RFC_2183
    import Coder_Macros
    import IETF_RFC_2183
    import JSON
    import JSON_IETF_RFC_2183
    import JSON_Macros
    import Testing

    enum `JSON IETF RFC 2183 Tests` {}

    extension `JSON IETF RFC 2183 Tests` {
        @Coded
        struct Part: Equatable, Sendable {
            var filename: IETF.RFC.`2183`.Filename
        }

        @Suite
        struct Test {
            @Test
            func `a file name is coded as its text`() throws {
                let part = Part(filename: try IETF.RFC.`2183`.Filename("report.pdf"))
                let text = #"{"filename":"report.pdf"}"#
                #expect(String(decoding: try Part.coder.serialize(part), as: UTF8.self) == text)
                #expect(try Part.coder.parse(text) == part)
            }

            @Test
            func `a text that is not a file name is refused`() {
                #expect(throws: JSON.Error.self) { try Part.coder.parse(#"{"filename":"../report.pdf"}"#) }
            }
        }
    }
#endif
