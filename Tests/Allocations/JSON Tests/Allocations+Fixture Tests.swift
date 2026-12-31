#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Foundation
    import JSON
    import Testing

    extension Allocations {
        @Test
        func `canada.json is read and written within its ceiling`() throws {
            let bytes = try Fixture.bytes("canada")
            let value = try Fixture.Canada.coder.parse(bytes.span)
            var buffer: [UInt8] = []
            try Fixture.Canada.coder.serialize(value, into: &buffer)
            // CEILING: Each pair of coordinates is an array of its own, and the file holds some 56,000.
            Self.record("reading canada.json", expected: 57_384) {
                do { Benchmark.consume(try Fixture.Canada.coder.parse(bytes.span)) } catch {}
            }
            // CEILING: Nearly each number is written through a text of its own.
            Self.record("writing canada.json", expected: 99_286) {
                buffer.removeAll(keepingCapacity: true)
                do { try Fixture.Canada.coder.serialize(value, into: &buffer) } catch {}
            }
        }

        @Test
        func `citm_catalog.json is read and written within its ceiling`() throws {
            let bytes = try Fixture.bytes("citm_catalog")
            let value = try Fixture.Catalog.coder.parse(bytes.span)
            var buffer: [UInt8] = []
            try Fixture.Catalog.coder.serialize(value, into: &buffer)
            // CEILING: The arrays, dictionaries and longer texts of the value that is read.
            Self.record("reading citm_catalog.json", expected: 4804) {
                do { Benchmark.consume(try Fixture.Catalog.coder.parse(bytes.span)) } catch {}
            }
            // CEILING: The buffer has room for the whole file, so these are of the writer alone.
            Self.record("writing citm_catalog.json", expected: 15) {
                buffer.removeAll(keepingCapacity: true)
                do { try Fixture.Catalog.coder.serialize(value, into: &buffer) } catch {}
            }
        }

        @Test
        func `twitter.json is read and written within its ceiling`() throws {
            let bytes = try Fixture.bytes("twitter")
            let value = try Fixture.Timeline.coder.parse(bytes.span)
            var buffer: [UInt8] = []
            try Fixture.Timeline.coder.serialize(value, into: &buffer)
            // CEILING: The arrays and longer texts of the value that is read.
            Self.record("reading twitter.json", expected: 6793) {
                do { Benchmark.consume(try Fixture.Timeline.coder.parse(bytes.span)) } catch {}
            }
            // CEILING: The buffer has room for the whole file, so these are of the writer alone.
            Self.record("writing twitter.json", expected: 197) {
                buffer.removeAll(keepingCapacity: true)
                do { try Fixture.Timeline.coder.serialize(value, into: &buffer) } catch {}
            }
        }
    }
#endif
