#if EmailAddress_Standard
    import Either
    import EmailAddress_Standard
    import JSON
    import JSON_Email_Address
    import RFC_6531
    import Testing

    enum `EmailAddress Tests` {}

    extension `EmailAddress Tests` {
        @Suite
        struct Test {

            @Test
            func `an address round-trips through a JSON string`() throws {
                let address = try EmailAddress("user@example.com")
                #expect(address.json == JSON.string("user@example.com"))
                #expect(address.jsonString() == "\"user@example.com\"")
                #expect(try EmailAddress(jsonString: address.jsonString()) == address)
                #expect(try EmailAddress(address.json) == address)
            }

            @Test
            func `an address with a display name round-trips through a JSON string`() throws {
                let address = try EmailAddress("Jane Doe <jane@example.com>")
                #expect(try EmailAddress(jsonString: address.jsonString()) == address)
            }

            @Test
            func `addresses round-trip inside an array`() throws {
                let addresses = [try EmailAddress("a@example.com"), try EmailAddress("b@example.org")]
                #expect(try [EmailAddress](jsonString: addresses.jsonString()) == addresses)
                #expect(
                    try [EmailAddress].from(eventDecodingJsonBytes: addresses.jsonString().utf8.map(Byte.init(bitPattern:)))
                        == addresses
                )
            }

            @Test
            func `an invalid address fails with the mailbox error`() throws {
                let expected: IETF.RFC.`6531`.Mailbox.Error
                do throws(IETF.RFC.`6531`.Mailbox.Error) {
                    _ = try EmailAddress("not an address")
                    Issue.record("the text should not parse as an address")
                    return
                } catch {
                    expected = error
                }

                #expect(throws: Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>.right(expected)) {
                    try EmailAddress(JSON.string("not an address"))
                }
            }

            @Test
            func `a value that is not a string fails with the JSON error`() {
                #expect(throws: Either<JSON.Error, IETF.RFC.`6531`.Mailbox.Error>.left(.typeMismatch(expected: "string", got: "number"))) {
                    try EmailAddress(JSON.number(42))
                }
            }

            @Test
            func `an invalid address fails decoding as a JSON type mismatch`() {
                #expect(throws: JSON.Error.self) {
                    try EmailAddress(jsonString: "\"not an address\"")
                }
                #expect(throws: JSON.Error.self) {
                    try EmailAddress.from(eventDecodingJsonBytes: "\"not an address\"".utf8.map(Byte.init(bitPattern:)))
                }
            }
        }
    }
#endif
