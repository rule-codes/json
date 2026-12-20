#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_5646
    import JSON
    import JSON_IETF_RFC_5646
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"en\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: IETF.RFC.`5646`.Tag? = { do { return try IETF.RFC.`5646`.Tag.deserialize(JSON.string("en")) } catch { return nil } }()

        @Test
        func `IETF.RFC.5646.Tag.deserialize(events:) reads a string`() {
            Self.record("IETF.RFC.`5646`.Tag.deserialize(events:)", expected: 1) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try IETF.RFC.`5646`.Tag.deserialize(events: &events))
                } catch {}
            }
        }
    }
#endif
