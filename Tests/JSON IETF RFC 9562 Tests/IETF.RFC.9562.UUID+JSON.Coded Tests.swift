#if IETF_RFC_9562
    import Coder
    import IETF_RFC_9562
    import JSON
    import JSON_IETF_RFC_9562
    import Testing

    @Suite struct `IETF.RFC.9562.UUID+JSON.Coded Tests` {

        @Test
        func `a UUID is read and written as its text`() throws {
            let value = try IETF.RFC.`9562`.UUID(json: .string("4f8c4b72-21de-4d98-a425-2d825750d4fa"))
            #expect(try value.json == .string("4f8c4b72-21de-4d98-a425-2d825750d4fa"))
        }

        @Test
        func `a text that is not a UUID is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`9562`.UUID(json: .string("4f8c4b72")) }
        }
    }
#endif
