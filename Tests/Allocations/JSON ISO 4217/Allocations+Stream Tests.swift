#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ISO_4217
    import JSON
    import JSON_ISO_4217
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"EUR\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: ISO.`4217`.Code? = { do { return try ISO.`4217`.Code.deserialize(JSON.string("EUR")) } catch { return nil } }()

        @Test
        func `ISO.4217.Code.deserialize(events:) reads a string`() {
            Self.record("ISO.`4217`.Code.deserialize(events:)", expected: 0) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try ISO.`4217`.Code.deserialize(events: &events))
                } catch {}
            }
        }
    }
#endif
