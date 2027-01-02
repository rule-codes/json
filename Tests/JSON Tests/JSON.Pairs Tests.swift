import Byte
import JSON
import Testing

@Suite
struct `JSON.Pairs Tests` {

    private static let coder = JSON.Pairs(key: Int.coder, value: Swift::String.coder)

    private static func text(_ pairs: [(Int, Swift::String)]) throws(JSON.Error) -> Swift::String {
        var text: [Byte] = []
        try coder.serialize(pairs, into: &text)
        return Swift::String(decoding: text, as: UTF8.self)
    }

    private static func equal(_ left: [(Int, Swift::String)], _ right: [(Int, Swift::String)]) -> Swift::Bool {
        left.elementsEqual(right) { $0 == $1 }
    }

    @Test
    func `pairs are written as an object in their order and read back in the order of the text`() throws {
        let pairs = [(3, "c"), (1, "a"), (2, "b")]
        #expect(try Self.text(pairs) == #"{"3":"c","1":"a","2":"b"}"#)
        #expect(Self.equal(try Self.coder.parse(#"{ "3" : "c", "1" : "a", "2" : "b" }"#), pairs))
    }

    @Test
    func `no pairs are an empty object`() throws {
        #expect(try Self.text([]) == "{}")
        #expect(try Self.coder.parse("{}").isEmpty)
    }

    @Test
    func `every member of a repeated name is kept, the last holding the name's value`() throws {
        let text = #"{"1":"a","2":"b","1":"c"}"#
        let pairs = [(1, "a"), (2, "b"), (1, "c")]
        #expect(Self.equal(try Self.coder.parse(text), pairs))
        #expect(try Self.text(pairs) == text)
        #expect(try [Int: Swift::String].coder.parse(text) == [1: "c", 2: "b"])
        let tree = try JSON.parse(text)
        #expect(Swift::String(tree["1"]) == "c")
        #expect(Self.equal(try Self.coder.parse(json: tree), pairs))
    }

    @Test
    func `the tree of pairs keeps their order`() throws {
        let pairs = [(2, "b"), (1, "a")]
        #expect(Self.equal(try Self.coder.parse(json: Self.coder.json(pairs)), pairs))
    }

    @Test
    func `the shape of pairs is that of an object with one kind of value`() {
        #expect(Self.coder.shape == .dictionary(.string))
    }

    @Test(arguments: [#"[1]"#, #"{"one":"a"}"#, #"{"1":2}"#, #"{"1":"a","#, #"{"1":"a",}"#])
    func `a text that is no object of such pairs is refused`(text: Swift::String) {
        #expect(throws: JSON.Error.self) { try Self.coder.parse(text) }
    }
}
