#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3339
    import JSON
    import JSON_IETF_RFC_3339
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"2020-01-02T03:04:05Z\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: IETF.RFC.`3339`.DateTime? = { do { return try IETF.RFC.`3339`.DateTime.deserialize(JSON.string("2020-01-02T03:04:05Z")) } catch { return nil } }()

        @Test
        func `IETF.RFC.3339.DateTime.deserialize(events:) reads a string`() {
            Self.record("IETF.RFC.`3339`.DateTime.deserialize(events:)", expected: 82) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try IETF.RFC.`3339`.DateTime.deserialize(events: &events))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.3339.DateTime.serialize(_:) makes a JSON string`() {
            guard let value = Self.value else { return }
            Self.record("IETF.RFC.`3339`.DateTime.serialize(_:)", expected: 11) { Benchmark.consume(IETF.RFC.`3339`.DateTime.serialize(value)) }
        }
    }
#endif
