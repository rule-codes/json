#if ISO_4217
    import Coder_Macros
    import ISO_4217
    import JSON
    import JSON_ISO_4217
    import JSON_Macros
    import Testing

    enum `JSON ISO 4217 Tests` {}

    extension `JSON ISO 4217 Tests` {
        @Coded
        struct Price: Equatable, Sendable {
            var currency: ISO.`4217`.Code
        }

        @Suite
        struct Test {
            @Test
            func `a currency is coded as its code`() throws {
                let price = Price(currency: try ISO.`4217`.Code("eur"))
                #expect(String(decoding: try Price.coder.serialize(price), as: UTF8.self) == #"{"currency":"EUR"}"#)
                #expect(try Price.coder.parse(#"{"currency":"EUR"}"#) == price)
                #expect(Price.coder.shape == .object([JSON.Shape.Member(key: "currency", shape: .string, isRequired: true)]))
            }

            @Test
            func `a text that is no currency code is refused`() {
                #expect(throws: JSON.Error.self) { try Price.coder.parse(#"{"currency":"EURO"}"#) }
                #expect(throws: JSON.Error.self) { try Price.coder.parse(#"{"currency":3}"#) }
            }
        }
    }
#endif
