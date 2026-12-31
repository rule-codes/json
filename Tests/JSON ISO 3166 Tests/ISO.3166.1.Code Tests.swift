#if ISO_3166
    import ISO_3166_1
    import JSON
    import JSON_ISO_3166
    import Testing

    enum `ISO.3166.1.Code Tests` {}

    extension `ISO.3166.1.Code Tests` {
        @Suite
        struct Test {

            @Test
            func `a country code is written back in lowercase, in the form it was read`() throws {
                for text in ["NL", "NLD", "528"] {
                    let code = try ISO.`3166`.`1`.Code.coder.parse("\"\(text)\"")
                    #expect(String(decoding: try ISO.`3166`.`1`.Code.coder.serialize(code), as: UTF8.self) == "\"\(text.lowercased())\"")
                }
            }

            @Test
            func `the coder refuses a code that names no country and a value that is not a string`() {
                #expect(throws: JSON.Error.self) { try ISO.`3166`.`1`.Code.coder.parse("\"QQ\"") }
                #expect(throws: JSON.Error.self) { try ISO.`3166`.`1`.Code.coder.parse("528") }
            }
        }
    }
#endif
