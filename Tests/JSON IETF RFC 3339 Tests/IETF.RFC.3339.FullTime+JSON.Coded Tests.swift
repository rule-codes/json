#if IETF_RFC_3339
    import Coder
    import IETF_RFC_3339
    import JSON
    import JSON_IETF_RFC_3339
    import Testing

    @Suite struct `IETF.RFC.3339.FullTime+JSON.Coded Tests` {

        @Test
        func `a full-time is read and written as its text`() throws {
            let value = try IETF.RFC.`3339`.FullTime(json: .string("12:30:00Z"))
            #expect(try value.json == .string("12:30:00Z"))
        }

        @Test
        func `a text that is not a full-time is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`3339`.FullTime(json: .string("12:30")) }
        }
    }
#endif
