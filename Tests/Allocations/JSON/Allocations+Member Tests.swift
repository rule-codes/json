#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Coder
    import IETF_RFC_8259
    import JSON
    import Testing

    private enum Mode: Swift.String, JSON.Coded {
        case on
    }

    extension Allocations {
        static let member = JSON.Member("a", JSON.Number<Swift.Int>())
        static let part = JSON.Format.Part(Coder::Coder.Name("a"), JSON.Number<Swift.Int>())
        static let name = Coder::Coder.Name("a")
        static let rest = JSON.Rest(JSON.Number<Swift.Int>())
        static let wide = Swift.String(Swift.Int.max)
        static var renamed: Map<Swift.String, Swift.String, JSON.Error>.Coder<JSON.String> {
            .init(
                upstream: JSON.String(),
                forward: { (value: consuming Swift.String) throws(JSON.Error) -> Swift.String in value },
                backward: { (value: borrowing Swift.String) throws(JSON.Error) -> Swift.String in copy value }
            )
        }

        @Test
        func `Coder.Member.shape(in:presence:description:) names the shape of its value`() {
            var trail = JSON.Shape.Trail()
            Self.record("Coder::Coder.Member.shape(in:presence:description:)", expected: 0) {
                Benchmark.consume(Self.part.shape(in: &trail, presence: .required))
            }
        }

        @Test
        func `Coder.Member.write(_:into:) adds a member to an array that has room`() {
            var members: [(Swift.String, JSON)] = []
            members.reserveCapacity(1)
            Self.record("Coder::Coder.Member.write(_:into:)", expected: 0) {
                members.removeAll(keepingCapacity: true)
                do { try Self.part.write(1, into: &members) } catch {}
            }
        }

        @Test
        func `JSON.Member.read(_:from:into:) reads its value`() {
            Self.reading("JSON.Member.read(_:from:into:)", Self.numberText, expected: 0) {
                var slot: Swift.Int?
                Benchmark.consume(try Self.member.read("a", from: &$0, into: &slot))
                Benchmark.consume(slot)
            }
        }

        @Test
        func `JSON.Member.resolve(_:at:) gives the value that was read`() {
            Self.reading("JSON.Member.resolve(_:at:)", Self.numberText, expected: 0) { Benchmark.consume(try Self.member.resolve(1, at: $0)) }
        }

        @Test
        func `JSON.Rest.read(_:from:into:) adds a value to a dictionary that has room`() {
            var members: [Swift.String: Swift.Int] = ["a": 1]
            Self.reading("JSON.Rest.read(_:from:into:)", Self.numberText, expected: 0) {
                try Self.rest.read("a", from: &$0, into: &members)
            }
        }

        @Test
        func `JSON.Format.reading(_:) begins at the first member`() {
            Self.reading("JSON.Format.reading(_:)", Self.membersText, expected: 0) { Benchmark.consume(try JSON.Format.reading(&$0)) }
        }

        @Test
        func `JSON.Format.key(_:from:) reads a key`() {
            Self.reading("JSON.Format.key(_:from:)", Self.membersText, expected: 0) {
                var place = JSON.Span.Stream.Place.first
                Benchmark.consume(try JSON.Format.key(&place, from: &$0))
            }
        }

        @Test
        func `JSON.Format.skip(_:) skips a value`() {
            Self.reading("JSON.Format.skip(_:)", Self.countsText, expected: 0) { try JSON.Format.skip(&$0) }
        }

        @Test
        func `JSON.Format.unknown(_:at:) makes an error`() {
            // CEILING: The case that holds the place of an error is indirect: its box is the one allocation.
            Self.reading("JSON.Format.unknown(_:at:)", Self.trueText, expected: 1) { Benchmark.consume(JSON.Format.unknown("b", at: $0)) }
        }

        @Test
        func `JSON.Format.missing(_:at:) makes an error`() {
            // CEILING: The case that holds the place of an error is indirect: its box is the one allocation.
            Self.reading("JSON.Format.missing(_:at:)", Self.trueText, expected: 1) { Benchmark.consume(JSON.Format.missing(Self.name, at: $0)) }
        }

        @Test
        func `JSON.Format.failure(_:under:at:) places an error under its member`() {
            // CEILING: The box of the place of an error, and the array of the steps that lead to it.
            Self.reading("JSON.Format.failure(_:under:at:)", Self.trueText, expected: 2) {
                Benchmark.consume(JSON.Format.failure(Self.mismatch, under: Self.name, at: $0))
            }
        }

        @Test
        func `JSON.Span.Stream.member(at:) reads a key`() {
            Self.reading("JSON.Span.Stream.member(at:)", Self.membersText, expected: 0) {
                var place = JSON.Span.Stream.Place.first
                Benchmark.consume(try $0.member(at: &place))
            }
        }

        @Test
        func `JSON.Shape.Trail.name(_:for:) gives a known name again`() {
            var trail = JSON.Shape.Trail()
            _ = trail.name("Mode", for: ObjectIdentifier(Mode.self))
            Self.record("JSON.Shape.Trail.name(_:for:)", expected: 0) {
                Benchmark.consume(trail.name("Mode", for: ObjectIdentifier(Mode.self)))
            }
        }

        @Test
        func `JSON.Object.shape(in:) owns the members it makes`() {
            var trail = JSON.Shape.Trail()
            // CEILING: The array of the members, and the shape that the optional member holds.
            Self.record("JSON.Object.shape(in:)", expected: 2) { Benchmark.consume(Self.entry.shape(in: &trail)) }
        }

        @Test
        func `JSON.Raw.shape(in:) reads the underlying shape`() {
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Raw.shape(in:)", expected: 0) { Benchmark.consume(Mode.coder.shape(in: &trail)) }
        }

        @Test
        func `JSON.Raw.name(_:) gives the raw value`() {
            Self.record("JSON.Raw.name(_:)", expected: 0) { do { Benchmark.consume(try Mode.coder.name(Mode.on)) } catch {} }
        }

        @Test
        func `JSON.Raw.parse(name:) reads the raw value`() {
            Self.record("JSON.Raw.parse(name:)", expected: 0) { do { Benchmark.consume(try Mode.coder.parse(name: "on")) } catch {} }
        }

        @Test
        func `Map.Coder.shape(in:) reads the upstream shape`() {
            var trail = JSON.Shape.Trail()
            Self.record("Map.Coder.shape(in:)", expected: 0) { Benchmark.consume(Self.renamed.shape(in: &trail)) }
        }

        @Test
        func `Map.Coder.name(_:) gives the upstream name`() {
            Self.record("Map.Coder.name(_:)", expected: 0) { do { Benchmark.consume(try Self.renamed.name("a")) } catch {} }
        }

        @Test
        func `Map.Coder.parse(name:) reads the upstream name`() {
            Self.record("Map.Coder.parse(name:)", expected: 0) { do { Benchmark.consume(try Self.renamed.parse(name: "a")) } catch {} }
        }

        @Test
        func `JSON.Choice.parse(name:) reads a choice`() {
            Self.record("JSON.Choice.parse(name:)", expected: 0) { do { Benchmark.consume(try Self.choice.parse(name: "1")) } catch {} }
        }

        @Test
        func `JSON.Count.parse(name:) reads a count of any length`() {
            Self.record("JSON.Count.parse(name:)", expected: 0) { do { Benchmark.consume(try JSON.Count().parse(name: Self.wide)) } catch {} }
        }

        @Test
        func `JSON.Number.parse(name:) reads a number of any length`() {
            Self.record("JSON.Number.parse(name:)", expected: 0) { do { Benchmark.consume(try JSON.Number<Swift.Int>().parse(name: Self.wide)) } catch {} }
        }

        @Test
        func `JSON.Numeric.parse(events:) reads an integer`() {
            Self.reading("JSON.Numeric.parse(events: inout JSON.Span.Stream) where Self: FixedWidthInteger", Self.numberText, expected: 0) {
                Benchmark.consume(try Swift.Int16.parse(events: &$0))
            }
        }

        @Test
        func `JSON.Numeric.parse(number:) reads an integer`() {
            Self.record("JSON.Numeric.parse(number: IETF.RFC.`8259`.Number) where Self: FixedWidthInteger", expected: 0) {
                do { Benchmark.consume(try Swift.Int16.parse(number: Self.number)) } catch {}
            }
        }

        @Test
        func `JSON.Numeric.parse(events:) reads a floating-point number`() {
            Self.reading(
                "JSON.Numeric.parse(events: inout JSON.Span.Stream) where Self: BinaryFloatingPoint & LosslessStringConvertible",
                Self.numberText,
                expected: 0
            ) { Benchmark.consume(try Swift.Float.parse(events: &$0)) }
        }

        @Test
        func `JSON.Numeric.parse(number:) reads a floating-point number`() {
            Self.record(
                "JSON.Numeric.parse(number: IETF.RFC.`8259`.Number) where Self: BinaryFloatingPoint & LosslessStringConvertible",
                expected: 0
            ) { do { Benchmark.consume(try Swift.Float.parse(number: Self.number)) } catch {} }
        }

        @Test
        func `JSON.Numeric.value(_:) makes a floating-point number`() {
            // CEILING: IETF RFC 8259 reads the double back from the number's text through an array of its bytes.
            Self.record("JSON.Numeric.value(_: JSON.Numeric) where Self: BinaryFloatingPoint & LosslessStringConvertible", expected: 1) {
                Benchmark.consume(Swift.Float.value(1.5))
            }
        }

        @Test
        func `JSON.serialize(layout:keys:as:) writes bytes`() {
            // CEILING: The encoder of IETF RFC 8259 writes an array of UInt8, and the array of Byte is made from it.
            Self.record("JSON.serialize(layout: JSON.Layout, keys: JSON.Order, as: [Byte].Type)", expected: 2) {
                Benchmark.consume(Self.listJSON.serialize(as: [Byte].self))
            }
        }
    }
#endif
