#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import JSON
    import JSON_Operation
    import Operation
    import Testing

    private enum Echo: Operation::Operation.Operable, Operation::Operation.Returning {
        typealias Input = Swift.Int
        typealias Output = Swift.Bool
        typealias Failure = JSON.Error
        typealias Owner = Swift.Int
        typealias Returned = Operation::Operation.Return.Value<Swift.Bool>

        static func run(_ owner: Swift.Int, _ input: consuming Swift.Int) async throws(JSON.Error) -> Swift.Bool {
            true
        }
    }

    extension Allocations {
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let arguments: JSON = { do { return try JSON.parse("2") } catch { return JSON.null } }()

        @Test
        func `Operation.Return.Value.value(of:) makes the JSON value of a result`() {
            Self.record("Operation::Operation.Return.Value.value(of:)", expected: 2) {
                Benchmark.consume(Operation::Operation.Return.Value<Swift.Bool>.value(of: true))
            }
        }

        @Test
        func `Operation.Operable.serve(_:on:) reads the arguments and returns the result`() {
            Self.record("Operation::Operation.Operable.serve(_:on:)", expected: 4) {
                Benchmark.consume(await Echo.serve(Self.arguments, on: 1))
            }
        }
    }
#endif
