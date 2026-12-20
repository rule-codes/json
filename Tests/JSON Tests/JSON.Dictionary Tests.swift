import Testing

@testable import JSON

enum `JSON.Dictionary Tests` {}

extension `JSON.Dictionary Tests` {
    enum Fruit: Swift::String, Hashable, JSON.Coded {
        case apple
        case pear
    }

    @Suite
    struct Test {

        @Test
        func `a dictionary keyed by a type written as a string round-trips, its keys ordered`() throws {
            let prices: [Fruit: Int] = [.pear: 2, .apple: 1]
            var text: [UInt8] = []
            try [Fruit: Int].coder.serialize(prices, into: &text)
            #expect(Swift::String(decoding: text, as: UTF8.self) == #"{"apple":1,"pear":2}"#)
            #expect(try [Fruit: Int].coder.parse(#"{"pear":2,"apple":1}"#) == prices)
        }

        @Test
        func `a key its type refuses fails the read`() {
            #expect(throws: JSON.Error.self) { try [Fruit: Int].coder.parse(#"{"plum":3}"#) }
        }

        @Test
        func `a key not written as a string is refused on writing`() {
            var text: [UInt8] = []
            #expect(throws: JSON.Error.self) { try [Int: Int].coder.serialize([1: 2], into: &text) }
        }
    }
}
