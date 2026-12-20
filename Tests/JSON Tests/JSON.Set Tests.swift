import Testing

@testable import JSON

enum `JSON.Set Tests` {}

extension `JSON.Set Tests` {
    @Suite
    struct Test {

        @Test
        func `a set is written as an array ordered by the text of its elements`() throws {
            let set: Swift::Set<Swift::String> = ["pear", "apple", "fig"]
            var text: [UInt8] = []
            try Swift::Set<Swift::String>.coder.serialize(set, into: &text)
            #expect(Swift::String(decoding: text, as: UTF8.self) == #"["apple","fig","pear"]"#)
        }

        @Test
        func `a set reads an array and keeps one of each element`() throws {
            let set = try Swift::Set<Int>.coder.parse("[3,1,3,2]")
            #expect(set == [1, 2, 3])
        }

        @Test
        func `a set states the shape of an array`() {
            #expect(Swift::Set<Int>.shape == .array(Int.shape))
        }
    }
}
