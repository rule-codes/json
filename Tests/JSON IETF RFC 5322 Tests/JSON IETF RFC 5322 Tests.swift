#if IETF_RFC_5322
    import Coder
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
        static var coder: Map<String, IETF.RFC.`5322`.DateTime, JSON.Error>.Coder<JSON.String> {
            IETF.RFC.`5322`.DateTime.coder
        }

        @Test
        func `a date-time is coded as its RFC 5322 text`() throws {
            let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_319_194_975)
            let text = #""Fri, 21 Oct 2011 11:02:55 +0000""#
            #expect(String(decoding: try Self.coder.serialize(moment), as: UTF8.self) == text)
            #expect(try Self.coder.parse(text) == moment)
        }

        @Test
        func `the obsolete zone GMT reads as the same moment`() throws {
            let read = try Self.coder.parse(#""Fri, 21 Oct 2011 11:02:55 GMT""#)
            #expect(read.secondsSinceEpoch == 1_319_194_975)
        }

        @Test
        func `a text that is no date-time is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""yesterday""#) }
        }

        @Test(arguments: [
            (Int64.min, "Sun, 27 Jan -292277022657 08:29:52 +0000"), (Int64.max, "Sun, 04 Dec 292277026596 15:30:07 +0000"),
        ])
        func `the first and the last moment are written too`(seconds: Int64, text: String) throws {
            #expect(try IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds).json == .string(text))
        }
    }
#endif

#if IETF_RFC_5322
    extension IETF.RFC.`5322`.Mailbox {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension IETF.RFC.`5322`.Mailbox.Coding.Unit {
        static var coder: Map<String, IETF.RFC.`5322`.Mailbox, JSON.Error>.Coder<JSON.String> {
            IETF.RFC.`5322`.Mailbox.coder
        }

        @Test
        func `a mailbox with a display name round-trips as its text`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("Jane Doe <jane@example.com>")
            let written = String(decoding: try Self.coder.serialize(mailbox), as: UTF8.self)
            #expect(try Self.coder.parse(written) == mailbox)
        }

        @Test
        func `a bare address round-trips as its text`() throws {
            let mailbox = try IETF.RFC.`5322`.Mailbox("jane@example.com")
            #expect(String(decoding: try Self.coder.serialize(mailbox), as: UTF8.self) == #""jane@example.com""#)
            #expect(try Self.coder.parse(#""jane@example.com""#) == mailbox)
        }

        @Test
        func `a text that is no mailbox is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""not a mailbox""#) }
        }
    }
#endif
