import Coder
import Either
import IETF_RFC_8259
import JSON
import Testing

#if Macros
    import Coder_Macros
    import JSON_Macros
#endif

private struct Broken: JSON.Coding {
    typealias Input = JSON.Span.Stream
    typealias Output = Bool
    typealias Buffer = [Byte]
    typealias Failure = JSON.Error

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Bool { try JSON.Bool().parse(&input) }

    func serialize(_ output: borrowing Bool, into buffer: inout [Byte]) throws(JSON.Error) {
        buffer.append(ASCII.Code.rightBracket.byte)
    }
}

@Suite struct `JSON.Error Tests` {

    static func syntax(_ message: String, line: UInt = 1, column: UInt) -> JSON.Error {
        .invalidSyntax(message: message, location: Text.Location(line: .init(line), column: .init(column)))
    }

    static func error(_ text: String, _ body: (inout JSON.Span.Stream) throws(JSON.Error) -> Void) -> JSON.Error? {
        let bytes = [Byte](utf8: text)
        let span = bytes.span
        var stream = JSON.Span.Stream(span)
        do throws(JSON.Error) {
            try body(&stream)
            return nil
        } catch {
            return error
        }
    }

    @Test func `a Swift value is made only from a JSON value that states it`() {
        #expect(Bool("x" as JSON) == nil)
        #expect(Double("1" as JSON) == nil)
        #expect(Int("1" as JSON) == nil)
        #expect(Int(1.5 as JSON) == nil)
        #expect(Int64(1.5 as JSON) == nil)
        #expect(Int(JSON.number(UInt64.max)) == nil)
        #expect(Int(JSON.number(Int64.min)) == Int(exactly: Int64.min))
    }

    @Test func `a text that is JSON but no number has no value`() {
        #expect(Coder.Text<Int64>(text: "true").value == nil)
        #expect(Coder.Text<Int64>(text: "12").value == 12)
    }

    @Test(arguments: ["", "  "])
    func `a scalar is not read from an empty text`(_ text: String) {
        let end = "end of input"
        #expect(throws: JSON.Error.typeMismatch(expected: "bool", got: end)) { try JSON.Bool().parse(text) }
        #expect(throws: JSON.Error.typeMismatch(expected: "string", got: end)) { try JSON.String().parse(text) }
        #expect(throws: JSON.Error.typeMismatch(expected: "a count", got: end)) { try JSON.Count().parse(text) }
        #expect(throws: JSON.Error.typeMismatch(expected: "int32", got: end)) { try JSON.Number<Int32>().parse(text) }
        #expect(throws: JSON.Error.typeMismatch(expected: "uint64", got: end)) { try JSON.Number<UInt64>().parse(text) }
        #expect(throws: JSON.Error.typeMismatch(expected: "double", got: end)) { try JSON.Number<Double>().parse(text) }
    }

    @Test func `a scalar of another kind is refused, and both kinds are named`() {
        let null = IETF.RFC.`8259`.Token.Kind.null.description
        #expect(throws: JSON.Error.typeMismatch(expected: "bool", got: null)) { try JSON.Bool().parse("null") }
        #expect(throws: JSON.Error.typeMismatch(expected: "string", got: null)) { try JSON.String().parse("null") }
        #expect(throws: JSON.Error.typeMismatch(expected: "a count", got: null)) { try JSON.Count().parse("null") }
        #expect(throws: JSON.Error.typeMismatch(expected: "int64", got: null)) { try JSON.Number<Int64>().parse("null") }
        #expect(throws: JSON.Error.typeMismatch(expected: "uint32", got: null)) { try JSON.Number<UInt32>().parse("null") }
        #expect(throws: JSON.Error.typeMismatch(expected: "double", got: null)) { try JSON.Number<Double>().parse("null") }
    }

    @Test func `a whole value of another kind is refused by its name`() {
        let named: [(JSON, String)] = [
            (nil, "null"), (true, "bool"), (1, "number"), ([], "array"), ([:], "object"),
        ]
        for (json, name) in named {
            #expect(throws: JSON.Error.typeMismatch(expected: "string", got: name)) { try JSON.String().parse(json: json) }
        }
    }

    @Test func `a kept change is refused on writing, for only an absent member states it`() {
        var text: [Byte] = []
        #expect(throws: JSON.Error.typeMismatch(expected: "a value or null", got: "a kept value, which only an absent member states")) {
            try JSON.Change<String>.coder.serialize(.kept, into: &text)
        }
        #expect(text.isEmpty)
    }

    @Test func `a coding that writes no JSON has no JSON value`() {
        #expect(throws: Self.syntax("Unexpected token", column: 1)) { try Broken().json(true) }
    }

    @Test func `the value coder refuses to write deeper than it states`() {
        var value: IETF.RFC.`8259`.Value = .null
        for _ in 0..<600 { value = .array(IETF.RFC.`8259`.Array([value])) }
        var text: [Byte] = []
        do throws(JSON.Coder.Failure) {
            try JSON.Coder().serialize(value, into: &text)
            Issue.record("600 arrays inside each other were written")
        } catch {
            #expect(error == .right(.depthExceeded(maxDepth: 512)))
        }
    }

    @Test func `nesting is read up to the stated depth and refused one past it`() throws {
        #expect(try JSON.parse.prepared(depth: 2).parse("[[1]]") == [[1]])
        #expect(try JSON.parse.prepared(depth: 2).parse(#"{"a":{"b":1}}"#) == ["a": ["b": 1]])
        #expect(throws: JSON.Error.depthExceeded(limit: 1)) { try JSON.parse.prepared(depth: 1).parse("[[1]]") }
        #expect(throws: JSON.Error.depthExceeded(limit: 1)) { try JSON.parse.prepared(depth: 1).parse(#"{"a":{"b":1}}"#) }
        #expect(try JSON.parse.prepared(depth: 2).parse(#"[[],{},[1],{"a":1}]"#) == [[], [:], [1], ["a": 1]])
    }

    @Test(arguments: [
        ("", JSON.Error.emptyInput),
        ("[1 2]", syntax("Unexpected token", column: 4)),
        ("[1", syntax("Unexpected end of input", column: 3)),
        ("[", syntax("Unexpected end of input", column: 2)),
        (#"{"a":1 "b":2}"#, syntax("Unexpected token", column: 8)),
        (#"{"a":1"#, syntax("Unexpected end of input", column: 7)),
        ("{", syntax("Unexpected end of input", column: 2)),
        ("{1:2}", syntax("Unexpected token", column: 2)),
        (#"{"a" 1}"#, syntax("Unexpected token", column: 6)),
        (#"{"a""#, syntax("Unexpected end of input", column: 5)),
        ("nul", syntax("Unexpected end of input", column: 4)),
        ("nulk", syntax("Unexpected token", column: 1)),
        ("\n x", syntax("Unexpected token", line: 2, column: 2)),
        ("1 2", syntax("Trailing content after JSON value", column: 3)),
        ("-", syntax("Invalid number: missing digits in integer part", column: 1)),
        ("01", syntax("Invalid number: leading zeros not permitted", column: 1)),
        ("1.", syntax("Invalid number: missing digits in fraction", column: 1)),
        ("1e+", syntax("Invalid number: missing digits in exponent", column: 1)),
        ("1e999", syntax("Invalid number: number overflow", column: 1)),
        ("\"\u{1}\"", syntax("Invalid string: unescaped control character 0x1", column: 2)),
        ("\"a", syntax("Invalid string: unterminated string", column: 1)),
    ])
    func `a text that is no JSON is refused with its reason and its place, by every entrance`(text: String, refusal: JSON.Error) {
        let bytes = [Byte](utf8: text)
        let parse = JSON.parse
        #expect(throws: refusal) { try JSON.parse(text) }
        #expect(throws: refusal) { try parse(text) }
        #expect(throws: refusal) { try parse(bytes) }
        #expect(throws: refusal) { try JSON.parse.prepared(depth: 512).parse(text) }
        #expect(throws: refusal) { try JSON.parse.prepared(depth: 512).parse(bytes) }
    }

    @Test func `a whole number too large for a double is refused`() {
        let digits = String(repeating: "9", count: 400)
        #expect(throws: Self.syntax("Invalid number: number overflow", column: 1)) { try JSON.parse(digits) }
    }

    @Test func `a string that is not UTF-8 is refused where it goes wrong`() {
        let bytes = [Byte](bitPatterns: [0x22, 0x61, 0xFF, 0x22])
        let parse = JSON.parse
        #expect(throws: Self.syntax("Invalid UTF-8 sequence", column: 3)) { try parse(bytes) }
        do throws(JSON.Error.Located) {
            _ = try JSON.parse.located().parse(bytes)
            Issue.record("an octet that is no UTF-8 was read")
        } catch {
            #expect(error.offset == Text.Position(2))
        }
    }

    @Test(arguments: [("[01]", 1), (#"["\x"]"#, 4), ("[1,\"a", 3)] as [(String, UInt)])
    func `a located refusal of a number or a string names its byte`(text: String, offset: UInt) {
        do throws(JSON.Error.Located) {
            _ = try JSON.parse.located().parse(text)
            Issue.record("\(text) was read")
        } catch {
            #expect(error.offset == Text.Position(offset))
        }
    }

    @Test func `each error states itself in words`() {
        #expect(JSON.Error.emptyInput.description == "Empty input")
        #expect(JSON.Error.unknown.description == "Unknown JSON error")
        #expect(JSON.Error.missingKey("a").description == "Missing required key: 'a'")
        #expect(JSON.Error.depthExceeded(limit: 3).description == "Nesting depth exceeded limit of 3")
        #expect(JSON.Error.typeMismatch(expected: "a", got: "b").description == "Type mismatch: expected a, got b")
        #expect(Self.syntax("x", column: 2).description == "JSON syntax error at 1:2: x")
        let place = IETF.RFC.`8259`.Position(offset: 4, location: Text.Location(line: 1, column: 5))
        #expect(JSON.Error(.unknown, under: nil, at: place).description == "at byte 4: Unknown JSON error")
        let inner = JSON.Error(.unknown, under: .member("c"), at: place)
        let outer = JSON.Error(JSON.Error(inner, under: .index(2), at: place), under: .member("a"), at: place)
        #expect(outer.description == "at a[2].c, byte 4: Unknown JSON error")
        #expect(outer.cause == .unknown)
    }

    @Test func `a stream refuses a token, a string and a number that are none`() {
        let refusal = Self.syntax("Unexpected token", column: 1)
        #expect(Self.error("x") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in _ = try stream.next() } == refusal)
        #expect(Self.error("x") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in _ = try stream.string() } == refusal)
        #expect(Self.error("x") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in try stream.skip() } == refusal)
        #expect(
            Self.error("x") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in _ = try stream.number() }
                == Self.syntax("Invalid number: missing digits in integer part", column: 1)
        )
    }

    @Test func `a value read from a stream leaves the rest unread`() {
        var value: Int?
        let refusal = Self.error("7,") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in
            value = try Int.deserialize(events: &stream)
            try stream.expect(.comma)
        }
        #expect(value == 7)
        #expect(refusal == nil)
    }

    @Test func `text after the value is refused by the event reader too`() {
        let refusal = Self.syntax("Trailing content after JSON value", column: 3)
        #expect(throws: refusal) { try JSON.Number<Int>().parse("1 2") }
        #expect(throws: refusal) { try Int.from(eventDecodingJsonBytes: [Byte](utf8: "1 2")) }
        #expect(throws: refusal) { try Int.from(eventDecodingJsonBytes: [Byte](utf8: "2 1").reversed()) }
    }

    @Test func `a stream that expects a token names it and what stands there`() {
        #expect(
            Self.error("") { (stream: inout JSON.Span.Stream) throws(JSON.Error) in try stream.expect(.colon) }
                == Self.syntax("expected \(JSON.Span.Stream.Token.colon.description), got end of input", column: 1)
        )
        #expect(throws: JSON.Error.typeMismatch(expected: "array", got: JSON.Span.Stream.Token.objectStart.description)) {
            try JSON.Array(JSON.Bool()).parse("{}")
        }
        #expect(throws: JSON.Error.typeMismatch(expected: "object", got: JSON.Span.Stream.Token.arrayStart.description)) {
            try JSON.Dictionary(JSON.Bool()).parse("[]")
        }
    }

    @Test func `a value that is no list and no object has no elements and no members`() {
        let text: JSON = "x"
        let list: JSON = [1, 2]
        let object: JSON = ["a": 1]
        #expect(text.array == nil && text.dictionary == nil && text.object == nil)
        #expect(text["a"] == .null && text[0] == .null)
        #expect(list["a"] == .null && object[0] == .null)
        #expect(list.count == 2 && object.count == 1)
        #expect(object.isEmpty == false && ([:] as JSON).isEmpty == true)
        #expect(String(list as JSON?) == nil)
    }

    @Test func `space may stand around every token`() throws {
        let text = "\t{ \"a\" : [ ] , \"b\" : { } , \"c\" : [ 1 , [ 2 ] ] , \"d\" : { \"e\" : null , \"f\" : 1 } }\r\n"
        let value: JSON = ["a": [], "b": [:], "c": [1, [2]], "d": ["e": nil, "f": 1]]
        #expect(try JSON.parse(text) == value)
        #expect(try JSON.coder.parse(text) == value)
    }

    @Test func `the dictionary reader refuses what stands in the place of a comma`() {
        #expect(throws: Self.syntax("expected ',' or '}' in an object", column: 11)) {
            try JSON.Dictionary(JSON.Bool()).parse(#"{"a":true:"b"}"#)
        }
    }

    @Test func `a value its coder refuses throws wherever its JSON is asked for`() throws {
        let nan = JSON.Error.typeMismatch(expected: "a finite number", got: "nan")
        #expect(throws: nan) { try Double.coder.json(.nan) }
        #expect(throws: nan) { try Double.serialize(.nan) }
        #expect(throws: nan) { try Double.nan.json }
        #expect(throws: nan) { try Coder.Text(Double.nan) }
        #expect(throws: JSON.Error.typeMismatch(expected: "a value or null", got: "a kept value, which only an absent member states")) {
            try JSON.Change<String>.kept.json
        }
        #expect(try Double.greatestFiniteMagnitude.json.isNumber)
        #expect(try Coder.Text(1.5).text == "1.5")
    }
}

#if Macros
    extension `JSON.Error Tests` {
        struct Hours: JSON.Coded, Equatable, Sendable {
            var opens: Int
            var closes: Int

            static var coder: Map<[Int], Self, JSON.Error>.Coder<JSON.Array<JSON.Number<Int>>> {
                Map.Coder(
                    upstream: JSON.Array(JSON.Number<Int>()),
                    forward: { (ends: consuming [Int]) throws(JSON.Error) in
                        guard ends.count == 2 else { throw .invalid(reason: "hours have two ends") }
                        guard ends[0] < ends[1] else { throw .invalid(reason: "a shop closes after it opens") }
                        return Self(opens: ends[0], closes: ends[1])
                    },
                    backward: { (hours: borrowing Self) throws(JSON.Error) in [hours.opens, hours.closes] }
                )
            }
        }

        @Coded
        struct Day: Equatable, Sendable {
            var name: String
            var hours: Hours
        }

        @Coded
        struct Shop: Equatable, Sendable {
            var days: [Day]
        }

        static let text = #"{"days":[{"name":"Monday","hours":[9,17]},{"name":"Friday","hours":[17,9]}]}"#

        static let path = JSON.Path([.member("days"), .index(1), .member("hours")])

        static let reason = JSON.Error.invalid(reason: "a shop closes after it opens")

        static func refusal(_ body: () throws(JSON.Error) -> Shop) -> JSON.Error? {
            do throws(JSON.Error) {
                _ = try body()
                return nil
            } catch {
                return error
            }
        }

        @Test
        func `a value its coder refuses states the reason, the whole path and the byte where its text ends`() throws {
            let refusal = try #require(Self.refusal { () throws(JSON.Error) in try Shop.coder.parse(Self.text) })
            guard case .at(let path, let position, let error) = refusal else {
                Issue.record("the refusal \(refusal) has no place")
                return
            }
            let value = try #require(Self.text.firstRange(of: "[17,9]"))
            let end = Self.text.utf8.distance(from: Self.text.startIndex, to: value.upperBound)
            #expect(error == Self.reason)
            #expect(path == Self.path)
            #expect(position.map { "\($0.offset)" } == "\(end)")
            #expect(refusal.cause == Self.reason)
            #expect(refusal.description == "at days[1].hours, byte \(end): Invalid value: a shop closes after it opens")
        }

        @Test
        func `a value its coder refuses in a tree states the reason and the whole path`() throws {
            let tree = try JSON.parse(Self.text)
            let refusal = Self.refusal { () throws(JSON.Error) in try Shop(json: tree) }
            #expect(refusal == .at(Self.path, position: nil, Self.reason))
        }
    }
#endif
