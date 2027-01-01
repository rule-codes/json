#if Version
    import JSON
    import JSON_Version
    import Testing
    import Version

    @Suite
    struct `Version.Semantic+JSON.Coded Tests` {

        @Test(arguments: ["1.2.3", "1.0.0-beta.1", "1.0.0-rc.1+build.5"])
        func `a semantic version round-trips through its coder as its text`(_ text: String) throws {
            let version = try Version.Semantic.coder.parse("\"\(text)\"")
            #expect(version == Version.Semantic(parsing: text))
            #expect(String(decoding: try Version.Semantic.coder.serialize(version), as: UTF8.self) == "\"\(text)\"")
        }

        @Test(arguments: ["\"1.2\"", "\"one\"", "1"])
        func `the coder refuses text that is no semantic version`(_ text: String) {
            #expect(throws: JSON.Error.self) { try Version.Semantic.coder.parse(text) }
        }
    }
#endif
