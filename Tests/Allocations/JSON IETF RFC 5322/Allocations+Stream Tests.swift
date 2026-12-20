#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Coder
    import IETF_RFC_5322
    import JSON
    import JSON_IETF_RFC_5322
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"Mon, 02 Jan 2006 15:04:05 +0000\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: IETF.RFC.`5322`.DateTime? = {
            do { return try IETF.RFC.`5322`.DateTime.deserialize(JSON.string("Mon, 02 Jan 2006 15:04:05 +0000")) } catch { return nil }
        }()

        @Test
        func `IETF.RFC.5322.DateTime.deserialize(events:) reads a string`() {
            Self.record("IETF.RFC.`5322`.DateTime.deserialize(events:)", expected: 665) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try IETF.RFC.`5322`.DateTime.deserialize(events: &events))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.5322.DateTime.serialize(_:) makes a JSON string`() {
            guard let value = Self.value else { return }
            Self.record("IETF.RFC.`5322`.DateTime.serialize(_:)", expected: 346) { Benchmark.consume(IETF.RFC.`5322`.DateTime.serialize(value)) }
        }

        @Test
        func `IETF.RFC.5322.DateTime.coder makes the JSON coder`() {
            Self.record("IETF.RFC.`5322`.DateTime.coder", expected: 0) {
                let coder: Map<Swift.String, IETF.RFC.`5322`.DateTime, JSON.Error>.Coder<JSON.String> = IETF.RFC.`5322`.DateTime.coder
                Benchmark.consume(coder)
            }
        }
    }
#endif
