import Byte
import JSON
import JSON_Test_Support
import Testing

@Suite
struct `JSON.Laws Tests` {
    typealias Laws = JSON.Laws
}

private typealias Word = Map<String, String, JSON.Error>.Coder<JSON.String>

private struct Uneven: JSON.Coding {
    typealias Input = JSON.Span.Stream
    typealias Output = String
    typealias Buffer = [Byte]
    typealias Failure = JSON.Error

    var shape: JSON.Shape { .integer }

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> String { try JSON.String().parse(&input) }

    func serialize(_ output: borrowing String, into buffer: inout [Byte]) throws(JSON.Error) {
        try JSON.String().serialize(output, into: &buffer)
    }

    func json(_ output: borrowing String) throws(JSON.Error) -> JSON { .string((copy output).uppercased()) }

    func parse(json: JSON) throws(JSON.Error) -> String { json.serialize() }
}

private struct Shouted: JSON.Coded, Equatable {
    var text: String

    static var coder: Map<String, Shouted, JSON.Error>.Coder<JSON.String> {
        Map.Coder(
            upstream: JSON.String(),
            forward: { (text: String) throws(JSON.Error) in Shouted(text: text) },
            backward: { (value: Shouted) throws(JSON.Error) in value.text.uppercased() }
        )
    }
}

private struct Pair: JSON.Treed, Equatable {
    var first: Int
    var second: Int

    init(first: Int, second: Int) {
        self.first = first
        self.second = second
    }

    init(tree: JSON) throws(JSON.Error) {
        self.init(first: try Int(json: tree["first"]), second: try Int(json: tree["second"]))
    }

    func tree() throws(JSON.Error) -> JSON { ["first": try first.json, "second": try second.json] }
}

private struct Half: JSON.Treed, Equatable {
    var first: Int
    var second: Int

    init(first: Int, second: Int) {
        self.first = first
        self.second = second
    }

    init(tree: JSON) throws(JSON.Error) { self.init(first: try Int(json: tree), second: 0) }

    func tree() throws(JSON.Error) -> JSON { try first.json }
}

private struct Rounded: JSON.Numeric {
    var amount: Double

    init(amount: Double) { self.amount = amount }

    init(integerLiteral value: Int) { self.amount = Double(value) }

    init?(exactly source: some BinaryInteger) {
        guard let amount = Double(exactly: source) else { return nil }
        self.amount = amount
    }

    static var shape: JSON.Shape { .integer }

    var magnitude: Double { amount.magnitude }

    static func + (lhs: Self, rhs: Self) -> Self { Self(amount: lhs.amount + rhs.amount) }

    static func - (lhs: Self, rhs: Self) -> Self { Self(amount: lhs.amount - rhs.amount) }

    static func * (lhs: Self, rhs: Self) -> Self { Self(amount: lhs.amount * rhs.amount) }

    static func *= (lhs: inout Self, rhs: Self) { lhs.amount *= rhs.amount }

    static func parse(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        Self(amount: try Double.parse(events: &events))
    }

    static func parse(number: IETF.RFC.`8259`.Number) throws(JSON.Error) -> Self {
        Self(amount: try Double.parse(number: number))
    }

    static func value(_ value: Self) -> IETF.RFC.`8259`.Value? { Double.value(value.amount.rounded()) }
}

extension `JSON.Laws Tests` {

    private static func check<Coding: JSON.Coding>(
        _ coding: Coding,
        _ outputs: Coding.Output...,
        refusing others: [JSON] = []
    ) throws where Coding.Output: Equatable {
        for output in outputs {
            #expect(try Laws.writes(output, alikeInTextAndTreeBy: coding), "\(coding)")
            #expect(try Laws.restores(output, by: coding), "\(coding)")
            #expect(try Laws.describes(output, inTheShapeOf: coding), "\(coding)")
            #expect(Laws.reads(try coding.json(output), alikeInTextAndTreeBy: coding), "\(coding)")
        }
        let common: [JSON] = [nil, true, 1, 1.5, -1, "a", "1", [], [1], [1, 2], [2, 1], ["a", "a"], [:], ["a": 1]]
        for json in common + others {
            #expect(Laws.reads(json, alikeInTextAndTreeBy: coding), "\(coding) \(json.serialize())")
        }
    }

    private static func counted<Value: JSON.Numeric>(_: Value.Type) throws where Value: FixedWidthInteger {
        for value in [Value.min, 0, 1, .max] {
            #expect(Laws.counts(value), "\(Value.self) \(value)")
            #expect(try Laws.names(value, by: JSON.Number<Value>()), "\(Value.self) \(value)")
        }
    }

    private static func counted<Value: JSON.Numeric>(floating _: Value.Type) where Value: BinaryFloatingPoint {
        let values: [Value] = [
            0, -0.0, 0.1, 1.5, .pi, .greatestFiniteMagnitude, -.greatestFiniteMagnitude, .leastNonzeroMagnitude, .ulpOfOne,
            .infinity, -.infinity, .nan,
        ]
        for value in values { #expect(Laws.counts(value), "\(Value.self) \(value)") }
    }

    @Test
    func `every coder of one value keeps every law`() throws {
        try Self.check(JSON.Bool(), true, false)
        try Self.check(JSON.String(), "", "a \"quoted\" \\ é\u{1F600}\n\u{0}")
        try Self.check(JSON.Number<Int>(), .min, 0, .max, refusing: [1e2, 1e300])
        try Self.check(JSON.Number<UInt8>(), 0, 255, refusing: [255, 256])
        try Self.check(JSON.Number<Double>(), 0.1, -1e300, .leastNonzeroMagnitude)
        try Self.check(JSON.Count(), 0, 3)
        try Self.check(JSON.Tree(), nil, ["a": [1, nil, "b"], "é": [:]])
        try Self.check(JSON.Choice([1, 2]), 1, 2)
        try Self.check(Word(upstream: JSON.String(), forward: { text in text }, backward: { text in text }), "a")
    }

    @Test
    func `every coder of many values keeps every law`() throws {
        try Self.check(JSON.Array(JSON.Number<Int>()), [], [3, 1, 2])
        try Self.check(JSON.Contiguous(JSON.Number<Int>()), [], [3, 1, 2])
        try Self.check(JSON.Set(JSON.String()), [], ["b", "a"])
        try Self.check(JSON.Dictionary(JSON.Bool()), [:], ["b": true, "a": false, "": true], refusing: [["a": true]])
        try Self.check(JSON.Optional(JSON.String()), nil, "a")
        try Self.check(JSON.Range(JSON.Number<Int>()), 1..<1, 1..<2)
        #expect(Laws.reads([1, 2], alikeInTextAndTreeBy: JSON.Array(JSON.Number<UInt8>())))
    }

    @Test
    func `an object writes alike and in its shape, with and without its optional member`() throws {
        let object = JSON.Object(
            JSON.Member("b", JSON.Number<Int>()),
            JSON.Member("a", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil))
        )
        for text in [nil, "x"] as [String?] {
            #expect(try Laws.writes((1, text), alikeInTextAndTreeBy: object))
            #expect(try Laws.describes((1, text), inTheShapeOf: object))
        }
    }

    @Test
    func `every number keeps its law`() throws {
        try Self.counted(Int.self)
        try Self.counted(Int8.self)
        try Self.counted(Int16.self)
        try Self.counted(Int32.self)
        try Self.counted(Int64.self)
        try Self.counted(Int128.self)
        try Self.counted(UInt.self)
        try Self.counted(UInt8.self)
        try Self.counted(UInt16.self)
        try Self.counted(UInt32.self)
        try Self.counted(UInt64.self)
        try Self.counted(UInt128.self)
        Self.counted(floating: Double.self)
        Self.counted(floating: Float.self)
        #if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
            Self.counted(floating: Float16.self)
        #endif
    }

    @Test
    func `every key keeps its law`() throws {
        for name in ["", "a", "é\n\"", "e\u{301}"] { #expect(try Laws.names(name, by: JSON.String())) }
        #expect(try Laws.names(3, by: JSON.Count()))
        #expect(try Laws.names(2, by: JSON.Choice([1, 2])))
        #expect(try Laws.names("a", by: Word(upstream: JSON.String(), forward: { text in text }, backward: { text in text })))
    }

    @Test
    func `every coded value keeps its law`() throws {
        #expect(try Laws.restores(true))
        #expect(try Laws.restores("a\n"))
        #expect(try Laws.restores(Int.max))
        #expect(try Laws.restores(0.1))
        #expect(try Laws.restores(3 as Cardinal))
        #expect(try Laws.restores(["a": [1, 2], "b": []]))
        #expect(try Laws.restores(["a", nil]))
        #expect(try Laws.restores([1, 2] as Set))
        #expect(try Laws.restores([1, 2] as ContiguousArray))
        #expect(try Laws.restores(1..<2))
        #expect(try Laws.restores(["a": [1, nil]] as JSON))
        #expect(try Laws.restores(Pair(first: 1, second: 2)))
    }

    @Test
    func `a treed value that writes all it holds keeps its law`() throws {
        #expect(try Laws.trees(Pair(first: 1, second: 2)))
        #expect(try !Laws.trees(Half(first: 1, second: 2)))
    }

    @Test
    func `a coder whose tree is not its text breaks the laws`() throws {
        #expect(try !Laws.writes("a", alikeInTextAndTreeBy: Uneven()))
        #expect(!Laws.reads(1, alikeInTextAndTreeBy: Uneven()))
        #expect(try !Laws.restores("a", by: Uneven()))
        #expect(try !Laws.describes("a", inTheShapeOf: Uneven()))
    }

    @Test
    func `a coder that writes another value breaks restores and names`() throws {
        #expect(try !Laws.restores(Shouted(text: "a")))
        #expect(try !Laws.names(Shouted(text: "a"), by: Shouted.coder))
    }

    @Test
    func `a number that is written rounded breaks its law`() {
        #expect(Laws.counts(Rounded(amount: 2)))
        #expect(!Laws.counts(Rounded(amount: 1.5)))
    }
}
