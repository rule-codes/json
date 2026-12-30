#if IETF_RFC_4648
    import Coder
    import IETF_RFC_4648
    import JSON
    import JSON_IETF_RFC_4648
    import Testing

    extension IETF.RFC.`4648`.Base64.Bytes {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension IETF.RFC.`4648`.Base64.Bytes.Coding.Unit {
        static var coder: Map<Swift::String, IETF.RFC.`4648`.Base64.Bytes, JSON.Error>.Coder<JSON.String> {
            IETF.RFC.`4648`.Base64.Bytes.coder
        }

        @Test
        func `bytes round-trip as their Base64 text`() throws {
            let value = IETF.RFC.`4648`.Base64.Bytes(bytes: "foob".utf8.map(Byte.init(bitPattern:)))
            let text = #""Zm9vYg==""#
            #expect(Swift::String(decoding: try Self.coder.serialize(value), as: UTF8.self) == text)
            #expect(try Self.coder.parse(text) == value)
        }

        @Test
        func `a text that is not padded Base64 is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""Zm9vYg=""#) }
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""Zm9v!""#) }
        }
    }

    extension IETF.RFC.`4648`.Base64.URL.Unpadded {
        @Suite
        struct Coding {
            @Test
            func `bytes are written as base64url text without padding and read back`() throws {
                let value = try IETF.RFC.`4648`.Base64.URL.Unpadded("-_8")
                #expect(try value.json == .string("-_8"))
                #expect(try IETF.RFC.`4648`.Base64.URL.Unpadded(json: .string("-_8")) == value)
            }

            @Test
            func `a text of the other alphabet is refused by name`() {
                #expect(throws: JSON.Error.typeMismatch(expected: "base64url text", got: "\"+/8\"")) {
                    try IETF.RFC.`4648`.Base64.URL.Unpadded(json: .string("+/8"))
                }
            }
        }
    }

    extension IETF.RFC.`4648`.Base64.URL.Bytes {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension IETF.RFC.`4648`.Base64.URL.Bytes.Coding.Unit {
        static var coder: Map<Swift::String, IETF.RFC.`4648`.Base64.URL.Bytes, JSON.Error>.Coder<JSON.String> {
            IETF.RFC.`4648`.Base64.URL.Bytes.coder
        }

        @Test
        func `bytes are written as base64url text and read back with or without padding`() throws {
            let value = IETF.RFC.`4648`.Base64.URL.Bytes(bytes: [Byte(bitPattern: 0xFB), Byte(bitPattern: 0xFF)])
            #expect(Swift::String(decoding: try Self.coder.serialize(value), as: UTF8.self) == #""-_8=""#)
            #expect(try Self.coder.parse(#""-_8""#) == value)
            #expect(try Self.coder.parse(#""-_8=""#) == value)
        }

        @Test
        func `a text of the other alphabet is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""+/8=""#) }
        }
    }

    extension IETF.RFC.`4648`.Base64.URL.Unpadded {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension IETF.RFC.`4648`.Base64.URL.Unpadded.Coding.Unit {
        static var coder: Map<Swift::String, IETF.RFC.`4648`.Base64.URL.Unpadded, JSON.Error>.Coder<JSON.String> {
            IETF.RFC.`4648`.Base64.URL.Unpadded.coder
        }

        @Test
        func `bytes are written without padding and read back with or without it`() throws {
            let value = IETF.RFC.`4648`.Base64.URL.Unpadded(bytes: [Byte(bitPattern: 0xFB), Byte(bitPattern: 0xFF)])
            #expect(Swift::String(decoding: try Self.coder.serialize(value), as: UTF8.self) == #""-_8""#)
            #expect(try Self.coder.parse(#""-_8""#) == value)
            #expect(try Self.coder.parse(#""-_8=""#) == value)
        }

        @Test
        func `a text of the other alphabet is refused`() {
            #expect(throws: JSON.Error.self) { try Self.coder.parse(#""+/8""#) }
        }
    }
#endif
