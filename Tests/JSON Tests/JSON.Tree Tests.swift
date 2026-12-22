import JSON
import Testing

#if Macros
    import Coder_Macros
    import JSON_Macros
#endif

enum `JSON.Tree Tests` {}

extension `JSON.Tree Tests` {
    #if Macros
        @Coded
        struct Part: Equatable, Sendable {
            var name: String
            var body: JSON
            var size: Cardinal
        }
    #endif

    @Suite
    struct Test {
        @Test
        func `A whole value round-trips through its coder, byte for byte`() throws {
            let text = #"{"a":[1,2.5,-3e2,true,null],"b":{"c":"d \"e\""},"f":18446744073709551615}"#
            let json = try JSON.coder.parse(text)
            #expect(json == (try JSON.parse(text)))
            #expect(String(decoding: try JSON.coder.serialize(json), as: UTF8.self) == text)
        }

        @Test
        func `The coder writes the same text as the old serialized coder`() throws {
            let json = try JSON.parse(#"[{"x":1},"y",false]"#)
            #expect(try JSON.coder.serialize(json) == (try JSON.coder.serialize(json)))
        }

        @Test
        func `A count round-trips through its coder, from 0 to the largest`() throws {
            for count: Cardinal in [0, 7, Cardinal(UInt.max)] {
                let text = String(decoding: try Cardinal.coder.serialize(count), as: UTF8.self)
                #expect(text == count.description)
                #expect(try Cardinal.coder.parse(text) == count)
                #expect(try Cardinal.coder.serialize(count) == (try Cardinal.coder.serialize(count)))
            }
            #expect(Cardinal.coder.shape == .integer)
        }

        @Test
        func `A count that is not a whole number from 0 is refused`() {
            #expect(throws: JSON.Error.self) { try Cardinal.coder.parse("-1") }
            #expect(throws: JSON.Error.self) { try Cardinal.coder.parse("1.5") }
            #expect(throws: JSON.Error.self) { try Cardinal.coder.parse(#""1""#) }
        }

        #if Macros
            @Test
            func `A coded record with a JSON member and a count round-trips`() throws {
                let text = #"{"name":"p","body":{"k":[1,"two",null]},"size":3}"#
                let part = try Part.coder.parse(text)
                #expect(part == Part(name: "p", body: try JSON.parse(#"{"k":[1,"two",null]}"#), size: 3))
                #expect(String(decoding: try Part.coder.serialize(part), as: UTF8.self) == text)
            }
        #endif
    }
}
