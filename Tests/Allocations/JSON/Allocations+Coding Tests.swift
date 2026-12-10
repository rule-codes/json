#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import JSON
    import Testing

    extension Allocations {
        nonisolated(unsafe) static let entry = JSON.Object(
            JSON.Member("title", JSON.String()),
            JSON.Member("count", JSON.Number<Int>()),
            JSON.Member("done", JSON.Bool()),
            JSON.Member("note", JSON.Optional(JSON.String()), absent: .some(nil))
        )
        nonisolated(unsafe) static let counts = JSON.Array(JSON.Number<Int>())
        static let entryText: [Byte] = [Byte](utf8: #"{"count":2,"skipped":[1,{"a":null}],"title":"Emma","done":true}"#)
        static let countsText: [Byte] = [Byte](utf8: "[1,2,3]")
        static let nullText: [Byte] = [Byte](utf8: "null")
        static let wordText: [Byte] = [Byte](utf8: #""Emma""#)
        static let three: [Int] = [1, 2, 3]

        static func buffer() -> [UInt8] {
            var buffer: [UInt8] = []
            buffer.reserveCapacity(256)
            return buffer
        }

        @Test
        func `JSON.Object.parse(_:) reads a record of four members`() {
            Self.record("JSON.Object.parse(_:)", expected: 0) {
                var events = JSON.Span.Stream(Self.entryText.span)
                Benchmark.consume((try? Self.entry.parse(&events))?.1)
            }
        }

        @Test
        func `JSON.Object.serialize(_:into:) writes a record of four members into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Object.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(try? Self.entry.serialize(("Emma", 2, true, nil), into: &buffer))
            }
        }

        @Test
        func `JSON.Array.parse(_:) makes the array it returns`() {
            Self.record("JSON.Array.parse(_:)", expected: 1) {
                var events = JSON.Span.Stream(Self.countsText.span)
                Benchmark.consume(try? Self.counts.parse(&events))
            }
        }

        @Test
        func `JSON.Array.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Array.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(try? Self.counts.serialize(Self.three, into: &buffer))
            }
        }

        @Test
        func `JSON.Optional.parse(_:) reads null`() {
            Self.record("JSON.Optional.parse(_:)", expected: 0) {
                var events = JSON.Span.Stream(Self.nullText.span)
                Benchmark.consume(try? JSON.Optional(JSON.Bool()).parse(&events))
            }
        }

        @Test
        func `JSON.String.parse(_:) reads a short string`() {
            Self.record("JSON.String.parse(_:)", expected: 0) {
                var events = JSON.Span.Stream(Self.wordText.span)
                Benchmark.consume(try? JSON.String().parse(&events))
            }
        }

        @Test
        func `JSON.String.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.String.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(try? JSON.String().serialize("Emma", into: &buffer))
            }
        }

        @Test
        func `JSON.Bool.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Bool.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(try? JSON.Bool().serialize(true, into: &buffer))
            }
        }

        @Test
        func `JSON.Number.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Number.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(try? JSON.Number<Int>().serialize(2, into: &buffer))
            }
        }

        @Test
        func `JSON.Coding.parse(_:) reads from a span of bytes`() {
            Self.record("JSON.Coding.parse(_:)", expected: 0) {
                Benchmark.consume(try? JSON.Bool().parse(Self.nullText.span))
            }
        }
    }
#endif
