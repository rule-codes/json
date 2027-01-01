#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Decimal
    import JSON
    import JSON_Decimal
    import Testing

    extension Allocations {
        static let price: Decimal::Decimal.Format128? = {
            do { return try JSON.Decimal(text: "1.50").value } catch { return nil }
        }()
        static let priceText: [Byte] = [Byte](utf8: "1.50")

        @Test
        func `JSON.Decimal.init(_:) writes the text of a number`() throws {
            let price = try #require(Self.price)
            // CEILING: The decimal writes its digits into an array of bytes, and the text is made from that array.
            Self.record("JSON.Decimal.init(_:)", expected: 1) { do { Benchmark.consume(try JSON.Decimal(price)) } catch {} }
        }

        @Test
        func `JSON.Decimal.Coder.parse(_:) keeps the digits of a number`() {
            Self.record("JSON.Decimal.Coder.parse(_:)", expected: 0) {
                let span = Self.priceText.span
                var events = JSON.Span.Stream(span)
                do { Benchmark.consume(try JSON.Decimal.coder.parse(&events)) } catch {}
            }
        }
    }
#endif
