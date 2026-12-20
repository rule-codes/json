#if Version
    import JSON
    import JSON_Version
    import Testing
    import Version

    enum `Version.Tools JSON Tests` {}

    extension `Version.Tools JSON Tests` {
        @Suite
        struct Test {

            @Test
            func `a tools version round-trips through its coder as its text`() throws {
                let tools = try #require(Version.Tools(parsing: "6.4"))
                let text = String(decoding: try Version.Tools.coder.serialize(tools), as: UTF8.self)
                #expect(text == "\"6.4\"")
                #expect(try Version.Tools.coder.parse(text) == tools)
            }

            @Test
            func `the coder refuses text that is no tools version`() {
                #expect(throws: JSON.Error.self) { try Version.Tools.coder.parse("\"six\"") }
            }
        }
    }
#endif
