#if Foundation
    import Foundation
    import JSON
    import Testing

    import JSON_Foundation_Integration

    @Suite
    struct `JSON.Foundation.encode Tests` {
        @Test
        func `a URL is its absolute string`() throws {
            let base = try #require(URL(string: "https://a.example/x/"))
            let values = [
                try #require(URL(string: "https://a.example/c d?q=1&r=é#f")),
                try #require(URL(string: "b", relativeTo: base)),
                URL(fileURLWithPath: "/tmp/x y"),
            ]
            try Oracle.agree(values) { $0.map(\.absoluteString) }
            Oracle.refuse(URL.self, [#""""#, "1", "null", "{}"])
        }

        @Test
        func `Data is Base64 text`() throws {
            let values = (0...70).map { count in Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 37 &+ 251) }) }
            try Oracle.agree(values) { $0 }
            Oracle.same(Data.self, [#""AAE=""#, #""AAF=""#, #""""#, #""AAE""#, #""!!!!""#, #""AA E=""#, #""AAE=\n""#, "[1,2]", "null"])
        }

        @Test
        func `a Date is its seconds since the reference date`() throws {
            let values = [0, 0.125, 700_000_000, -1.5, 1e20, 1e-7, 819_892_800.123456]
                .map { Date(timeIntervalSinceReferenceDate: $0) }
            try Oracle.agree(values) { $0 }
            Oracle.same(Date.self, ["1.5", #""x""#, "null", "true"])
            #expect(throws: EncodingError.self) { try JSON.Foundation.encode(Date(timeIntervalSinceReferenceDate: .infinity)) }
        }

        @Test
        func `a Decimal is a number with all its digits`() throws {
            let texts = ["0", "-0.50", "1e30", "123456789012345678901234567890.123456789", "1e-30", "100", "-12.5"]
            let values = try texts.map { try #require(Decimal(string: $0)) }
            try Oracle.agree(values) { $0 }
            Oracle.same(Decimal.self, texts + ["0.1", "1e200", #""1""#, "null"])
            #expect(throws: EncodingError.self) { try JSON.Foundation.encode(Decimal.nan) }
        }

        @Test
        func `floating-point numbers have the platform's text`() throws {
            var doubles = [0, -0.0, 1, 100, 0.1, 1e20, 1e21, 1e-7, 1.5e300, 9_007_199_254_740_992, .greatestFiniteMagnitude, .leastNonzeroMagnitude]
            var bits: UInt64 = 0x9E37_79B9_7F4A_7C15
            for _ in 0..<2000 {
                bits = bits &* 6_364_136_223_846_793_005 &+ 1
                let value = Double(bitPattern: bits)
                if value.isFinite { doubles.append(value) }
                doubles.append(Double(Int64(bitPattern: bits)))
            }
            try Oracle.agree(doubles) { $0 }
            try Oracle.agree([Float(0), 1, 0.1, 1e20, 16_777_216, .greatestFiniteMagnitude]) { $0 }
            Oracle.same(Double.self, ["1", "1e400", "1e-400", "0e-400", #""NaN""#, "null"])
            Oracle.same(Float.self, ["1e39", "0.1"])
        }

        @Test
        func `non-conforming floating-point numbers are refused`() {
            Oracle.refuseToEncode([Double.nan])
            Oracle.refuseToEncode([Double.infinity])
            Oracle.refuseToEncode([-Float.infinity])
        }

        @Test
        func `a repeated name gives its first value, as in JSONDecoder, where every other reader takes the last`() throws {
            let text = #"{"a":1,"a":2}"#
            Oracle.same([String: Int].self, [text])
            #expect(try JSON.Foundation.decode([String: Int].self, from: Data(text.utf8)) == ["a": 1])
        }

        @Test
        func `a whole number is an integer as in JSONDecoder, however it is written`() {
            Oracle.same(Int.self, ["-0", "1.0", "1e2", "10e-1", "1.5", "9007199254740993.0", "1E400"])
        }

        @Test
        func `integers of every width`() throws {
            try Oracle.agree([Int.min, -1, 0, Int.max]) { $0 }
            try Oracle.agree([UInt64.max]) { $0 }
            try Oracle.agree([Int128.min, Int128.max]) { $0 }
            try Oracle.agree([UInt128.max]) { $0 }
            Oracle.same(Int.self, ["1.0", "1e2", "-0", "1.5", "9223372036854775808", #""1""#, "null"])
            Oracle.same(Int8.self, ["300"])
        }

        @Test
        func `strings are escaped as the platform escapes them`() throws {
            let scalars = (0...0x7F).compactMap(Unicode.Scalar.init).map(Character.init)
            try Oracle.agree([String(scalars), "a/b", "é\u{2028}\u{2029}🙂"]) { $0 }
        }

        @Test
        func `nested containers, optionals and keys`() throws {
            let value = Record(
                links: ["a": [try #require(URL(string: "https://a.example/"))]],
                blobs: [Data([1, 2, 3]), nil],
                price: Decimal(string: "19.99"),
                when: Date(timeIntervalSinceReferenceDate: 2),
                empty: Empty(),
                counts: [1: "one"]
            )
            let ours = try JSON.Foundation.encode(value)
            let theirs = try JSONEncoder().encode(value)
            #expect(try JSONDecoder().decode(Record.self, from: ours) == value)
            #expect(try JSON.Foundation.decode(Record.self, from: theirs) == value)
            #expect(try Oracle.sorted(ours) == Oracle.sorted(theirs))
        }

        @Test
        func `errors have the platform's case and coding path`() {
            Oracle.same(Record.self, [#"{"links":{"a":[""]}}"#, #"{"links":{"a":1}}"#, #"{}"#, "[]", "null", "{", ""])
            Oracle.same([String: Int].self, [#"{"a":1,"a":2}"#, #"{"a":null}"#])
            Oracle.same([Data].self, [#"["AAE=",5]"#])
            Oracle.same([[Int]].self, ["[1]", "[null]", "[[1,null]]", "{}"])
        }

        @Test
        func `a top-level value that encodes nothing is refused`() {
            Oracle.refuseToEncode(Empty())
        }

        @Test
        func `an error inside a value keeps its coding path when encoding`() {
            let value = [["a": [1.0, Double.nan]]]
            var path: [String] = []
            do throws(EncodingError) {
                _ = try JSON.Foundation.encode(value)
            } catch {
                if case .invalidValue(_, let context) = error { path = context.codingPath.map(\.stringValue) }
            }
            #expect(path == ["Index 0", "a", "Index 1"])
        }

        @Test
        func `a byte order mark is skipped`() throws {
            #expect(try JSON.Foundation.decode(Int.self, from: Data([0xEF, 0xBB, 0xBF, 0x31])) == 1)
        }
    }

    struct Empty: Codable, Equatable {
        init() {}
        init(from decoder: any Decoder) throws {}
        func encode(to encoder: any Encoder) throws {}
    }

    struct Record: Codable, Equatable {
        var links: [String: [URL]]
        var blobs: [Data?]
        var price: Decimal?
        var when: Date
        var empty: Empty
        var counts: [Int: String]
    }
#endif
