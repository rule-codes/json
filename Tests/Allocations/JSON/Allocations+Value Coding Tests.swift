#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Coder
    import IETF_RFC_8259
    import JSON
    import Testing

    private enum Mode: Swift.String, JSON.Coded {
        case on
    }

    private struct Word: Coder::Coder.Textual, JSON.Coded {
        let coded: Swift.String

        init(coded text: Swift.String) throws(Coder::Coder.Refusal) {
            coded = text
        }
    }

    private struct Flag {
        struct Coding: JSON.Coding {
            func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Flag {
                try input.expect(.true)
                return Flag()
            }

            func serialize(_ output: borrowing Flag, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                buffer.append(contentsOf: "true".utf8)
            }
        }
    }

    extension Allocations {
        static let modeJSON = JSON.string("on")
        static let number = IETF.RFC.`8259`.Number(2)
        static var negated: Map<Swift.Bool, Swift.Bool, JSON.Error>.Coder<JSON.Bool> {
            .init(
                upstream: JSON.Bool(),
                forward: { (value: consuming Swift.Bool) throws(JSON.Error) -> Swift.Bool in !value },
                backward: { (value: borrowing Swift.Bool) throws(JSON.Error) -> Swift.Bool in !value }
            )
        }

        @Test
        func `JSON.Coding.json(_:) makes a value through its text`() {
            Self.record("JSON.Coding.json(_:)", expected: 1) { do { Benchmark.consume(try Flag.Coding().json(Flag())) } catch {} }
        }

        @Test
        func `JSON.Coding.parse(json:) reads a value through its text`() {
            Self.record("JSON.Coding.parse(json:)", expected: 1) { do { Benchmark.consume(try Flag.Coding().parse(json: Self.trueJSON)) } catch {} }
        }

        @Test
        func `JSON.Number.json(_:) makes a number`() {
            Self.record("JSON.Number.json(_:)", expected: 0) { do { Benchmark.consume(try JSON.Number<Swift.Int>().json(2)) } catch {} }
        }

        @Test
        func `JSON.Number.parse(json:) reads a number`() {
            Self.record("JSON.Number.parse(json:)", expected: 0) { do { Benchmark.consume(try JSON.Number<Swift.Int>().parse(json: Self.intJSON)) } catch {} }
        }

        @Test
        func `JSON.Array.json(_:) owns the elements it makes`() {
            Self.record("JSON.Array.json(_:)", expected: 1) { do { Benchmark.consume(try Self.counts.json(Self.three)) } catch {} }
        }

        @Test
        func `JSON.Dictionary.json(_:) owns the members it makes`() {
            Self.record("JSON.Dictionary.json(_:)", expected: 1) { do { Benchmark.consume(try JSON.Dictionary(JSON.Bool()).json(Self.members)) } catch {} }
        }

        @Test
        func `JSON.Object.json(_:) owns the members it makes`() {
            Self.record("JSON.Object.json(_:)", expected: 1) { do { Benchmark.consume(try Self.entry.json(("Emma", 2, true, nil))) } catch {} }
        }

        @Test
        func `JSON.Object.parse(json:) reads a record of four members from a tree`() {
            var tree = JSON.string("")
            do { tree = try Self.entry.json(("Emma", 2, true, nil)) } catch {}
            Self.record("JSON.Object.parse(json:)", expected: 0) { do { Benchmark.consume(try Self.entry.parse(json: tree).1) } catch {} }
        }

        @Test
        func `JSON.Coded.coder makes the coder of a textual value`() {
            Self.record("JSON.Coded.coder where Self: Coder::Coder.Textual", expected: 0) { Benchmark.consume(Word.coder) }
        }

        @Test
        func `JSON.Coded.coder makes the coder of a raw representable value`() {
            Self.record("JSON.Coded.coder where RawValue: JSON.Coded, Self: RawRepresentable", expected: 0) { Benchmark.consume(Mode.coder) }
        }

        @Test
        func `Coder.Text.init(_:) writes a value as its text`() {
            // CEILING: The value is written into one buffer of bytes before it is a text.
            Self.record("Coder.Text.init(_:)", expected: 1) { do { Benchmark.consume(try Coder.Text<Swift.Bool>(true)) } catch {} }
        }

        @Test
        func `JSON.Optional.json(_:) makes null or the wrapped value`() {
            Self.record("JSON.Optional.json(_:)", expected: 0) { do { Benchmark.consume(try JSON.Optional(JSON.Bool()).json(true)) } catch {} }
        }

        @Test
        func `JSON.Optional.parse(json:) reads null or the wrapped value`() {
            Self.record("JSON.Optional.parse(json:)", expected: 0) { do { Benchmark.consume(try JSON.Optional(JSON.Bool()).parse(json: Self.trueJSON)) } catch {} }
        }

        @Test
        func `JSON.Raw.json(_:) makes the raw value`() {
            Self.record("JSON.Raw.json(_:)", expected: 0) { do { Benchmark.consume(try Mode.coder.json(Mode.on)) } catch {} }
        }

        @Test
        func `JSON.Raw.parse(json:) reads the raw value`() {
            Self.record("JSON.Raw.parse(json:)", expected: 0) { do { Benchmark.consume(try Mode.coder.parse(json: Self.modeJSON)) } catch {} }
        }

        @Test
        func `Map.Coder.json(_:) makes the upstream value`() {
            Self.record("Map.Coder.json(_:)", expected: 0) { do { Benchmark.consume(try Self.negated.json(true)) } catch {} }
        }

        @Test
        func `Map.Coder.parse(json:) reads the upstream value`() {
            Self.record("Map.Coder.parse(json:)", expected: 0) { do { Benchmark.consume(try Self.negated.parse(json: Self.trueJSON)) } catch {} }
        }

        @Test
        func `Int.parse(number:) reads a number`() {
            Self.record("Int.parse(number:)", expected: 0) { do { Benchmark.consume(try Swift.Int.parse(number: Self.number)) } catch {} }
        }

        @Test
        func `Int64.parse(number:) reads a number`() {
            Self.record("Int64.parse(number:)", expected: 0) { do { Benchmark.consume(try Swift.Int64.parse(number: Self.number)) } catch {} }
        }

        @Test
        func `Double.parse(number:) reads a number`() {
            Self.record("Double.parse(number:)", expected: 0) { do { Benchmark.consume(try Swift.Double.parse(number: Self.number)) } catch {} }
        }
    }
#endif
