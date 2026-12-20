#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3986
    import JSON
    import JSON_IETF_RFC_3986
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"https://example.com/\"")
        // SAFETY: allocated once and never mutated; the tests only read it.
        nonisolated(unsafe) static let value: IETF.RFC.`3986`.URI? = { do { return try IETF.RFC.`3986`.URI.deserialize(JSON.string("https://example.com/")) } catch { return nil } }()

        @Test
        func `IETF.RFC.3986.URI.deserialize(events:) reads a string`() {
            Self.record("IETF.RFC.`3986`.URI.deserialize(events:)", expected: 10) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try IETF.RFC.`3986`.URI.deserialize(events: &events))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.3986.URI.serialize(_:) makes a JSON string`() {
            guard let value = Self.value else { return }
            Self.record("IETF.RFC.`3986`.URI.serialize(_:)", expected: 0) { Benchmark.consume(IETF.RFC.`3986`.URI.serialize(value)) }
        }
    }
#endif
