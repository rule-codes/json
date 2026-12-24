#if ISO_3166
    import ISO_3166_2
    import JSON
    import JSON_ISO_3166
    import Testing

    enum `ISO.3166.2.Territory Tests` {}

    extension `ISO.3166.2.Territory Tests` {
        @Suite
        struct Test {

            @Test
            func `a territory round-trips through its coder as its lowercase code`() throws {
                let territory = try ISO.`3166`.`2`.Territory("NL")
                let text = String(decoding: try ISO.`3166`.`2`.Territory.coder.serialize(territory), as: UTF8.self)
                #expect(text == "\"nl\"")
                #expect(try ISO.`3166`.`2`.Territory.coder.parse(text) == territory)
            }

            @Test
            func `the coder refuses a code that names no territory and a value that is not a string`() {
                #expect(throws: JSON.Error.self) { try ISO.`3166`.`2`.Territory.coder.parse("\"QQQQ\"") }
                #expect(throws: JSON.Error.self) { try ISO.`3166`.`2`.Territory.coder.parse("1") }
            }
        }
    }
#endif
