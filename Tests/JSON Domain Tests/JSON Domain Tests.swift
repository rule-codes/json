#if Domain
    import Domain
    import JSON
    import JSON_Domain
    import Testing

    extension Domain {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension Domain.Coding.Unit {
        @Test
        func `a domain is coded as its name`() throws {
            let domain = try Domain("mg.example.com")
            #expect(String(decoding: try Domain.coder.serialize(domain), as: UTF8.self) == #""mg.example.com""#)
            #expect(try Domain.coder.parse(#""mg.example.com""#) == domain)
        }

        @Test
        func `a text that is no domain is refused`() {
            #expect(throws: JSON.Error.self) { try Domain.coder.parse(#""not a domain""#) }
        }
    }
#endif
