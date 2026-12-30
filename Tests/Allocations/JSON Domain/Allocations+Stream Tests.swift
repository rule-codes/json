#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Domain
    import JSON
    import JSON_Domain
    import Testing

    extension Allocations {
        static let sample: [Byte] = [Byte](utf8: "\"example.com\"")
        static let value: Domain? = { do { return try Domain.deserialize(JSON.string("example.com")) } catch { return nil } }()

        @Test
        func `Domain.deserialize(events:) reads a string`() {
            Self.record("Domain.deserialize(events:)", expected: 13) {
                let bytes = Self.sample
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try Domain.deserialize(events: &events))
                } catch {}
            }
        }

        @Test
        func `Domain.serialize(_:) makes a JSON string`() {
            guard let value = Self.value else { return }
            Self.record("Domain.serialize(_:)", expected: 0) { do { Benchmark.consume(try Domain.serialize(value)) } catch {} }
        }
    }
#endif
