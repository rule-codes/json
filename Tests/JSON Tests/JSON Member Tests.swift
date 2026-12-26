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

        @Coded
        struct Word: Equatable, Sendable {
            var `self`: String
            var `init`: Int?
        }

        enum Vendor {
            struct JSON {}

            @Coded
            struct Body: Equatable, Sendable {
                var text: String
            }

            @Coded
            struct Codec: Equatable, Sendable {
                var body: Vendor.Body
            }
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

        @Suite
        struct `A record beside a type named JSON` {
            @Test func `is coded by this module, also where it has a name the coder declares`() throws {
                let text = #"{"body":{"text":"a"}}"#
                let codec = try Vendor.Codec.coder.parse(text)
                #expect(codec == Vendor.Codec(body: Vendor.Body(text: "a")))
                var bytes: [UInt8] = []
                try Vendor.Codec.coder.serialize(codec, into: &bytes)
                #expect(String(decoding: bytes, as: UTF8.self) == text)
            }
        }

        @Suite
        struct `A member named self or init` {
            @Test func `is written as the member, not as the record or its initializer`() throws {
                let text = #"{"self":"a","init":1}"#
                let word = try Word.coder.parse(text)
                #expect(word == Word(self: "a", init: 1))
                var bytes: [UInt8] = []
                try Word.coder.serialize(word, into: &bytes)
                #expect(String(decoding: bytes, as: UTF8.self) == text)
                #expect(try Word(json: word.json) == word)
            }
        }
    }
#endif
