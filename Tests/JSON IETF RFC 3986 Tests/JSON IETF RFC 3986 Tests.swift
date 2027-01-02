#if IETF_RFC_3986
    import Byte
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
            func `the coder of a URI is its JSON coder wherever JSON is read or written`() throws {
                let uri = try IETF.RFC.`3986`.URI("a:b")
                #expect(try IETF.RFC.`3986`.URI.coder.parse(json: .string("a:b")) == uri)
                #expect(try IETF.RFC.`3986`.URI.coder.json(uri).serialize() == #""a:b""#)
                #expect(try IETF.RFC.`3986`.URI.coder.parse(#""a:b""#) == uri)
                let coder: some JSON.Coding<IETF.RFC.`3986`.URI> = IETF.RFC.`3986`.URI.coder
                let bytes = try coder.serialize(uri)
                #expect(String(decoding: bytes, as: UTF8.self) == #""a:b""#)
                var written: [Byte] = []
                try coder.serialize(uri, into: &written)
                #expect(written == bytes)
            }

            @Test
            func `a text that is no URI is refused with the reason`() throws {
                let text = "https://exa mple.com"
                let reason = try #require(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI(text) }
                #expect(throws: JSON.Error.typeMismatch(expected: "RFC 3986 URI", got: "\"\(text)\" (\(reason))")) {
                    try IETF.RFC.`3986`.URI.deserialize(.string(text))
                }
            }

            @Test
            func `a record with a text that is no URI is refused`() {
                #expect(throws: JSON.Error.self) { try Link.coder.parse(#"{"target":"https://exa mple.com"}"#) }
            }
        }
    }
#endif
