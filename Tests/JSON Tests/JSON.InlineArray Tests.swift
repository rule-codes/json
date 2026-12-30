import JSON
import Testing

@Suite
struct `JSON.InlineArray Tests` {
    private func text<Value: JSON.Coded>(_ value: Value) throws -> Swift::String {
        var bytes: [UInt8] = []
        try Value.coder.serialize(value, into: &bytes)
        return Swift::String(decoding: bytes, as: UTF8.self)
    }

    @Test
    func `a fixed-length array reads back what it wrote`() throws {
        let value: [3 of Int8] = [-128, 0, 127]
        #expect(try text(value) == "[-128,0,127]")
        let read = try [3 of Int8].coder.parse("[-128,0,127]")
        #expect(read[0] == -128 && read[1] == 0 && read[2] == 127)
        #expect(try text([3 of Int8](json: value.json)) == "[-128,0,127]")
        #expect(try text([0 of Int].coder.parse("[]")) == "[]")
    }

    @Test
    func `each list of one kind has the shape of a list of its element`() {
        #expect([2 of Int8].coder.shape == .array(.integer))
        #expect(ContiguousArray<Bool>.coder.shape == .array(.boolean))
        #expect(Range<Double>.coder.shape == .array(.number))
        #expect(PartialRangeUpTo<UInt8>.coder.shape == .array(.integer))
    }

    @Test(arguments: ["[]", "[1]", "[1,2,3]", "[1,2", "[1,]", "[1 2]", "{}"])
    func `another count of elements is refused`(text: Swift::String) {
        #expect(throws: JSON.Error.self) { _ = try [2 of Int].coder.parse(text) }
    }

    @Test
    func `an element refused in a fixed-length array names its place`() {
        #expect {
            _ = try [2 of UInt8].coder.parse("[1,256]")
        } throws: {
            "\($0)".contains("uint8") && "\($0)".contains("1")
        }
        #expect(throws: JSON.Error.self) { _ = try [0 of Int].coder.parse("[1]") }
    }

    @Test
    func `a contiguous array reads back what it wrote`() throws {
        let value: ContiguousArray<UInt16> = [0, .max]
        #expect(try text(value) == "[0,65535]")
        #expect(try ContiguousArray<UInt16>(jsonString: "[0,65535]") == value)
        #expect(try ContiguousArray<UInt16>(json: value.json) == value)
        #expect(throws: JSON.Error.self) { try ContiguousArray<UInt16>(jsonString: "[65536]") }
    }

    @Test
    func `a range is written as its bounds`() throws {
        let value = Int128.min..<Int128.max
        #expect(try Range<Int128>.coder.parse(text(value)) == value)
        #expect(try Range<Int128>(json: value.json) == value)
        #expect(try text(2..<5) == "[2,5]")
        #expect(try Range<Int>(jsonString: "[2,2]") == 2..<2)
    }

    @Test(arguments: ["[5,2]", "[1]", "[1,2,3]", "[1,128]"])
    func `bounds that are no range are refused`(text: Swift::String) {
        #expect(throws: JSON.Error.self) { try Range<Int8>(jsonString: text) }
    }

    @Test
    func `a partial range up to a bound is written as its bound`() throws {
        let value = ..<UInt8.max
        #expect(try text(value) == "[255]")
        #expect(try PartialRangeUpTo<UInt8>(jsonString: "[255]").upperBound == .max)
        #expect(try PartialRangeUpTo<UInt8>(json: value.json).upperBound == .max)
        #expect(throws: JSON.Error.self) { try PartialRangeUpTo<UInt8>(jsonString: "[256]") }
        #expect(throws: JSON.Error.self) { try PartialRangeUpTo<UInt8>(jsonString: "[1,2]") }
    }
}
