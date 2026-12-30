#if Operation && Macros
    import Interface
    import JSON
    import JSON_Macros
    import JSON_Operation
    import JSON_Standard_Library_Integration
    import Testing

    private enum Refused: Swift::Error, Equatable {
        case none
    }

    @Coded
    private struct Lending: Sendable {
        var title: String
        var copies: Int
    }

    @Interface(inputConformances: ["JSON.Coded"], inputAttributes: "@Coded")
    private struct Library: Library.Interface, Sendable {
        protocol Interface {
            func lend(title: String, copies: Int) async throws(Refused) -> Int
            func close() async
            func loan(title: String) async -> Lending
            func weigh(title: String) async -> Double
        }
    }

    extension Library {
        fileprivate static let open = Library(
            lend: { input throws(Refused) in
                guard input.copies > 0 else { throw .none }
                return input.copies
            },
            close: { _ in },
            loan: { input in Lending(title: input.title, copies: 1) },
            weigh: { _ in .nan }
        )
    }

    extension JSON.Service {
        @Suite struct Serve {
            @Test(.timeLimit(.minutes(1))) func `a call that returns a value gives the value as JSON`() async throws {
                let arguments = try JSON.parse(#"{"title":"Emma","copies":2}"#)
                guard case .returned(let value?) = await Library.Lend.serve(arguments, on: Library.open) else {
                    Issue.record("the call did not return a value")
                    return
                }
                #expect(value.serialize() == "2")
            }

            @Test(.timeLimit(.minutes(1))) func `a call that returns a coded record gives the record as JSON`() async throws {
                let arguments = try JSON.parse(#"{"title":"Emma"}"#)
                guard case .returned(let value?) = await Library.Loan.serve(arguments, on: Library.open) else {
                    Issue.record("the call did not return a value")
                    return
                }
                #expect(value.serialize() == #"{"title":"Emma","copies":1}"#)
            }

            @Test(.timeLimit(.minutes(1))) func `a call that returns nothing gives no value`() async throws {
                let arguments = try JSON.parse("{}")
                guard case .returned(nil) = await Library.Close.serve(arguments, on: Library.open) else {
                    Issue.record("the call did not return nothing")
                    return
                }
            }

            @Test(.timeLimit(.minutes(1))) func `a failure of the operation is given as its failure`() async throws {
                let arguments = try JSON.parse(#"{"title":"Emma","copies":0}"#)
                guard case .failed(let failure) = await Library.Lend.serve(arguments, on: Library.open) else {
                    Issue.record("the call did not fail")
                    return
                }
                #expect(failure == .none)
            }

            @Test(.timeLimit(.minutes(1))) func `arguments that do not read as the input never reach the operation`() async throws {
                let arguments = try JSON.parse(#"{"title":"Emma"}"#)
                guard case .invalid = await Library.Lend.serve(arguments, on: Library.open) else {
                    Issue.record("the arguments were read")
                    return
                }
            }

            @Test(.timeLimit(.minutes(1))) func `a result that has no JSON is given as the reason it has none`() async throws {
                let arguments = try JSON.parse(#"{"title":"Emma"}"#)
                guard case .unwritable(let error) = await Library.Weigh.serve(arguments, on: Library.open) else {
                    Issue.record("a number that is none was written")
                    return
                }
                #expect(error == .typeMismatch(expected: "a finite number", got: "nan"))
            }
        }
    }
#endif
