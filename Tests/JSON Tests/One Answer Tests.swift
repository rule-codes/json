import Coder
import JSON
import JSON_Standard_Library_Integration
import Testing

@Suite
struct `One Answer Tests` {

    private static func answer<Value, Failure: Swift.Error>(_ read: () throws(Failure) -> Value) -> Value? {
        do throws(Failure) { return try read() } catch { return nil }
    }

    private static func answers<Value: JSON.Numeric & JSON.Coded & Decodable>(_ type: Value.Type, _ text: String) -> [Value?] {
        [
            answer { () throws(JSON.Error) in try Value(jsonString: text) },
            answer { () throws(JSON.Error) in try JSON.Number<Value>().parse(json: JSON.parse(text)) },
            answer { () throws(DecodingError) in try JSON.decode(type, from: [Byte](utf8: text)) },
            answer { () throws(any Swift.Error) in try JSON.parse(text).decode(type) },
        ]
    }

    @Test(
        arguments: [
            ("0", 0, 0), ("-0", 0, -0.0), ("-0.0", 0, -0.0), ("-0e5", 0, -0.0), ("0e400", 0, 0),
            ("1.0", 1, 1), ("1e2", 100, 100), ("1E+2", 100, 100), ("-1.50e1", -15, -15), ("10e-1", 1, 1), ("100e-3", nil, 0.1),
            ("0.00123e5", 123, 123), ("1.5", nil, 1.5), ("-1.5", nil, -1.5),
            ("9007199254740993", 9_007_199_254_740_993, 9_007_199_254_740_992),
            ("9007199254740993.0", 9_007_199_254_740_993, 9_007_199_254_740_992),
            ("9223372036854775807.0", .max, 9_223_372_036_854_775_808), ("9223372036854775808.0", nil, 9_223_372_036_854_775_808),
            ("-9.223372036854775808e18", .min, -9_223_372_036_854_775_808),
            ("9007199254740992.5", nil, 9_007_199_254_740_992), ("1.0000000000000000000000001", nil, 1),
            ("1e-400", nil, 0), ("-1e-400", nil, -0.0), ("1E400", nil, nil), ("-1e400", nil, nil),
            ("1e99999999999999999999", nil, nil), ("1e-99999999999999999999", nil, 0),
        ] as [(String, Int?, Double?)]
    )
    func `every reader gives one answer for a number`(_ text: String, _ integer: Int?, _ double: Double?) throws {
        #expect(Self.answers(Int.self, text) == Array(repeating: integer, count: 4))
        #expect(Self.answers(Double.self, text).map(\.?.bitPattern) == Array(repeating: double?.bitPattern, count: 4))
        let tree = Self.answer { () throws(JSON.Error) in try JSON.parse(text) }
        #expect(tree.flatMap { Int($0) } == integer)
        #expect(tree.flatMap { Int64($0) } == integer.map { Int64($0) })
        #expect(tree.flatMap { Double($0) }?.bitPattern == double?.bitPattern)
    }

    @Test(
        arguments: [
            ("18446744073709551615.0", .max, nil, 18_446_744_073_709_551_615), ("255e0", 255, 255, 255), ("2.56e2", 256, nil, 256),
            ("-1.0", nil, nil, -1), ("-0", 0, 0, 0), ("170141183460469231731687303715884105727", nil, nil, .max),
            ("1.70141183460469231731687303715884105727e38", nil, nil, .max), ("170141183460469231731687303715884105728", nil, nil, nil),
            ("-1701411834604692317316873037158841057280e-1", nil, nil, .min),
        ] as [(String, UInt64?, UInt8?, Int128?)]
    )
    func `every reader gives one answer at the edge of a width`(_ text: String, _ long: UInt64?, _ short: UInt8?, _ wide: Int128?) {
        #expect(Self.answers(UInt64.self, text) == Array(repeating: long, count: 4))
        #expect(Self.answers(UInt8.self, text) == Array(repeating: short, count: 4))
        #expect(Self.answers(Int128.self, text) == Array(repeating: wide, count: 4))
    }

    @Test(
        arguments: [
            ("-0", -0.0), ("0.1", 0.1), ("1e39", nil), ("1e-60", 0),
            ("1.00000005960464477540", 1.0000001),
        ] as [(String, Float?)]
    )
    func `every reader gives one answer for a Float`(_ text: String, _ float: Float?) throws {
        #expect(Self.answers(Float.self, text).map(\.?.bitPattern) == Array(repeating: float?.bitPattern, count: 4))
        #expect(Float(try JSON.parse(text))?.bitPattern == float?.bitPattern)
    }

    private struct Record: Decodable, Equatable {
        let a: Int?
    }

    @Test(
        arguments: [
            (#"{"a":1,"a":2}"#, 2), (#"{"a":1,"b":3,"a":2,"b":4}"#, 2), (#"{"a":1,"\u0061":2}"#, 2),
            (#"{"a":null,"a":2}"#, 2), (#"{"a":1,"a":null}"#, nil), (#"{"a":3,"a":2,"a":1}"#, 1),
        ] as [(String, Int?)]
    )
    func `every reader takes the last value of a repeated name`(_ text: String, _ last: Int?) throws {
        let object = JSON.Object(JSON.Member("a", Int?.coder))
        let tree = try JSON.parse(text)
        let bytes = [Byte](utf8: text)
        let span = bytes.span
        var stream = JSON.Span.Stream(span)
        #expect(try object.parse(&stream) == last)
        #expect(try object.parse(json: tree) == last)
        #expect(try [String: Int?](jsonString: text)["a"] == .some(last))
        #expect(Int(tree["a"]) == last)
        #expect(tree.dictionary?["a"].flatMap { Int($0) } == last)
        #expect(try JSON.decode(Record.self, from: bytes) == Record(a: last))
        #expect(try tree.decode(Record.self) == Record(a: last))
    }

    @Test
    func `a coder reads each value as it comes, and refuses an earlier one that does not fit`() throws {
        let text = #"{"a":"x","a":2}"#
        #expect(throws: JSON.Error.self) { try [String: Int](jsonString: text) }
        #expect(try Int(JSON.parse(text)["a"]) == 2)
        #expect(try JSON.decode(Record.self, from: [Byte](utf8: text)) == Record(a: 2))
    }
}
