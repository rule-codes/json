import Coder
import Testing

@testable import JSON

enum `JSON.Dictionary Tests` {}

extension `JSON.Dictionary Tests` {
    enum Fruit: Swift::String, Hashable, JSON.Coded {
        case apple
        case pear
    }

    enum Rank: Int, Hashable, JSON.Coded {
        case first = 1
        case second = 2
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
        func `an integer key is written as its text and read back`() throws {
            let value: [Int8: Int] = [.min: 1, .max: 2]
            var text: [UInt8] = []
            try [Int8: Int].coder.serialize(value, into: &text)
            #expect(Swift::String(decoding: text, as: UTF8.self) == #"{"-128":1,"127":2}"#)
            #expect(try [Int8: Int].coder.parse(#"{"-128":1,"127":2}"#) == value)
            #expect(try [Int8: Int].coder.parse(json: [Int8: Int].coder.json(value)) == value)
        }

        @Test
        func `a dictionary coded by hand takes a choice, a count and a mapped coder as its key`() throws {
            let written = JSON.Dictionary(key: JSON.Choice<Bool>([true, false]), value: JSON.Bool())
            #expect(try written.json([true: false]) == ["true": false])
            #expect(try written.parse(#"{"false":true}"#) == [false: true])

            let counted = JSON.Dictionary(key: JSON.Count(), value: JSON.Bool())
            #expect(try counted.json([3: true]) == ["3": true])
            #expect(try counted.parse(#"{"3":true}"#) == [3: true])

            let half = Map.Coder(
                upstream: JSON.Number<Int>(),
                forward: { (whole: consuming Int) throws(JSON.Error) in whole / 2 },
                backward: { (half: borrowing Int) throws(JSON.Error) in half * 2 }
            )
            let mapped = JSON.Dictionary(key: half, value: JSON.Bool())
            #expect(try mapped.json([4: true]) == ["8": true])
            #expect(try mapped.parse(#"{"8":true}"#) == [4: true])
        }

        @Test
        func `a key refused by its integer names whether the integer has a sign`() {
            #expect(throws: JSON.Error.typeMismatch(expected: "int8 as the text of a key", got: "\"x\"")) { try JSON.Number<Int8>().parse(name: "x") }
            #expect(throws: JSON.Error.typeMismatch(expected: "uint8 as the text of a key", got: "\"-1\"")) { try JSON.Number<UInt8>().parse(name: "-1") }
        }

        @Test
        func `the widest integer keys are read back whole`() throws {
            let value: [UInt128: Bool] = [.max: true]
            var text: [UInt8] = []
            try [UInt128: Bool].coder.serialize(value, into: &text)
            #expect(try [UInt128: Bool].coder.parse(Swift::String(decoding: text, as: UTF8.self)) == value)
        }

        @Test(arguments: [#"{"128":1}"#, #"{"+1":1}"#, #"{"01":1}"#, #"{"-0":1}"#, #"{"-01":1}"#, #"{"-":1}"#, #"{"1.0":1}"#, #"{"one":1}"#, #"{"":1}"#])
        func `a key that is not the text of an integer in range is refused`(text: Swift::String) {
            #expect(throws: JSON.Error.self) { try [Int8: Int].coder.parse(text) }
        }

        @Test
        func `an enum with an integer raw value is a key`() throws {
            let value: [Rank: Int] = [.second: 2, .first: 1]
            var text: [UInt8] = []
            try [Rank: Int].coder.serialize(value, into: &text)
            #expect(Swift::String(decoding: text, as: UTF8.self) == #"{"1":1,"2":2}"#)
            #expect(try [Rank: Int].coder.parse(#"{"1":1,"2":2}"#) == value)
        }
    }
}
