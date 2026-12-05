#if ISO_639
    import Either
    import ISO_639
    import JSON
    import JSON_ISO_639
    import Testing

    enum `ISO.639.Alpha2 Tests` {}

    extension `ISO.639.Alpha2 Tests` {
        @Suite
        struct Test {

            @Test
            func `a code round-trips through a JSON string`() throws {
                let code = try ISO.`639`.Alpha2("en")
                #expect(code.json == JSON.string("en"))
                #expect(code.json.serialize() == "\"en\"")
                #expect(try ISO.`639`.Alpha2(jsonString: code.json.serialize()) == code)
                #expect(try ISO.`639`.Alpha2(code.json) == code)
            }

            @Test
            func `codes round-trip inside an array`() throws {
                let codes = [try ISO.`639`.Alpha2("nl"), try ISO.`639`.Alpha2("fr")]
                #expect(try [ISO.`639`.Alpha2](jsonString: codes.json.serialize()) == codes)
                #expect(
                    try [ISO.`639`.Alpha2].from(eventDecodingJsonBytes: codes.json.serialize().utf8.map(Byte.init(bitPattern:)))
                        == codes
                )
            }

            @Test
            func `decoding normalizes the case as the code does`() throws {
                #expect(try ISO.`639`.Alpha2(jsonString: "\"EN\"") == ISO.`639`.Alpha2("en"))
            }

            @Test
            func `an unknown code fails with the code error`() {
                #expect(throws: Either<JSON.Error, ISO.`639`.Alpha2.Error>.right(.invalidAlpha2Code("zz"))) {
                    try ISO.`639`.Alpha2(JSON.string("zz"))
                }
            }

            @Test
            func `a value that is not a string fails with the JSON error`() {
                #expect(throws: Either<JSON.Error, ISO.`639`.Alpha2.Error>.left(.typeMismatch(expected: "string", got: "null"))) {
                    try ISO.`639`.Alpha2(JSON.null)
                }
            }

            @Test
            func `an unknown code fails decoding as a JSON type mismatch`() {
                #expect(throws: JSON.Error.self) {
                    try ISO.`639`.Alpha2(jsonString: "\"zz\"")
                }
                #expect(throws: JSON.Error.self) {
                    try ISO.`639`.Alpha2.from(eventDecodingJsonBytes: "\"zz\"".utf8.map(Byte.init(bitPattern:)))
                }
            }
        }
    }
#endif
