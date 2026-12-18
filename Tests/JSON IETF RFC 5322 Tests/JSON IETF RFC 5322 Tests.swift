#if IETF_RFC_5322
    import IETF_RFC_5322
    import JSON
    import JSON_IETF_RFC_5322
    import Testing

    extension IETF.RFC.`5322`.DateTime {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Coding.Unit {
        @Test
        func `a date-time is coded as its RFC 5322 text`() throws {
            let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_319_194_975)
            let text = #""Fri, 21 Oct 2011 11:02:55 +0000""#
            #expect(String(decoding: try JSON.Serialized<IETF.RFC.`5322`.DateTime>().serialize(moment), as: UTF8.self) == text)
            #expect(try JSON.Serialized<IETF.RFC.`5322`.DateTime>().parse(text) == moment)
        }

        @Test
        func `the obsolete zone GMT reads as the same moment`() throws {
            let read = try JSON.Serialized<IETF.RFC.`5322`.DateTime>().parse(#""Fri, 21 Oct 2011 11:02:55 GMT""#)
            #expect(read.secondsSinceEpoch == 1_319_194_975)
        }

        @Test
        func `a text that is no date-time is refused`() {
            #expect(throws: JSON.Error.self) { try JSON.Serialized<IETF.RFC.`5322`.DateTime>().parse(#""yesterday""#) }
        }
    }
#endif
