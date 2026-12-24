import Testing

@testable import JSON

enum `IETF.RFC.8259 Tests` {}

extension `IETF.RFC.8259 Tests` {
    @Suite
    struct `RFC 8259 Conformance Tests` {

        @Test
        func `Reject leading zeros`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("007")
            }
        }

        @Test
        func `Reject leading zeros in negative`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("-007")
            }
        }

        @Test
        func `Reject plus sign on positive numbers`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("+42")
            }
        }

        @Test
        func `Reject bare decimal point`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse(".5")
            }
        }

        @Test
        func `Reject trailing decimal point`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("5.")
            }
        }

        @Test
        func `Reject bare exponent`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("e10")
            }
        }

        @Test
        func `Reject NaN`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("NaN")
            }
        }

        @Test
        func `Reject Infinity`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("Infinity")
            }
        }

        @Test
        func `Reject hex numbers`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("0x1F")
            }
        }

        @Test
        func `Reject unterminated string`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"hello")
            }
        }

        @Test
        func `Reject invalid escape`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"\\q\"")
            }
        }

        @Test
        func `Reject incomplete unicode escape`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"\\u00\"")
            }
        }

        @Test
        func `Reject invalid unicode escape`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"\\uGGGG\"")
            }
        }

        @Test
        func `Reject unescaped control character`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"\u{01}\"")
            }
        }

        @Test
        func `Reject unescaped newline in string`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"hello\nworld\"")
            }
        }

        @Test
        func `Reject unescaped tab in string`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("\"hello\tworld\"")
            }
        }

        @Test
        func `Reject trailing content`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("123 456")
            }
        }

        @Test
        func `Reject multiple values`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{}{}")
            }
        }

        @Test
        func `Reject unclosed array`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("[1, 2")
            }
        }

        @Test
        func `Reject unclosed object`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{\"key\": 1")
            }
        }

        @Test
        func `Reject trailing comma in array`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("[1, 2, ]")
            }
        }

        @Test
        func `Reject trailing comma in object`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{\"key\": 1, }")
            }
        }

        @Test
        func `Reject unquoted object key`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{key: 1}")
            }
        }

        @Test
        func `Reject single quotes`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("'hello'")
            }
        }

        @Test
        func `Reject missing colon in object`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{\"key\" 1}")
            }
        }

        @Test
        func `Reject missing value in object`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("{\"key\":}")
            }
        }

        @Test
        func `Reject undefined`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("undefined")
            }
        }

        @Test
        func `Reject True (capitalized)`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("True")
            }
        }

        @Test
        func `Reject FALSE (all caps)`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("FALSE")
            }
        }

        @Test
        func `Reject NULL (all caps)`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("NULL")
            }
        }

        @Test
        func `Reject empty input`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("")
            }
        }

        @Test
        func `Reject whitespace only`() throws {
            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse("   ")
            }
        }

        @Test
        func `Respect depth limit`() throws {

            let json = String(repeating: "[", count: 10) + "1" + String(repeating: "]", count: 10)

            let value = try JSON.Decode.parse(json)
            #expect(value.array != nil)

            #expect(throws: IETF.RFC.`8259`.Error.self) {
                try JSON.Decode.parse(json, depth: 5)
            }
        }

        @Test
        func `Parse UTF-8 string`() throws {
            let value = try JSON.Decode.parse("\"日本語\"")
            #expect(value.string == "日本語")
        }

        @Test
        func `Parse emoji`() throws {
            let value = try JSON.Decode.parse("\"Hello 👋\"")
            #expect(value.string == "Hello 👋")
        }

        @Test
        func `Parse surrogate pair via unicode escapes`() throws {

            let value = try JSON.Decode.parse("\"\\uD83D\\uDE00\"")
            #expect(value.string == "😀")
        }

        @Test
        func `Object preserves insertion order`() throws {
            let json = "{\"z\":1,\"a\":2,\"m\":3}"
            let value = try JSON.Decode.parse(json)
            let keys = value.object?.map(\.key)
            #expect(keys == ["z", "a", "m"])
        }

        @Test
        func `a repeated name gives its first value`() throws {
            let json = "{\"key\":1,\"key\":2}"
            let value = try JSON.Decode.parse(json)

            #expect(value["key"]?.number?.int64 == 1)
        }

        @Test
        func `Parse large integer`() throws {
            let value = try JSON.Decode.parse("9223372036854775807")
            #expect(value.number?.int64 == Int64.max)
        }

        @Test
        func `Parse very large number as double`() throws {
            let value = try JSON.Decode.parse("1e308")
            #expect(value.number?.double != nil)
        }
    }
}

extension `IETF.RFC.8259 Tests` {
    @Suite
    struct `Strings and names` {

        @Test(arguments: [[0x22, 0xFF, 0x22], [0x22, 0xC0, 0xAF, 0x22], [0x22, 0xED, 0xBA, 0xAD, 0x22], [0x7B, 0x22, 0xFF, 0x22, 0x3A, 0x31, 0x7D]] as [[UInt8]])
        func `bytes that are not UTF-8 are refused`(_ octets: [UInt8]) {
            #expect {
                try JSON.Decode.parse(octets.map(Byte.init(bitPattern:)))
            } throws: { error in
                guard case .invalidUTF8 = error as? IETF.RFC.`8259`.Error else { return false }
                return true
            }
        }

        @Test
        func `a member is read under its own code units only`() throws {
            let coder = JSON.Object(JSON.Member("\u{e9}", JSON.String()))
            let text = [UInt8](#"{"e\u0301": "decomposed", "\u00e9": "composed"}"#.utf8).map(Byte.init(bitPattern:))
            #expect(try Self.read(coder, from: text.span) == "composed")
        }

        static func read(
            _ coder: JSON.Object<JSON.String>,
            from bytes: borrowing Swift.Span<Byte>
        ) throws(JSON.Error) -> String {
            var input = JSON.Span.Stream(bytes)
            return try coder.parse(&input)
        }

        @Test
        func `an escaped and an unescaped spelling of one name are one member`() throws {
            let value = try JSON.Decode.parse(#"{"a\u005Cb": 1}"#)
            #expect(value[#"a\b"#]?.number?.int64 == 1)
        }

        @Test
        func `a choice is not a canonically equivalent text`() throws {
            let coder = JSON.Choice(["\u{e9}"])
            #expect(try coder.parse(json: JSON.string("\u{e9}")) == "\u{e9}")
            #expect(throws: JSON.Error.self) { try coder.parse(json: JSON.string("e\u{301}")) }
        }
    }
}
