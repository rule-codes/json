#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import JSON
    import Testing

    extension Allocations {
        static let contiguous = JSON.Contiguous(JSON.Number<Swift.Int>())
        static let inline = JSON.Inline<3, JSON.Number<Swift.Int>>(JSON.Number<Swift.Int>())
        static let pairing = JSON.Pairs(JSON.Number<Swift.Int>())
        static let range = JSON.Range(JSON.Number<Swift.Int>())
        static let upper = JSON.Range<JSON.Number<Swift.Int>>.Upper(JSON.Number<Swift.Int>())
        static let change = JSON.Change<Swift.Bool>.Coder(JSON.Bool())
        static let rangeText: [Byte] = [Byte](utf8: "[1,2]")
        static let upperText: [Byte] = [Byte](utf8: "[1]")

        @Test
        func `JSON.Contiguous.parse(_:) makes the array it returns`() {
            Self.reading("JSON.Contiguous.parse(_:)", Self.countsText, expected: 1) { Benchmark.consume(try Self.contiguous.parse(&$0)) }
        }

        @Test
        func `JSON.Contiguous.json(_:) owns the elements it makes`() {
            let value: Swift.ContiguousArray<Swift.Int> = [1, 2, 3]
            Self.record("JSON.Contiguous.json(_:)", expected: 1) { do { Benchmark.consume(try Self.contiguous.json(value)) } catch {} }
        }

        @Test
        func `JSON.Contiguous.shape owns the shape it holds`() {
            Self.record("JSON.Contiguous.shape", expected: 1) { Benchmark.consume(Self.contiguous.shape) }
        }

        @Test
        func `JSON.Contiguous.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Contiguous.shape(in:)", expected: 1) { Benchmark.consume(Self.contiguous.shape(in: &trail)) }
        }

        @Test
        func `JSON.Inline.parse(_:) reads the elements in place`() {
            Self.reading("JSON.Inline.parse(_:)", Self.countsText, expected: 0) { Benchmark.consume(try Self.inline.parse(&$0)) }
        }

        @Test
        func `JSON.Inline.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Inline.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try Self.inline.serialize([1, 2, 3], into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Inline.json(_:) owns the elements it makes`() {
            Self.record("JSON.Inline.json(_:)", expected: 1) { do { Benchmark.consume(try Self.inline.json([1, 2, 3])) } catch {} }
        }

        @Test
        func `JSON.Inline.shape owns the shape it holds`() {
            Self.record("JSON.Inline.shape", expected: 1) { Benchmark.consume(Self.inline.shape) }
        }

        @Test
        func `JSON.Inline.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Inline.shape(in:)", expected: 1) { Benchmark.consume(Self.inline.shape(in: &trail)) }
        }

        @Test
        func `Swift.InlineArray.coder makes the coder of its element`() {
            Self.record("Swift.InlineArray.coder", expected: 0) { Benchmark.consume(Swift::InlineArray<3, Swift.Int>.coder) }
        }

        @Test
        func `JSON.Pairs.parse(_:) makes the array it returns`() {
            Self.reading("JSON.Pairs.parse(_:)", Self.membersText, expected: 1) { Benchmark.consume(try Self.pairing.parse(&$0)) }
        }

        @Test
        func `JSON.Pairs.json(_:) owns the members it makes`() {
            let value = [("a", 1), ("b", 2)]
            Self.record("JSON.Pairs.json(_:)", expected: 1) { do { Benchmark.consume(try Self.pairing.json(value)) } catch {} }
        }

        @Test
        func `JSON.Pairs.shape owns the shape it holds`() {
            Self.record("JSON.Pairs.shape", expected: 1) { Benchmark.consume(Self.pairing.shape) }
        }

        @Test
        func `JSON.Pairs.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Pairs.shape(in:)", expected: 1) { Benchmark.consume(Self.pairing.shape(in: &trail)) }
        }

        @Test
        func `JSON.Range.parse(_:) reads the two bounds`() {
            Self.reading("JSON.Range.parse(_:)", Self.rangeText, expected: 0) { Benchmark.consume(try Self.range.parse(&$0)) }
        }

        @Test
        func `JSON.Range.json(_:) owns the two elements it makes`() {
            Self.record("JSON.Range.json(_:)", expected: 1) { do { Benchmark.consume(try Self.range.json(1..<2)) } catch {} }
        }

        @Test
        func `JSON.Range.shape owns the shape it holds`() {
            Self.record("JSON.Range.shape", expected: 1) { Benchmark.consume(Self.range.shape) }
        }

        @Test
        func `JSON.Range.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Range.shape(in:)", expected: 1) { Benchmark.consume(Self.range.shape(in: &trail)) }
        }

        @Test
        func `JSON.Range.Upper.parse(_:) reads the bound`() {
            Self.reading("JSON.Range.Upper.parse(_:)", Self.upperText, expected: 0) { Benchmark.consume(try Self.upper.parse(&$0)) }
        }

        @Test
        func `JSON.Range.Upper.serialize(_:into:) writes into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Range.Upper.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try Self.upper.serialize(..<1, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Range.Upper.json(_:) owns the element it makes`() {
            Self.record("JSON.Range.Upper.json(_:)", expected: 1) { do { Benchmark.consume(try Self.upper.json(..<1)) } catch {} }
        }

        @Test
        func `JSON.Range.Upper.shape owns the shape it holds`() {
            Self.record("JSON.Range.Upper.shape", expected: 1) { Benchmark.consume(Self.upper.shape) }
        }

        @Test
        func `JSON.Range.Upper.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Range.Upper.shape(in:)", expected: 1) { Benchmark.consume(Self.upper.shape(in: &trail)) }
        }

        @Test
        func `Swift.PartialRangeUpTo.coder makes the coder of its bound`() {
            Self.record("Swift.PartialRangeUpTo.coder", expected: 0) { Benchmark.consume(Swift::PartialRangeUpTo<Swift.Int>.coder) }
        }

        @Test
        func `JSON.Change.Coder.parse(_:) reads a set value`() {
            Self.reading("JSON.Change.Coder.parse(_:)", Self.trueText, expected: 0) { Benchmark.consume(try Self.change.parse(&$0)) }
        }

        @Test
        func `JSON.Change.Coder.shape owns the shape it holds`() {
            Self.record("JSON.Change.Coder.shape", expected: 1) { Benchmark.consume(Self.change.shape) }
        }

        @Test
        func `JSON.Change.Coder.shape(in:) owns the shape it holds`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Change.Coder.shape(in:)", expected: 1) { Benchmark.consume(Self.change.shape(in: &trail)) }
        }

        @Test
        func `Dictionary.coder makes the coder of its key and value`() {
            Self.record("Dictionary.coder", expected: 0) { Benchmark.consume([Swift.String: Swift.Int].coder) }
        }
    }
#endif
