#if Operation
    import JSON
    import JSON_Operation
    import JSON_Test_Support
    import Operation
    import Testing

    @Suite struct `JSON.Service.Laws Tests` {}

    private enum Shortened: JSON.Service.Returning {
        static func value(of output: String) throws(JSON.Error) -> JSON? { output.isEmpty ? JSON?.none : try output.json }
    }

    extension `JSON.Service.Laws Tests` {
        @Test
        func `a returned value is answered whatever it holds, and nothing never is`() throws {
            #expect(try JSON.Service.Laws.answers(Operation.Return.Value<String?>.self, to: nil, asTo: "a"))
            #expect(try JSON.Service.Laws.answers(Operation.Return.Value<String>.self, to: "", asTo: "a"))
            #expect(try JSON.Service.Laws.answers(Operation.Return.Nothing.self, to: (), asTo: ()))
        }

        @Test
        func `a return that leaves out an empty value breaks the law`() throws {
            #expect(try !JSON.Service.Laws.answers(Shortened.self, to: "", asTo: "a"))
        }
    }
#endif
