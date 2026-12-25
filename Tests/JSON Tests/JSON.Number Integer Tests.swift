import JSON
import Testing

@Suite
struct `JSON.Number Integer Tests` {
    @Test
    func `the largest unsigned 64-bit number is read and written whole`() throws {
        let value = try UInt64(jsonString: "18446744073709551615")
        #expect(value == UInt64.max)
        var bytes: [UInt8] = []
        try JSON.Number<UInt64>().serialize(value, into: &bytes)
        #expect(String(decoding: bytes, as: UTF8.self) == "18446744073709551615")
    }

    @Test(arguments: ["18446744073709551616", "-1", "1.5", "\"1\""])
    func `a value outside an unsigned 64-bit number is refused`(text: String) {
        #expect(throws: JSON.Error.self) { try UInt64(jsonString: text) }
    }

    @Test
    func `each width takes its own range`() throws {
        #expect(try Int32(jsonString: "-2147483648") == Int32.min)
        #expect(try UInt32(jsonString: "4294967295") == UInt32.max)
        #expect(try UInt(jsonString: "18446744073709551615") == UInt.max)
        #expect(throws: JSON.Error.self) { try Int32(jsonString: "2147483648") }
        #expect(throws: JSON.Error.self) { try UInt32(jsonString: "4294967296") }
        #expect(throws: JSON.Error.self) { try Int64(jsonString: "9223372036854775808") }
    }

    @Test
    func `a refusal in a list names its place`() {
        #expect {
            try [UInt32](jsonString: "[1, -1]")
        } throws: {
            "\($0)".contains("1") && "\($0)".contains("uint32")
        }
    }
}
