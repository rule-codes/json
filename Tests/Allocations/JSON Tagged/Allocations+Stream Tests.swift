#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import JSON
    import JSON_Tagged
    import Tagged
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "true")

        @Test
        func `Tagged.deserialize(events:) reads the underlying value`() {
            Self.record("Tagged.deserialize(events:)", expected: 0) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try Tagged<Swift.Int, Swift.Bool>.deserialize(events: &events))
                } catch {}
            }
        }
    }
#endif
