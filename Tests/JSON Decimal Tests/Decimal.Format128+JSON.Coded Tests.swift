#if Decimal
    import Coder
    import Decimal
    import JSON
    import JSON_Decimal
    import Testing

    @Suite struct `Decimal.Format128+JSON.Coded Tests` {

        @Test
        func `a decimal number is read and written as its text`() throws {
            let value = try Decimal::Decimal.Format128(json: .string("-10.250"))
            #expect(try value.json == .string("-10.250"))
        }

        @Test
        func `a text that is not a decimal number is refused`() {
            #expect(throws: JSON.Error.self) { try Decimal::Decimal.Format128(json: .string("ten")) }
        }

        @Test(arguments: ["NaN", "Infinity", "-Infinity"])
        func `a decimal that is no finite number is refused`(text: String) {
            #expect(throws: JSON.Error.typeMismatch(expected: "decimal number", got: "\"\(text)\"")) {
                try Decimal::Decimal.Format128(json: .string(text))
            }
        }
    }
#endif
