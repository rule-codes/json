#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ISO_639
    import JSON
    import JSON_ISO_639
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"en\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: ISO.`639`.Alpha2? = { do { return try ISO.`639`.Alpha2.deserialize(JSON.string("en")) } catch { return nil } }()

        @Test
        func `ISO.639.Alpha2.deserialize(events:) reads a string`() {
            Self.record("ISO.`639`.Alpha2.deserialize(events:)", expected: 0) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try ISO.`639`.Alpha2.deserialize(events: &events))
                } catch {}
            }
        }

        @Test
        func `ISO.639.Alpha2.coder makes the JSON coder`() {
            Self.record("ISO.`639`.Alpha2.coder", expected: 1) { Benchmark.consume(ISO.`639`.Alpha2.coder) }
        }
    }
#endif
