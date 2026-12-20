#if Text
    import JSON
    import JSON_Text
    import Testing
    import Text

    enum `Text.Line.Number JSON Tests` {}

    extension `Text.Line.Number JSON Tests` {
        @Suite
        struct Test {

            @Test
            func `a line number round-trips through its coder as a number`() throws {
                let line: Text.Line.Number = 42
                let text = String(decoding: try Text.Line.Number.coder.serialize(line), as: UTF8.self)
                #expect(text == "42")
                #expect(try Text.Line.Number.coder.parse(text) == line)
            }

            @Test
            func `the coder refuses a negative number`() {
                #expect(throws: JSON.Error.self) { try Text.Line.Number.coder.parse("-1") }
            }
        }
    }
#endif
