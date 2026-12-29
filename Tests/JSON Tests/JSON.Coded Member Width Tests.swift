#if Macros
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    @Coded
    private struct Every {
        var small: Int8
        var wide: Int128
        var ratio: Float
        var bytes: ContiguousArray<UInt8>
        var span: Range<UInt16>
        var upTo: PartialRangeUpTo<Int>
        var counts: [Int: String]
        var fixed: [2 of UInt]
        var named: InlineArray<2, Int16>
    }

    @Suite
    struct `JSON.Coded Member Width Tests` {
        @Test
        func `the new types are members of a coded type`() throws {
            let value = Every(
                small: .min,
                wide: .max,
                ratio: 0.5,
                bytes: [1],
                span: 1..<2,
                upTo: ..<3,
                counts: [7: "seven"],
                fixed: [1, 2],
                named: [3, 4]
            )
            var bytes: [UInt8] = []
            try Every.coder.serialize(value, into: &bytes)
            let expected =
                #"{"small":-128,"wide":170141183460469231731687303715884105727,"ratio":0.5,"bytes":[1],"span":[1,2],"upTo":[3],"# + #""counts":{"7":"seven"},"fixed":[1,2],"named":[3,4]}"#
            #expect(Swift::String(decoding: bytes, as: UTF8.self) == expected)
            var again: [UInt8] = []
            try Every.coder.serialize(Every.coder.parse(expected), into: &again)
            #expect(again == bytes)
            var fromTree: [UInt8] = []
            try Every.coder.serialize(Every(json: value.json), into: &fromTree)
            #expect(fromTree == bytes)
        }
    }
#endif
