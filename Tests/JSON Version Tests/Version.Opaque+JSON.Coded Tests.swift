#if Version
    import JSON
    import JSON_Version
    import Testing
    import Version

    enum `Version.Opaque JSON Tests` {}

    extension `Version.Opaque JSON Tests` {
        @Suite
        struct Test {

            @Test
            func `an opaque version round-trips through its coder as its text`() throws {
                let version = Version.Opaque("1.2 (7)")
                let text = String(decoding: try Version.Opaque.coder.serialize(version), as: UTF8.self)
                #expect(text == "\"1.2 (7)\"")
                #expect(try Version.Opaque.coder.parse(text) == version)
            }
        }
    }
#endif
