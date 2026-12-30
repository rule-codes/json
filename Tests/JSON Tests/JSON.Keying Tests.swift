import Coder
import JSON
import Testing

enum `JSON.Keying Tests` {}

extension `JSON.Keying Tests` {

    @Suite
    struct Test {
        @Test
        func `a choice key is written by its description`() throws {
            let coder = JSON.Dictionary(key: JSON.Choice<`JSON.Choice Tests`.Size>(), value: JSON.Count())
            let text = #"{"large":2}"#
            #expect(String(decoding: try coder.serialize([.large: 2]), as: UTF8.self) == text)
            #expect(try coder.parse(text) == [.large: 2])
        }

        @Test
        func `a count key is written by its digits`() throws {
            let coder = JSON.Dictionary(key: JSON.Count(), value: JSON.Count())
            let text = #"{"3":4}"#
            #expect(String(decoding: try coder.serialize([3: 4]), as: UTF8.self) == text)
            #expect(try coder.parse(text) == [3: 4])
        }

        @Test
        func `a mapped key is written through its map`() throws {
            let key: Map<Cardinal, String, JSON.Error>.Coder<JSON.Count> = Map.Coder(
                upstream: JSON.Count(),
                forward: { (count: Cardinal) throws(JSON.Error) in String(repeating: "a", count: Int(UInt(count))) },
                backward: { (name: String) throws(JSON.Error) in Cardinal(UInt(name.count)) }
            )
            let coder = JSON.Dictionary(key: key, value: JSON.Count())
            let text = #"{"3":1}"#
            #expect(String(decoding: try coder.serialize(["aaa": 1]), as: UTF8.self) == text)
            #expect(try coder.parse(text) == ["aaa": 1])
        }
    }
}
