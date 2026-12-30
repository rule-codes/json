#if IETF_RFC_4291
    import Coder
    import IETF_RFC_4291
    import JSON
    import JSON_IETF_RFC_4291
    import Testing

    @Suite struct `IETF.RFC.4291.IPv6.Address+JSON.Coded Tests` {

        @Test
        func `an IPv6 address is read and written as its text`() throws {
            let value = try IETF.RFC.`4291`.IPv6.Address(json: .string("2001:db8::1"))
            #expect(try value.json == .string("2001:db8::1"))
        }

        @Test
        func `a text that is not an IPv6 address is refused`() {
            #expect(throws: JSON.Error.self) { try IETF.RFC.`4291`.IPv6.Address(json: .string("2001:db8")) }
        }
    }
#endif
