import Byte
import Testing

@testable import JSON

enum `JSON.Layout Tests` {}

extension `JSON.Layout Tests` {
    @Suite
    struct Test {

        @Test
        func `A compacted layout writes no whitespace`() {
            let json = JSON.object([("b", .number(1)), ("a", .array([.bool(true), .null]))])
            #expect(json.serialize() == #"{"b":1,"a":[true,null]}"#)
            #expect(json.serialize(layout: .compacted, keys: .preserved) == #"{"b":1,"a":[true,null]}"#)
        }

        @Test
        func `Sorted keys order the members of an object`() {
            let json = JSON.object([("b", .number(1)), ("a", .number(2))])
            #expect(json.serialize(keys: .sorted) == #"{"a":2,"b":1}"#)
        }

        @Test
        func `An indented layout puts members on lines of their own`() {
            let json = JSON.object([("a", .number(1))])
            #expect(json.serialize(layout: .indented).contains("\n"))
            #expect(json.serialize(layout: .indented, as: [UInt8].self) == Array(json.serialize(layout: .indented).utf8))
            #expect(json.serialize(layout: .indented, as: [Byte].self) == [Byte](bitPatterns: json.serialize(layout: .indented).utf8))
        }

        @Test
        func `An array is read by an ordinal index`() {
            let json = JSON.array([.number(10), .number(20)])
            #expect(json[Ordinal(1)] == .number(20))
            #expect(json[1] == .number(20))
            #expect(json[Ordinal(2)] == .null)
        }

        @Test
        func `A number is made from any integer`() {
            #expect(JSON.number(UInt8(7)) == .number(7))
            #expect(Int(JSON.number(Int64(-3))) == -3)
        }
    }
}
