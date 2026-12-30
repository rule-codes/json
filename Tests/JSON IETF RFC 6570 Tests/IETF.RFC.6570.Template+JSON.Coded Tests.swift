#if IETF_RFC_6570
    import Coder
    import IETF_RFC_6570
    import JSON
    import JSON_IETF_RFC_6570
    import Testing

    @Suite struct `IETF.RFC.6570.Template+JSON.Coded Tests` {

        @Test
        func `a URI template is read and written as its text`() throws {
            let value = try IETF.RFC.`6570`.Template(json: .string("https://a.example/{user}{?page,size}"))
            #expect(try value.json == .string("https://a.example/{user}{?page,size}"))
        }

        @Test
        func `a text that is not a URI template is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`6570`.Template(json: .string("{user")) }
        }
    }
#endif
