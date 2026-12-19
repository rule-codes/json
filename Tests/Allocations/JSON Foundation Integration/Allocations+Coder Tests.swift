#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import JSON
    import JSON_Foundation_Integration
    import Testing

    extension Allocations {
        static let sample = Data("true".utf8)

        @Test
        func `JSON.Foundation.Coder.parse(_:) reads data`() {
            let coder = JSON.Foundation.Coder<Swift.Bool>()
            Self.record("JSON.Foundation.Coder.parse(_:)", expected: 6) {
                var data = Self.sample
                do {
                    Benchmark.consume(try coder.parse(&data))
                } catch {}
            }
        }

        @Test
        func `JSON.Foundation.Coder.serialize(_:into:) writes data`() {
            let coder = JSON.Foundation.Coder<Swift.Bool>()
            Self.record("JSON.Foundation.Coder.serialize(_:into:)", expected: 6) {
                var data = Data()
                do {
                    Benchmark.consume(try coder.serialize(true, into: &data))
                } catch {}
            }
        }
    }
#endif
