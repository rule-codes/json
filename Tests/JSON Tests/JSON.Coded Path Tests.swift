import Byte
import Coder
import IETF_RFC_8259
import JSON
import Testing

private struct Halves: JSON.Coding {
    typealias Input = JSON.Span.Stream
    typealias Output = Int
    typealias Buffer = [Byte]
    typealias Failure = JSON.Error

    static let refusal = JSON.Error.typeMismatch(expected: "an even number", got: "an odd one")

    func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Int { try JSON.Number<Int>().parse(&input) }

    func serialize(_ output: borrowing Int, into buffer: inout [Byte]) throws(JSON.Error) {
        guard output.isMultiple(of: 2) else { throw Self.refusal }
        try JSON.Number<Int>().serialize(output, into: &buffer)
    }

    func json(_ output: borrowing Int) throws(JSON.Error) -> JSON {
        guard output.isMultiple(of: 2) else { throw Self.refusal }
        return try JSON.Number<Int>().json(output)
    }
}

private struct Order: JSON.Coded, Equatable {
    var lines: [Swift::String: [Int]]

    static var coder: Map<[Swift::String: [Int]], Self, JSON.Error>.Coder<JSON.Object<JSON.Dictionary<JSON.String, JSON.Array<JSON.Number<Int>>>>> {
        Map.Coder(
            upstream: JSON.Object(JSON.Member("lines", JSON.Dictionary(JSON.Array(JSON.Number<Int>())))),
            forward: { (lines: consuming [Swift::String: [Int]]) throws(JSON.Error) in Self(lines: lines) },
            backward: { (order: borrowing Self) throws(JSON.Error) in order.lines }
        )
    }
}

@Suite struct `JSON.Coded Path Tests` {

    typealias Place = (path: JSON.Path, offset: Swift::String?)

    static func place(_ body: () throws(JSON.Error) -> Void) -> Place? {
        do throws(JSON.Error) {
            try body()
            return nil
        } catch {
            guard case .at(let path, let position, _) = error else { return nil }
            return (path, position.map { "\($0.offset)" })
        }
    }

    static let text = #"{ "other" : 0,   "lines" : { "a" : [ 1 ], "b" : [ 2, "x" ] } }"#

    @Test func `a typed value read from text names the path and the byte of the text it was given`() throws {
        let bytes = [Byte](utf8: Self.text)
        let start = try #require(bytes.firstIndex(of: Byte(0x78)))
        let scattered = [Byte](bytes.reversed()).reversed()
        let places = [
            Self.place { () throws(JSON.Error) in _ = try Order(jsonString: Self.text) },
            Self.place { () throws(JSON.Error) in _ = try Order(jsonBytes: bytes) },
            Self.place { () throws(JSON.Error) in _ = try Order(jsonBytes: scattered) },
            Self.place { () throws(JSON.Error) in _ = try Order.from(eventDecodingJsonBytes: bytes) },
            Self.place { () throws(JSON.Error) in _ = try Order.coder.parse(Self.text) },
        ]
        for found in places {
            let place = try #require(found)
            #expect(place.path == JSON.Path([.member("lines"), .member("b"), .index(1)]))
            #expect(place.offset == "\(start - 1)")
        }
    }

    @Test func `a value is read from text and from bytes that do not lie together`() throws {
        let text = #"{"lines":{"a":[1]}}"#
        let bytes = [Byte](utf8: text)
        let scattered = [Byte](bytes.reversed()).reversed()
        #expect(try Order(jsonString: text) == Order(lines: ["a": [1]]))
        #expect(try Order(jsonBytes: bytes) == Order(lines: ["a": [1]]))
        #expect(try Order(jsonBytes: scattered) == Order(lines: ["a": [1]]))
    }

    @Test func `a value refused in a tree names its path and no byte, for a tree has none`() throws {
        let tree = try JSON.parse(Self.text)
        let place = try #require(Self.place { () throws(JSON.Error) in _ = try Order(json: tree) })
        #expect(place.path == JSON.Path([.member("lines"), .member("b"), .index(1)]))
        #expect(place.offset == nil)
    }

    private static func agrees<Value: JSON.Coding>(_ coder: Value, _ text: Swift::String, _ equal: (Value.Output, Value.Output) -> Bool) throws {
        #expect(equal(try coder.parse(text), try coder.parse(json: try JSON.parse(text))))
    }

    @Test func `a tree is read as its text is`() throws {
        let number = JSON.Number<Int>()
        try Self.agrees(JSON.Array(number), "[1,2,1]", ==)
        try Self.agrees(JSON.Array(number), "[]", ==)
        try Self.agrees(JSON.Contiguous(number), "[1,2,1]", ==)
        try Self.agrees(JSON.Set(number), "[1,2,1]", ==)
        try Self.agrees(JSON.Dictionary(number), #"{"a":1,"b":2,"a":3}"#, ==)
        try Self.agrees(JSON.Pairs(number), #"{"a":1,"b":2,"a":3}"#) { left, right in left.elementsEqual(right, by: ==) }
        let object = JSON.Object(JSON.Member("a", number), JSON.Member("b", JSON.Optional(JSON.Array(number)), absent: .some(nil)))
        try Self.agrees(object, #"{"a":1,"c":[{}],"b":[4],"a":3}"#, ==)
        try Self.agrees(object, #"{"a":1}"#, ==)
    }

    @Test(arguments: [#"{"b":1}"#, "{}", "[]", "1", #"{"a":"x"}"#])
    func `a tree that is no such object is refused for the reason its text is`(text: Swift::String) throws {
        let coder = JSON.Object(JSON.Member("a", JSON.Number<Int>()), JSON.Member("b", JSON.Number<Int>(), absent: 0))
        let tree = try JSON.parse(text)
        #expect(throws: JSON.Error.self) { try coder.parse(text) }
        #expect(throws: JSON.Error.self) { try coder.parse(json: tree) }
        #expect(throws: JSON.Error.self) { try JSON.Array(JSON.Number<Int>()).parse(json: ["a": 1]) }
        #expect(throws: JSON.Error.self) { try JSON.Dictionary(JSON.Number<Int>()).parse(json: [1]) }
        #expect(throws: JSON.Error.self) { try JSON.Pairs(JSON.Number<Int>()).parse(json: [1]) }
    }

    @Test func `a tree without a required member names that member`() throws {
        let coder = JSON.Object(JSON.Member("a", JSON.Number<Int>()))
        #expect(throws: JSON.Error.at(JSON.Path(), position: nil, .missingKey("a"))) { try coder.parse(json: [:]) }
    }

    @Test func `a dictionary and a list of pairs name the key they refuse, or whose value they refuse`() throws {
        let value = try #require(Self.place { () throws(JSON.Error) in _ = try JSON.Dictionary(JSON.Bool()).parse(#"{"a":true,"b":1}"#) })
        #expect(value.path == JSON.Path([.member("b")]) && value.offset == "14")
        let key = try #require(Self.place { () throws(JSON.Error) in _ = try [Int8: Bool].coder.parse(#"{"x":true}"#) })
        #expect(key.path == JSON.Path([.member("x")]))
        let pair = try #require(Self.place { () throws(JSON.Error) in _ = try JSON.Pairs(JSON.Bool()).parse(#"{"a":true,"b":1}"#) })
        #expect(pair.path == JSON.Path([.member("b")]) && pair.offset == "14")
    }

    private static func refuses<Value: JSON.Coding>(_ coder: Value, _ output: Value.Output, at path: JSON.Path) {
        var buffer: [Byte] = []
        let refusal = JSON.Error.at(path, position: nil, Halves.refusal)
        #expect(throws: refusal) { try coder.serialize(output, into: &buffer) }
        #expect(throws: refusal) { try coder.json(output) }
    }

    @Test func `an error on writing names its path, as text and as a tree`() {
        Self.refuses(JSON.Array(Halves()), [2, 3], at: JSON.Path([.index(1)]))
        Self.refuses(JSON.Contiguous(Halves()), [2, 3], at: JSON.Path([.index(1)]))
        Self.refuses(JSON.Inline<2, Halves>(Halves()), [2, 3], at: JSON.Path([.index(1)]))
        Self.refuses(JSON.Range(Halves()), 2..<3, at: JSON.Path([.index(1)]))
        Self.refuses(JSON.Dictionary(Halves()), ["a": 2, "b": 3], at: JSON.Path([.member("b")]))
        Self.refuses(JSON.Pairs(Halves()), [("a", 2), ("b", 3)], at: JSON.Path([.member("b")]))
        Self.refuses(
            JSON.Object(JSON.Member("a", Halves()), JSON.Member("b", JSON.Array(JSON.Dictionary(Halves())))),
            (2, [["c": 2], ["d": 3]]),
            at: JSON.Path([.member("b"), .index(1), .member("d")])
        )
    }

    @Test func `the rest of a record names the member it cannot write`() {
        var buffer: [Byte] = []
        var separator = ASCII.Code.leftBrace.byte
        var members: [(Swift::String, JSON)] = []
        let refusal = JSON.Error.at(JSON.Path([.member("b")]), position: nil, Halves.refusal)
        let rest = JSON.Rest(Halves())
        #expect(throws: refusal) { try rest.write(["a": 2, "b": 3], into: &buffer, separator: &separator, except: []) }
        #expect(throws: refusal) { try rest.write(["a": 2, "b": 3], into: &members, except: []) }
    }

    @Test func `an error without a byte states its path alone`() {
        #expect("\(JSON.Error(.unknown, under: .member("a")))" == "at a: Unknown JSON error")
        #expect("\(JSON.Error(.unknown, under: nil))" == "Unknown JSON error")
    }
}
