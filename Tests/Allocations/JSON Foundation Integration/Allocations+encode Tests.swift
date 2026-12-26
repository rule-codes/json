#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import JSON
    import JSON_Foundation_Integration
    import Testing

    extension Allocations {
        @Test
        func `JSON.Foundation.encode(_:) writes a value as data`() {
            // CEILING: Encodable hands a value to an encoder of reference type, which builds the tree before the
            // bytes are written: four allocations for a value of one word, none of them for the data.
            Self.record("JSON.Foundation.encode(_:)", expected: 4) {
                do { Benchmark.consume(try JSON.Foundation.encode(true)) } catch {}
            }
        }
    }
#endif
