#if Decimal
    import Coder
    import Decimal
    import JSON
    import JSON_Decimal
    import Testing

    @Suite struct `JSON.Decimal Tests` {

        @Test(arguments: ["100.50", "10000", "0.00", "-1.5", "1e3", "0.1", "12345678901234567890.123456789"])
        func `a number is written digit for digit as it was read`(text: String) throws {
            let amounts = try [JSON.Decimal].coder.parse("[\(text)]")
            #expect(amounts.map(\.text) == [text])
            var written: [UInt8] = []
            try [JSON.Decimal].coder.serialize(amounts, into: &written)
            #expect(String(decoding: written, as: UTF8.self) == "[\(text)]")
        }

        @Test(arguments: ["100.50", "0.00", "10000"])
        func `a number keeps its digits through a JSON value`(text: String) throws {
            let amount = try JSON.Decimal(text: text)
            let json = try JSON.Decimal.coder.json(amount)
            #expect(json.isNumber)
            #expect(try JSON.Decimal(json: json) == amount)
        }

        @Test
        func `a number has the shape of a number and describes itself by its digits`() throws {
            #expect(JSON.Decimal.coder.shape == .number)
            #expect(String(describing: try JSON.Decimal(text: "100.50")) == "100.50")
        }

        @Test
        func `a number gives its value in base ten`() throws {
            let value = try Decimal::Decimal.Format128.text("0.30".utf8Span.span)
            #expect(try JSON.Decimal(text: "0.30").value == value)
            #expect(try JSON.Decimal(value).text == "0.30")
            let whole: JSON.Decimal = 10000
            #expect(whole.text == "10000")
        }

        @Test(arguments: ["", "ten", "1,5", "01", "NaN", "Infinity", "1 "])
        func `a text that is no number of JSON is refused`(text: String) {
            #expect(throws: JSON.Error.self) { try JSON.Decimal(text: text) }
        }

        @Test
        func `a decimal that is no finite number is refused`() throws {
            let value = try Decimal::Decimal.Format128.text("NaN".utf8Span.span)
            #expect(throws: JSON.Error.self) { try JSON.Decimal(value) }
        }

        @Test
        func `a text in the place of a number is refused`() {
            #expect(throws: JSON.Error.self) { try JSON.Decimal(json: .string("100.50")) }
        }
    }
#endif
