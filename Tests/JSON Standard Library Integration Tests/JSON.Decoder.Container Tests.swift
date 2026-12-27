import Testing

@testable import JSON
@testable import JSON_Standard_Library_Integration

private enum Field: String, CodingKey {
    case single, list, nested, nothing, inner, parent, other
}

private struct Primitives: Equatable {
    var bool = true
    var string = "text"
    var double = 1.5
    var float: Float = 0.25
    var int = -1
    var int8: Int8 = -8
    var int16: Int16 = -16
    var int32: Int32 = -32
    var int64: Int64 = -64
    var uint: UInt = 1
    var uint8: UInt8 = 8
    var uint16: UInt16 = 16
    var uint32: UInt32 = 32
    var uint64: UInt64 = .max
}

private struct Single<Value: Codable & Equatable>: Codable, Equatable {
    var value: Value

    init(_ value: Value) { self.value = value }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        #expect(container.codingPath.map(\.stringValue) == decoder.codingPath.map(\.stringValue))
        value = try container.decode(Value.self)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        #expect(container.codingPath.map(\.stringValue) == encoder.codingPath.map(\.stringValue))
        try container.encode(value)
    }
}

private struct Listed: Codable, Equatable {
    var values = Primitives()

    init() {}

    init(from decoder: any Decoder) throws {
        var list = try decoder.unkeyedContainer()
        #expect(try list.decodeNil())
        values.bool = try list.decode(Bool.self)
        values.string = try list.decode(String.self)
        values.double = try list.decode(Double.self)
        values.float = try list.decode(Float.self)
        values.int = try list.decode(Int.self)
        values.int8 = try list.decode(Int8.self)
        values.int16 = try list.decode(Int16.self)
        values.int32 = try list.decode(Int32.self)
        values.int64 = try list.decode(Int64.self)
        values.uint = try list.decode(UInt.self)
        values.uint8 = try list.decode(UInt8.self)
        values.uint16 = try list.decode(UInt16.self)
        values.uint32 = try list.decode(UInt32.self)
        values.uint64 = try list.decode(UInt64.self)
        #expect(try list.decode([Int].self) == [2])
        let keyed = try list.nestedContainer(keyedBy: Field.self)
        #expect(try keyed.decode(Int.self, forKey: .inner) == 3)
        var nested = try list.nestedUnkeyedContainer()
        #expect(try nested.decode(Int.self) == 4)
        #expect(try Int(from: list.superDecoder()) == 5)
        #expect(list.isAtEnd)
        _ = keyed.codingPath
    }

    func encode(to encoder: any Encoder) throws {
        var list = encoder.unkeyedContainer()
        try list.encodeNil()
        try list.encode(values.bool)
        try list.encode(values.string)
        try list.encode(values.double)
        try list.encode(values.float)
        try list.encode(values.int)
        try list.encode(values.int8)
        try list.encode(values.int16)
        try list.encode(values.int32)
        try list.encode(values.int64)
        try list.encode(values.uint)
        try list.encode(values.uint8)
        try list.encode(values.uint16)
        try list.encode(values.uint32)
        try list.encode(values.uint64)
        try list.encode([2])
        var keyed = list.nestedContainer(keyedBy: Field.self)
        try keyed.encode(3, forKey: .inner)
        var nested = list.nestedUnkeyedContainer()
        try nested.encode(4)
        try 5.encode(to: list.superEncoder())
        #expect(list.count == 19)
    }
}

private struct Keyed: Codable, Equatable {
    init() {}

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Field.self)
        #expect(decoder.userInfo.isEmpty)
        #expect(try container.decodeNil(forKey: .nothing))
        var list = try container.nestedUnkeyedContainer(forKey: .list)
        #expect(try list.decode(Int.self) == 1)
        #expect(try Int(from: container.superDecoder()) == 2)
        #expect(try Int(from: container.superDecoder(forKey: .parent)) == 3)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Field.self)
        #expect(encoder.userInfo.isEmpty)
        try container.encodeNil(forKey: .nothing)
        var list = container.nestedUnkeyedContainer(forKey: .list)
        try list.encode(1)
        try 2.encode(to: container.superEncoder())
        try 3.encode(to: container.superEncoder(forKey: .parent))
    }
}

private struct Orphan: Decodable {
    init(from decoder: any Decoder) throws {
        _ = try decoder.container(keyedBy: Field.self).superDecoder()
    }
}

private func roundTrip<Value: Codable>(_ value: Value) throws -> Value {
    try JSON.decode(Value.self, from: try JSON.encode(value))
}

private struct Wide: Codable, Equatable {
    let signed: Int128
    let unsigned: UInt128
}

private struct WideList: Codable, Equatable {
    let signed: Int128
    let unsigned: UInt128

    init(signed: Int128, unsigned: UInt128) {
        self.signed = signed
        self.unsigned = unsigned
    }

    init(from decoder: any Decoder) throws {
        var list = try decoder.unkeyedContainer()
        signed = try list.decode(Int128.self)
        unsigned = try list.decode(UInt128.self)
    }

    func encode(to encoder: any Encoder) throws {
        var list = encoder.unkeyedContainer()
        try list.encode(signed)
        try list.encode(unsigned)
    }
}

@Suite struct `JSON.Decoder.Container Tests` {
    @Test func `every primitive survives a single-value container`() throws {
        let all = Primitives()
        #expect(try roundTrip(Single(all.bool)) == Single(all.bool))
        #expect(try roundTrip(Single(all.string)) == Single(all.string))
        #expect(try roundTrip(Single(all.double)) == Single(all.double))
        #expect(try roundTrip(Single(all.float)) == Single(all.float))
        #expect(try roundTrip(Single(all.int)) == Single(all.int))
        #expect(try roundTrip(Single(all.int8)) == Single(all.int8))
        #expect(try roundTrip(Single(all.int16)) == Single(all.int16))
        #expect(try roundTrip(Single(all.int32)) == Single(all.int32))
        #expect(try roundTrip(Single(all.int64)) == Single(all.int64))
        #expect(try roundTrip(Single(all.uint)) == Single(all.uint))
        #expect(try roundTrip(Single(all.uint8)) == Single(all.uint8))
        #expect(try roundTrip(Single(all.uint16)) == Single(all.uint16))
        #expect(try roundTrip(Single(all.uint32)) == Single(all.uint32))
        #expect(try roundTrip(Single(all.uint64)) == Single(all.uint64))
        #expect(try roundTrip(Single([1])) == Single([1]))
    }

    @Test func `every primitive survives an unkeyed container, with its nested forms`() throws {
        #expect(try roundTrip(Listed()).values == Primitives())
    }

    @Test func `a keyed container carries null, a nested list and both superclass slots`() throws {
        #expect(try roundTrip(Keyed()) == Keyed())
        #expect(throws: DecodingError.self) { try JSON.decode(Orphan.self, from: [Byte](utf8: "{}")) }
    }

    @Test func `a decoding key is made from a name or a position`() throws {
        let named = try #require(JSON.Decoder.Key(stringValue: "name"))
        #expect(named.intValue == nil)
        let numbered = try #require(JSON.Decoder.Key(intValue: 4))
        #expect(numbered.stringValue == "4")
    }

    @Test func `a value's size counts itself and everything inside it`() {
        for (text, size) in [(#"[1,{"b":2}]"#, 4), (#"{"a":[1,2]}"#, 4)] {
            let tally = JSON.Decoder.Document.Tally()
            #expect(throws: DecodingError.self) { try JSON.decode(String.self, from: [Byte](utf8: text), tally: tally) }
            #expect(tally.built == Cardinal(UInt(size)))
        }
    }

    @Test func `the widest integers survive keyed and unkeyed containers`() throws {
        #expect(try roundTrip(Wide(signed: .min, unsigned: .max)) == Wide(signed: .min, unsigned: .max))
        #expect(try roundTrip(WideList(signed: .min, unsigned: .max)) == WideList(signed: .min, unsigned: .max))
    }
}
