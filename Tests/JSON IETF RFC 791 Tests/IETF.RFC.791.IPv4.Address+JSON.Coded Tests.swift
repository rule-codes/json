#if IETF_RFC_791
    import Coder
    import IETF_RFC_791
    import JSON
    import JSON_IETF_RFC_791
    import Testing

    @Suite struct `IETF.RFC.791.IPv4.Address+JSON.Coded Tests` {

        @Test
        func `an IPv4 address is read and written as its text`() throws {
            let value = try IETF.RFC.`791`.IPv4.Address(json: .string("8.8.8.8"))
            #expect(try value.json == .string("8.8.8.8"))
        }

        @Test
        func `a text that is not an IPv4 address is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`791`.IPv4.Address(json: .string("8.8.8.256")) }
        }
    }
#endif
