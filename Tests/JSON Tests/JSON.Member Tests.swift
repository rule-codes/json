import Coder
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

    @Test func `a member adds itself to the values of an object, and one that omits its value adds nothing`() throws {
        var members: [(String, JSON)] = []
        try JSON.Member("a", JSON.Number<Int>()).write(1, into: &members)
        try JSON.Member("b", JSON.Optional(JSON.Bool(), nulls: .omitted)).write(nil, into: &members)
        #expect(members.map(\.0) == ["a"])
        #expect(members.map(\.1) == [1])
    }

    @Test func `a value refused on its way to or from a tree is refused under the name of its member`() {
        let refusal = JSON.Error.typeMismatch(expected: "none", got: "one")
        let refusing = Map.Coder(
            upstream: JSON.Number<Int>(),
            forward: { (whole: consuming Int) throws(JSON.Error) in whole },
            backward: { (_: borrowing Int) throws(JSON.Error) -> Int in throw refusal }
        )
        var members: [(String, JSON)] = []
        #expect(throws: JSON.Error(refusal, under: .member("a"))) { try JSON.Member("a", refusing).write(1, into: &members) }
        #expect(throws: JSON.Error(refusal, under: .member("a"))) { try JSON.Object(JSON.Member("a", refusing)).json(1) }

        let unread = JSON.Error(.typeMismatch(expected: "bool", got: "number"), under: .member("a"))
        #expect(throws: unread) { try JSON.Dictionary(JSON.Bool()).parse(json: ["a": 1]) }
        #expect(throws: unread) { try JSON.Pairs(JSON.Bool()).parse(json: ["a": 1]) }
    }

    @Test func `a name that no case has is refused with the name it got`() {
        let bytes: [Byte] = [Byte](utf8: "{}")
        let span = bytes.span
        let input = JSON.Span.Stream(span)
        let error = JSON.Format.unknown("third", at: input)
        #expect(error.description.contains("expected one of the cases, got third"))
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
