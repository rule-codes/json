#if ISO_8601
    import Coder_Macros
    import ISO_8601_1
    import JSON
    import JSON_ISO_8601
    import JSON_Macros
    import Testing

    enum `JSON ISO 8601 Tests` {}

    extension `JSON ISO 8601 Tests` {
        @Coded
        struct Post: Equatable, Sendable {
            var published: ISO.`8601`.`1`.DateTime
            var edited: ISO.`8601`.`1`.DateTime?
        }

        @Coded
        struct Entry: Equatable, Sendable {
            var day: ISO.`8601`.`1`.CalendarDate
        }

        @Coded
        struct Clip: Equatable, Sendable {
            var length: ISO.`8601`.`1`.Duration
        }

        @Suite
        struct Test {
            @Test
            func `a date and time is coded as its text`() throws {
                let post = Post(published: try ISO.`8601`.`1`.DateTime("2026-12-12T08:30:00Z"), edited: nil)
                let text = #"{"published":"2026-12-12T08:30:00Z","edited":null}"#
                #expect(String(decoding: try Post.coder.serialize(post), as: UTF8.self) == text)
                #expect(try Post.coder.parse(text) == post)
            }

            @Test(arguments: ["Z", "+0000", "+00:00"])
            func `a zero offset is decoded and encoded`(offset: String) throws {
                let expected = try ISO.`8601`.`1`.DateTime(year: 2026, month: 12, day: 12, hour: 8, minute: 30)
                let post = try Post.coder.parse(#"{"published":"2026-12-12T08:30:00\#(offset)"}"#)
                #expect(post.published == expected)
                #expect(String(decoding: try Post.coder.serialize(post), as: UTF8.self).contains("2026-12-12T08:30:00Z"))
            }

            @Test(arguments: ["+0130", "+01:30"])
            func `a non-zero offset keeps its instant`(offset: String) throws {
                let post = try Post.coder.parse(#"{"published":"2026-12-12T08:30:00\#(offset)"}"#)
                #expect(post.published.offset.seconds == 5_400)
                let again = try Post.coder.parse(String(decoding: try Post.coder.serialize(post), as: UTF8.self))
                #expect(again == post)
            }

            @Test
            func `a calendar date is coded as its extended text`() throws {
                let text = #"{"day":"2026-12-20"}"#
                let entry = try Entry.coder.parse(text)
                #expect(entry.day.extended == "2026-12-20")
                #expect(String(decoding: try Entry.coder.serialize(entry), as: UTF8.self) == text)
                #expect(throws: JSON.Error.self) { try Entry.coder.parse(#"{"day":"20 December 2026"}"#) }
            }

            @Test(arguments: ["PT15S", "PT1H30M", "P1DT12H"])
            func `a duration is coded as its text`(length: String) throws {
                let text = #"{"length":"\#(length)"}"#
                let clip = try Clip.coder.parse(text)
                #expect(try clip.length == ISO.`8601`.`1`.Duration(length))
                #expect(String(decoding: try Clip.coder.serialize(clip), as: UTF8.self) == text)
            }

            @Test
            func `a text that is no duration is refused`() {
                #expect(throws: JSON.Error.self) { try Clip.coder.parse(#"{"length":"15 seconds"}"#) }
            }

            @Test
            func `a text that is no date and time is refused`() {
                #expect(throws: JSON.Error.self) { try Post.coder.parse(#"{"published":"12 December 2026"}"#) }
            }
        }
    }
#endif
