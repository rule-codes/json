#if Macros
    import JSON
    import JSON_Macros
    import Testing

    @Suite struct `JSON.Change Tests` {
        @Coded
        struct Row: Equatable, Sendable {
            var id: String
            var label: JSON.Change<String>
            var tags: JSON.Change<[String]>
        }

        static let rows: [(String, Row)] = [
            (#"{"id":"lamp"}"#, Row(id: "lamp", label: .kept, tags: .kept)),
            (#"{"id":"lamp","label":null,"tags":[]}"#, Row(id: "lamp", label: .removed, tags: .set([]))),
            (#"{"id":"lamp","label":"","tags":null}"#, Row(id: "lamp", label: .set(""), tags: .removed)),
            (#"{"id":"lamp","label":"light","tags":["a"]}"#, Row(id: "lamp", label: .set("light"), tags: .set(["a"]))),
        ]

        @Test(arguments: rows)
        func `a member is kept when absent, removed when null and set otherwise, both ways`(text: String, row: Row) throws {
            #expect(try Row.coder.parse(text) == row)
            #expect(try Row.coder.parse(json: JSON.parse(text)) == row)
            #expect(try Row.coder.json(row) == JSON.parse(text))
            var bytes: [UInt8] = []
            try Row.coder.serialize(row, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == text)
        }

        @Test func `a member is not required, and its shape is its value's or null`() {
            #expect(
                Row.shape
                    == .object([
                        .init(key: "id", shape: .string, isRequired: true),
                        .init(key: "label", shape: .optional(.string), isRequired: false),
                        .init(key: "tags", shape: .optional(.array(.string)), isRequired: false),
                    ])
            )
        }

        @Test func `a member of the wrong kind is refused`() {
            #expect(throws: JSON.Error.self) { try Row.coder.parse(#"{"id":"lamp","label":3}"#) }
        }

        @Test func `a change applied to a held value keeps, removes or replaces it`() {
            #expect(JSON.Change.kept.applied(to: "held") == "held")
            #expect(JSON.Change<String>.removed.applied(to: "held") == nil)
            #expect(JSON.Change.set("new").applied(to: "held") == "new")
            #expect(JSON.Change.set("new").applied(to: nil) == "new")
        }

        @Test func `a change that keeps has no JSON outside a member`() {
            #expect(throws: JSON.Error.self) { try JSON.Change<String>.coder.json(.kept) }
        }

        @Test func `a change's own coder reads a value or null, and states that shape`() throws {
            let coder = JSON.Change<String>.coder
            #expect(coder.shape == .optional(.string))
            #expect(try coder.parse(json: .null) == .removed)
            #expect(try coder.parse(json: JSON.parse(#""light""#)) == .set("light"))
        }
    }
#endif
