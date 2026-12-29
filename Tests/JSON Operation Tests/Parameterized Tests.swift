#if Operation && Macros
    import Interface
    import JSON
    import JSON_Operation
    import Testing

    private enum Refused: Swift::Error {}

    @Interface
    private struct Desk: Desk.Interface, Sendable {
        protocol Interface {
            func close() async throws(Refused)
        }
    }

    extension Desk.Close.Input: JSON.Coded {}

    extension JSON.Service {
        @Suite struct Parameterized {
            @Test func `an input without parameters is coded as an empty object`() throws {
                let input = try Desk.Close.Input(json: JSON.parse("{}"))

                #expect(try input.json.serialize() == "{}")
            }

            @Test func `what is no object is not read as an input without parameters`() {
                #expect(throws: JSON.Error.self) { try Desk.Close.Input(json: JSON.parse("1")) }
            }
        }
    }
#endif
