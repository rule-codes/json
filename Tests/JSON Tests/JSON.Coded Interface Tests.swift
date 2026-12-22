#if Macros
    import Interface
    import JSON
    import JSON_Macros
    import Testing

    @Interface(inputConformances: ["JSON.Coded"], inputAttributes: "@Coded")
    private struct Library: Library.Interface {
        protocol Interface {
            func lend(title: String, copies: Int, note: String?) -> Bool
            func find(_ title: String) -> Bool
        }
    }

    @Suite struct `Coded Tests` {
        @Test func `an input with several members reads and writes as an object`() throws {
            typealias Input = Library.Lend.Input
            let input = try Input.coder.parse(#"{"copies":2,"title":"Emma"}"#)
            #expect(input.title == "Emma")
            #expect(input.copies == 2)
            #expect(input.note == nil)
            var bytes: [UInt8] = []
            try Input.coder.serialize(input, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == #"{"title":"Emma","copies":2,"note":null}"#)
        }

        @Test func `an input with one unlabelled member reads and writes as an object`() throws {
            typealias Input = Library.Find.Input
            let input = try Input.coder.parse(#"{"title":"Emma"}"#)
            #expect(input.title == "Emma")
            var bytes: [UInt8] = []
            try Input.coder.serialize(input, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == #"{"title":"Emma"}"#)
        }
    }
#endif
