import JSON
import Testing

@Suite struct `JSON.Member Tests` {
    static let pair = JSON.Object(JSON.Member("a", JSON.Number<Int>()), JSON.Member("b", JSON.Optional(JSON.Bool(), nulls: .omitted), absent: .some(nil)))

    static func text<Coding: JSON.Coding>(_ coding: Coding, _ output: Coding.Output) throws -> String {
        var text: [UInt8] = []
        try coding.serialize(output, into: &text)
        return String(decoding: text, as: UTF8.self)
    }

    @Test func `an object, a dictionary, an array and a set with nothing in them are written empty`() throws {
        let single = JSON.Object(JSON.Member("b", JSON.Optional(JSON.Bool(), nulls: .omitted)))
        #expect(try Self.text(single, nil) == "{}")
        #expect(try single.json(nil) == [:])
        #expect(try Self.text(JSON.Dictionary(JSON.Bool()), [:]) == "{}")
        #expect(try Self.text(JSON.Dictionary(key: JSON.Number<Int>(), value: JSON.Bool()), [:]) == "{}")
        #expect(try Self.text(JSON.Array(JSON.Bool()), []) == "[]")
        #expect(try Self.text(JSON.Set(JSON.Bool()), []) == "[]")
    }

    @Test func `an object states, writes and reads each of its members`() throws {
        let output: (Int, Bool?) = (1, true)
        #expect(try Self.text(Self.pair, output) == #"{"a":1,"b":true}"#)
        #expect(try Self.text(Self.pair, (2, nil)) == #"{"a":2}"#)
        #expect(try Self.pair.json(output) == ["a": 1, "b": true])
        #expect(
            Self.pair.shape
                == .object([.init(key: "a", shape: .integer, isRequired: true), .init(key: "b", shape: .optional(.boolean), isRequired: false)])
        )
        let read = try Self.pair.parse(#"{"x":[{}],"b":null,"a":3}"#)
        #expect(read.0 == 3 && read.1 == nil)
    }
}
