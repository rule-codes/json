#if Macros
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    enum `JSON Member Tests` {}

    extension `JSON Member Tests` {
        @Coded
        struct Note: Equatable, Sendable {
            var meta: [String: JSON]
        }
    }

    extension `JSON Member Tests` {
        @Suite
        struct `A member of any JSON value` {
            @Test func `reads and writes back as it was`() throws {
                let text = #"{"meta":{"count":2,"name":"Emma","tags":["a",null],"used":true}}"#
                let note = try Note.coder.parse(text)
                #expect(note.meta["name"] == "Emma")
                #expect(note.meta["count"] == 2)
                var bytes: [UInt8] = []
                try Note.coder.serialize(note, into: &bytes)
                #expect(String(decoding: bytes, as: UTF8.self) == text)
            }
        }
    }
#endif
