#if IETF_RFC_3339
    import Coder
    import IETF_RFC_3339
    import JSON
    import JSON_IETF_RFC_3339
    import Testing

    @Suite struct `IETF.RFC.3339.FullDate+JSON.Coded Tests` {

        @Test
        func `a full-date is read and written as its text`() throws {
            let value = try IETF.RFC.`3339`.FullDate(json: .string("2025-07-01"))
            #expect(try value.json == .string("2025-07-01"))
        }

        @Test
        func `a text that is not a full-date is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`3339`.FullDate(json: .string("2025-02-30")) }
        }
    }
#endif
