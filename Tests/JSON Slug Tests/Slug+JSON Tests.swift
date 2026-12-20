#if Slug
    import JSON
    import JSON_Slug
    import Slug
    import Testing

    enum `Slug JSON Tests` {}

    extension `Slug JSON Tests` {
        @Suite
        struct Test {

            @Test
            func `a slug round-trips through its coder as its text`() throws {
                let slug = try #require(Slug("rent-team"))
                let text = String(decoding: try Slug.coder.serialize(slug), as: UTF8.self)
                #expect(text == "\"rent-team\"")
                #expect(try Slug.coder.parse(text) == slug)
            }

            @Test
            func `the coder refuses text that is not a slug`() {
                #expect(throws: JSON.Error.self) { try Slug.coder.parse("\"Rent Team\"") }
            }
        }
    }
#endif
