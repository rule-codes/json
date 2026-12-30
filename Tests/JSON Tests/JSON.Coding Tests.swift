import Byte
import JSON
import Testing

@Suite
struct `JSON.Coding Tests` {

    static func same<Coding: JSON.Coding>(_ coding: Coding, _ output: Coding.Output) throws where Coding.Output: Equatable {
        let json = try coding.json(output)
        #expect(json == (try JSON.parse(String(decoding: try coding.serialize(output), as: UTF8.self))))
        #expect(try coding.parse(json: json) == output)
    }

    @Test
    func `What a coder writes as Byte has the octets it writes as UInt8`() throws {
        let coder = JSON.Array(JSON.String())
        let units: [UInt8] = try coder.serialize(["a", "\u{E9}"])
        let bytes: [Byte] = try coder.serialize(["a", "\u{E9}"])
        #expect(bytes == [Byte](bitPatterns: units))
        #expect(throws: JSON.Error.self) { let _: [Byte] = try JSON.Number<Double>().serialize(.infinity) }
    }

    @Test
    func `Encode writes a value as Byte, alone and into a buffer`() throws {
        let value = try JSON.parse(#"{"a":[1,"\u00e9"]}"#).value
        let units: [UInt8] = JSON.Encode.encode(value)
        let bytes: [Byte] = JSON.Encode.encode(value)
        #expect(bytes == [Byte](bitPatterns: units))
        var buffer = bytes
        JSON.Encode.encode(value, into: &buffer)
        #expect(buffer == bytes + bytes)
    }

    @Test
    func `A scalar makes the value its text parses to`() throws {
        try Self.same(JSON.Bool(), true)
        try Self.same(JSON.String(), "a \"quoted\" é\n")
        try Self.same(JSON.Number<Int>(), -42)
        try Self.same(JSON.Number<Int64>(), .max)
        try Self.same(JSON.Number<Double>(), 0.1)
        try Self.same(JSON.Number<Double>(), 2)
        try Self.same(JSON.Number<Double>(), 1e300)
        try Self.same(JSON.Count(), 3)
        try Self.same(JSON.Tree(), ["a": [1, nil, "b"]])
        try Self.same(JSON.Choice([1, 2]), 2)
    }

    @Test
    func `A collection makes the value its text parses to`() throws {
        try Self.same(JSON.Array(JSON.Number<Int>()), [3, 1, 2])
        try Self.same(JSON.Array(JSON.Number<Int>()), [])
        try Self.same(JSON.Set(JSON.String()), ["b", "a"])
        try Self.same(JSON.Dictionary(JSON.Bool()), ["b": true, "a": false, "é": true, "": false])
        try Self.same(JSON.Optional(JSON.String()), nil)
        try Self.same(JSON.Optional(JSON.String()), "a")
    }

    @Test
    func `An object leaves out the member its coder omits`() throws {
        let object = JSON.Object(
            JSON.Member("b", JSON.Number<Int>()),
            JSON.Member("a", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil))
        )
        let absent: String? = nil
        #expect(try object.json((1, absent)).serialize() == #"{"b":1}"#)
        #expect(try object.json((1, "x")).serialize() == #"{"b":1,"a":"x"}"#)
    }

    @Test
    func `A value of another kind is refused`() {
        #expect(throws: JSON.Error.typeMismatch(expected: "bool", got: "string")) { try JSON.Bool().parse(json: "a") }
        #expect(throws: JSON.Error.typeMismatch(expected: "string", got: "null")) { try JSON.String().parse(json: nil) }
        #expect(throws: JSON.Error.typeMismatch(expected: "number", got: "bool")) { try JSON.Number<Int>().parse(json: true) }
        #expect(throws: JSON.Error.self) { try JSON.Number<Int>().parse(json: 1.5) }
    }

    @Test
    func `A number that is not finite is refused`() {
        #expect(throws: JSON.Error.self) { try JSON.Number<Double>().json(.infinity) }
    }
}
