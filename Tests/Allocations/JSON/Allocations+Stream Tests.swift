#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Coder
    import IETF_RFC_8259
    import JSON
    import Testing

    private enum Mode: String, JSON.Coded {
        case on
    }

    extension Allocations {
        static let numberText: [Byte] = [Byte](utf8: "2")
        static let membersText: [Byte] = [Byte](utf8: #"{"a":1,"b":2}"#)
        static let modeText: [Byte] = [Byte](utf8: #""on""#)
        static let linesText: [Byte] = [Byte](utf8: "1\n2\n")
        static let mismatch = JSON.Error.typeMismatch(expected: "a", got: "b")
        static let start: IETF.RFC.`8259`.Position = .init(offset: 1, location: .init(line: .init(1), column: 1))
        static let trueJSON: JSON = { do { return try JSON.parse("true") } catch { return JSON.null } }()
        static let intJSON: JSON = { do { return try JSON.parse("2") } catch { return JSON.null } }()
        static let listJSON: JSON = { do { return try JSON.parse("[1,2,3]") } catch { return JSON.null } }()

        static func reading(
            _ call: Swift.String,
            _ text: [Byte],
            expected: Swift.UInt,
            _ body: (inout JSON.Span.Stream) throws -> Swift.Void
        ) {
            Self.record(call, expected: expected) {
                let span = text.span
                var events = JSON.Span.Stream(span)
                do {
                    try body(&events)
                } catch {}
            }
        }

        @Test
        func `JSON.Bool.parse(_:) reads true`() {
            Self.reading("JSON.Bool.parse(_:)", Self.trueText, expected: 0) { Benchmark.consume(try JSON.Bool().parse(&$0)) }
        }

        @Test
        func `JSON.Choice.parse(_:) reads a choice`() {
            let choice = JSON.Choice<Swift.String>(["Emma"])
            Self.reading("JSON.Choice.parse(_:)", Self.wordText, expected: 0) { Benchmark.consume(try choice.parse(&$0)) }
        }

        @Test
        func `JSON.Count.parse(_:) reads a count`() {
            Self.reading("JSON.Count.parse(_:)", Self.numberText, expected: 0) { Benchmark.consume(try JSON.Count().parse(&$0)) }
        }

        @Test
        func `JSON.Dictionary.parse(_:) reads members`() {
            let coding = JSON.Dictionary(JSON.Number<Swift.Int>())
            Self.reading("JSON.Dictionary.parse(_:)", Self.membersText, expected: 2) { Benchmark.consume(try coding.parse(&$0)) }
        }

        @Test
        func `JSON.Number.parse(_:) reads a number`() {
            Self.reading("JSON.Number.parse(_:)", Self.numberText, expected: 0) { Benchmark.consume(try JSON.Number<Swift.Int>().parse(&$0)) }
        }

        @Test
        func `JSON.Tree.parse(_:) reads a tree`() {
            Self.reading("JSON.Tree.parse(_:)", Self.countsText, expected: 1) { Benchmark.consume(try JSON.Tree().parse(&$0)) }
        }

        @Test
        func `JSON.init(events:) reads a tree`() {
            Self.reading("JSON.init(events:)", Self.countsText, expected: 1) { Benchmark.consume(try JSON(events: &$0)) }
        }

        @Test
        func `JSON.Raw.parse(_:) reads a raw value`() {
            let coding = JSON.Raw<Mode, JSON.String>(JSON.String())
            Self.reading("JSON.Raw.parse(_:)", Self.modeText, expected: 0) { Benchmark.consume(try coding.parse(&$0)) }
        }

        @Test
        func `Cardinal.deserialize(events:) reads a count`() {
            Self.reading("Cardinal.deserialize(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Cardinal.deserialize(events: &$0)) }
        }

        @Test
        func `JSON.Coded.deserialize(events:) reads through the coder`() {
            Self.reading("JSON.Coded.deserialize(events:)", Self.modeText, expected: 0) { Benchmark.consume(try Mode.deserialize(events: &$0)) }
        }

        @Test
        func `JSON.deserialize(events:) reads a tree`() {
            Self.reading("JSON.deserialize(events:)", Self.countsText, expected: 1) { Benchmark.consume(try JSON.deserialize(events: &$0)) }
        }

        @Test
        func `String.deserialize(events:) reads a string`() {
            Self.reading("String.deserialize(events:)", Self.wordText, expected: 0) { Benchmark.consume(try Swift.String.deserialize(events: &$0)) }
        }

        @Test
        func `Bool.deserialize(events:) reads true`() {
            Self.reading("Bool.deserialize(events:)", Self.trueText, expected: 0) { Benchmark.consume(try Swift.Bool.deserialize(events: &$0)) }
        }

        @Test
        func `Int.deserialize(events:) reads a number`() {
            Self.reading("Int.deserialize(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Int.deserialize(events: &$0)) }
        }

        @Test
        func `Int64.deserialize(events:) reads a number`() {
            Self.reading("Int64.deserialize(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Int64.deserialize(events: &$0)) }
        }

        @Test
        func `Double.deserialize(events:) reads a number`() {
            Self.reading("Double.deserialize(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Double.deserialize(events: &$0)) }
        }

        @Test
        func `Array.deserialize(events:) reads an array`() {
            Self.reading("Swift.Array.deserialize(events:)", Self.countsText, expected: 2) { Benchmark.consume(try [Swift.Int].deserialize(events: &$0)) }
        }

        @Test
        func `Dictionary.deserialize(events:) reads members`() {
            Self.reading("Dictionary.deserialize(events:)", Self.membersText, expected: 2) { Benchmark.consume(try [Swift.String: Swift.Int].deserialize(events: &$0)) }
        }

        @Test
        func `Optional.deserialize(events:) reads null`() {
            Self.reading("Optional.deserialize(events:)", Self.nullText, expected: 0) { Benchmark.consume(try Swift.Int?.deserialize(events: &$0)) }
        }

        @Test
        func `JSON.Span.Stream.init(_:depth:) starts at the first byte`() {
            Self.record("JSON.Span.Stream.init(_:depth:)", expected: 0) {
                let bytes = Self.trueText
                let span = bytes.span
                let events = JSON.Span.Stream(span, depth: 512)
                Benchmark.consume(events.position())
            }
        }

        @Test
        func `JSON.Span.Stream.isUnforkedAtPositionZero reads the state`() {
            Self.reading("JSON.Span.Stream.isUnforkedAtPositionZero", Self.trueText, expected: 0) { Benchmark.consume($0.isUnforkedAtPositionZero) }
        }

        @Test
        func `JSON.Span.Stream.next() reads a token`() {
            Self.reading("JSON.Span.Stream.next()", Self.trueText, expected: 0) { Benchmark.consume(try $0.next()) }
        }

        @Test
        func `JSON.Span.Stream.string() reads a string`() {
            Self.reading("JSON.Span.Stream.string()", Self.wordText, expected: 0) {
                _ = try $0.next()
                Benchmark.consume(try $0.string())
            }
        }

        @Test
        func `JSON.Span.Stream.number() reads a number`() {
            Self.reading("JSON.Span.Stream.number()", Self.numberText, expected: 0) {
                _ = try $0.next()
                Benchmark.consume(try $0.number())
            }
        }

        @Test
        func `JSON.Span.Stream.skip() skips a value`() {
            Self.reading("JSON.Span.Stream.skip()", Self.countsText, expected: 0) { try $0.skip() }
        }

        @Test
        func `JSON.Span.Stream.element(_:) finds an element`() {
            Self.reading("JSON.Span.Stream.element(_:)", Self.countsText, expected: 0) { Benchmark.consume(try $0.element(0)) }
        }

        @Test
        func `JSON.Span.Stream.key(_:) reads a key`() {
            Self.reading("JSON.Span.Stream.key(_:)", Self.membersText, expected: 0) { Benchmark.consume(try $0.key(0)) }
        }

        @Test
        func `JSON.Span.Stream.offset reads the offset`() {
            Self.reading("JSON.Span.Stream.offset", Self.trueText, expected: 0) { Benchmark.consume($0.offset) }
        }

        @Test
        func `JSON.Span.Stream.position() reads the position`() {
            Self.reading("JSON.Span.Stream.position()", Self.trueText, expected: 0) { Benchmark.consume($0.position()) }
        }

        @Test
        func `JSON.Span.Stream.peek() reads the next byte`() {
            Self.reading("JSON.Span.Stream.peek()", Self.trueText, expected: 0) { Benchmark.consume($0.peek()) }
        }

        @Test
        func `JSON.Span.Stream.expect(_:) reads the expected token`() {
            Self.reading("JSON.Span.Stream.expect(_:)", Self.trueText, expected: 0) { try $0.expect(.true) }
        }

        @Test
        func `JSON.Dictionary.serialize(_:into:) writes members`() {
            var buffer = Self.buffer()
            let coding = JSON.Dictionary(JSON.Number<Swift.Int>())
            let members: [Swift.String: Swift.Int] = ["a": 1]
            Self.record("JSON.Dictionary.serialize(_:into:)", expected: 1) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try coding.serialize(members, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Optional.serialize(_:into:) writes a value`() {
            var buffer = Self.buffer()
            let coding = JSON.Optional(JSON.Bool())
            Self.record("JSON.Optional.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try coding.serialize(true, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Optional.omits(_:) reads the value`() {
            let coding = JSON.Optional(JSON.Bool())
            Self.record("JSON.Optional.omits(_:)", expected: 0) { Benchmark.consume(coding.omits(nil)) }
        }

        @Test
        func `JSON.Coding.omits(_:) reads the value`() {
            Self.record("JSON.Coding.omits(_:)", expected: 0) { Benchmark.consume(JSON.Bool().omits(true)) }
        }

        @Test
        func `JSON.Raw.serialize(_:into:) writes a raw value`() {
            var buffer = Self.buffer()
            let coding = JSON.Raw<Mode, JSON.String>(JSON.String())
            Self.record("JSON.Raw.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try coding.serialize(Mode.on, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Raw.init(_:) keeps the underlying coding`() {
            Self.record("JSON.Raw.init(_:)", expected: 0) {
                Benchmark.consume(JSON.Raw<Mode, JSON.String>(JSON.String()))
            }
        }

        @Test
        func `JSON.Raw.shape reads the underlying shape`() {
            let coding = JSON.Raw<Mode, JSON.String>(JSON.String())
            Self.record("JSON.Raw.shape", expected: 0) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Coded.coder makes the raw coding`() {
            Self.record("JSON.Coded.coder", expected: 0) { Benchmark.consume(Mode.coder) }
        }

        @Test
        func `JSON.Object.init(_:) keeps its members`() {
            Self.record("JSON.Object.init(_:)", expected: 0) {
                Benchmark.consume(JSON.Object(JSON.Member("a", JSON.Bool()), JSON.Member("b", JSON.Bool())))
            }
        }

        @Test
        func `JSON.Array.shape reads the shape`() {
            let coding = JSON.Array(JSON.Number<Swift.Int>())
            Self.record("JSON.Array.shape", expected: 1) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Dictionary.shape reads the shape`() {
            let coding = JSON.Dictionary(JSON.Number<Swift.Int>())
            Self.record("JSON.Dictionary.shape", expected: 1) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Number.shape reads the shape`() {
            Self.record("JSON.Number.shape", expected: 0) { Benchmark.consume(JSON.Number<Swift.Int>().shape) }
        }

        @Test
        func `JSON.Object.shape reads the shape`() {
            Self.record("JSON.Object.shape", expected: 2) { Benchmark.consume(Self.entry.shape) }
        }

        @Test
        func `JSON.Optional.shape reads the shape`() {
            let coding = JSON.Optional(JSON.Bool())
            Self.record("JSON.Optional.shape", expected: 1) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Coding.shape reads the default shape`() {
            Self.record("JSON.Coding.shape", expected: 0) { Benchmark.consume(JSON.Tree().shape) }
        }

        @Test
        func `Bool.shape reads the shape`() {
            Self.record("Bool.shape", expected: 0) { Benchmark.consume(Swift.Bool.shape) }
        }

        @Test
        func `Bool.serialize(_:) makes a JSON value`() {
            Self.record("Bool.serialize(_:)", expected: 0) { do { Benchmark.consume(try Swift.Bool.serialize(true)) } catch {} }
        }

        @Test
        func `Bool.deserialize(_:) reads a JSON value`() {
            Self.record("Bool.deserialize(_:)", expected: 0) { do { Benchmark.consume(try Swift.Bool.deserialize(Self.trueJSON)) } catch {} }
        }

        @Test
        func `Map.Coder.shape reads the upstream shape`() {
            let coding = Map<Swift.Int, Swift.String, JSON.Error>.Coder(
                upstream: JSON.Number<Swift.Int>(),
                forward: { (value: consuming Swift.Int) throws(JSON.Error) -> Swift.String in "\(value)" },
                backward: { (_: borrowing Swift.String) throws(JSON.Error) -> Swift.Int in 0 }
            )
            Self.record("Map.Coder.shape", expected: 0) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Error.init(_:under:at:) wraps an error`() {
            // CEILING: The case that holds the place of an error is indirect: its box is the one allocation.
            Self.record("JSON.Error.init(_:under:at:)", expected: 1) {
                Benchmark.consume(JSON.Error(Self.mismatch, under: nil, at: Self.start))
            }
        }

        @Test
        func `JSON.Format.failure(_:under:) names the member of an error`() {
            // CEILING: The path's list of steps and the box of the indirect case are the two allocations.
            Self.record("JSON.Format.failure(_:under:)", expected: 2) {
                Benchmark.consume(JSON.Format.failure(Self.mismatch, under: .init("a")))
            }
        }

        @Test
        func `JSON.Format.name(_:) reads a short name`() {
            Self.reading("JSON.Format.name(_:)", Self.modeText, expected: 0) { Benchmark.consume(try JSON.Format.name(&$0)) }
        }

        @Test
        func `JSON.Error.Located.init(_:at:) keeps an offset`() {
            Self.reading("JSON.Error.Located.init(_:at:)", Self.trueText, expected: 0) {
                Benchmark.consume(JSON.Error.Located(JSON.Error.typeMismatch(expected: "a", got: "b"), at: $0.position().offset))
            }
        }

        @Test
        func `JSON.Error.Located.description writes the text`() {
            let error = JSON.Error.Located(JSON.Error.emptyInput, at: 1)
            // CEILING: The error's own text is short, so the text that joins the place to it is the one allocation.
            Self.record("JSON.Error.Located.description", expected: 1) {
                Benchmark.consume(error.description)
            }
        }

        @Test
        func `JSON.Coding.parse(_:) reads from text`() {
            Self.record("JSON.Coding.parse(_: Swift::String)", expected: 1) {
                do {
                    Benchmark.consume(try JSON.Bool().parse("true"))
                } catch {}
            }
        }

        @Test
        func `JSON.Coder.parse(_:) reads from a span of bytes`() {
            Self.record("JSON.Coder.parse(_:)", expected: 0) {
                let bytes = Self.trueText
                var span = bytes.span
                do {
                    Benchmark.consume(try JSON.Coder().parse(&span))
                } catch {}
            }
        }

        @Test
        func `JSON.Parse.callAsFunction(_:) reads text`() {
            Self.record("JSON.Parse.callAsFunction(_: Swift::String)", expected: 0) { do { Benchmark.consume(try JSON.parse("true")) } catch {} }
        }

        @Test
        func `JSON.Parse.callAsFunction(_:) reads bytes`() {
            let parse = JSON.parse
            Self.record("JSON.Parse.callAsFunction(_: Bytes)", expected: 0) { do { Benchmark.consume(try parse(Self.trueText)) } catch {} }
        }

        @Test
        func `JSON.Parse.prepared(depth:) makes the options`() {
            let parse = JSON.parse
            Self.record("JSON.Parse.prepared(depth:)", expected: 0) { Benchmark.consume(parse.prepared()) }
        }

        @Test
        func `JSON.Parse.located(depth:) makes the options`() {
            let parse = JSON.parse
            Self.record("JSON.Parse.located(depth:)", expected: 0) { Benchmark.consume(parse.located()) }
        }

        @Test
        func `JSON.Prepared.parse(_:) reads text`() {
            let prepared = JSON.parse.prepared()
            Self.record("JSON.Prepared.parse(_: Swift::String)", expected: 0) { do { Benchmark.consume(try prepared.parse("true")) } catch {} }
        }

        @Test
        func `JSON.Prepared.parse(_:) reads bytes`() {
            let prepared = JSON.parse.prepared()
            Self.record("JSON.Prepared.parse(_: Bytes)", expected: 0) { do { Benchmark.consume(try prepared.parse(Self.trueText)) } catch {} }
        }

        @Test
        func `JSON.Located.parse(_:) reads text`() {
            let located = JSON.parse.located()
            Self.record("JSON.Located.parse(_: Swift::String)", expected: 0) { do { Benchmark.consume(try located.parse("true")) } catch {} }
        }

        @Test
        func `JSON.Located.parse(_:) reads bytes`() {
            let located = JSON.parse.located()
            Self.record("JSON.Located.parse(_: Bytes)", expected: 0) { do { Benchmark.consume(try located.parse(Self.trueText)) } catch {} }
        }

        @Test
        func `JSON.Coded.init(jsonBytes:) reads bytes`() {
            Self.record("JSON.Coded.init(jsonBytes:)", expected: 0) { do { Benchmark.consume(try Swift.Int(jsonBytes: Self.numberText)) } catch {} }
        }

        @Test
        func `JSON.Coded.from(eventDecodingJsonBytes:) reads bytes by events`() {
            Self.record("JSON.Coded.from(eventDecodingJsonBytes:)", expected: 0) {
                do {
                    Benchmark.consume(try Swift.Int.from(eventDecodingJsonBytes: Self.numberText))
                } catch {}
            }
        }

        @Test
        func `JSON.ND.lines(_:) splits lines`() {
            Self.record("JSON.ND.lines(_:)", expected: 1) { Benchmark.consume(JSON.ND.lines(Self.linesText)) }
        }

        @Test
        func `JSON.number(_:) makes a number`() {
            Self.record("JSON.number(_: some BinaryInteger)", expected: 0) { Benchmark.consume(JSON.number(2)) }
        }

        @Test
        func `Int.parse(events:) reads an integer`() {
            Self.reading("Int.parse(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Int.parse(events: &$0)) }
        }

        @Test
        func `Int64.parse(events:) reads an integer`() {
            Self.reading("Int64.parse(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Int64.parse(events: &$0)) }
        }

        @Test
        func `Double.parse(events:) reads a number`() {
            Self.reading("Double.parse(events:)", Self.numberText, expected: 0) { Benchmark.consume(try Swift.Double.parse(events: &$0)) }
        }

        @Test
        func `JSON.Dictionary.init(key:value:) keeps its codings`() {
            Self.record("JSON.Dictionary.init(key:value:)", expected: 0) {
                Benchmark.consume(JSON.Dictionary(key: JSON.String(), value: JSON.Number<Swift.Int>()))
            }
        }

        @Test
        func `JSON.Set.init(_:) keeps its element`() {
            Self.record("JSON.Set.init(_:)", expected: 0) { Benchmark.consume(JSON.Set(JSON.Number<Swift.Int>())) }
        }

        @Test
        func `JSON.Set.shape reads the shape`() {
            let coding = JSON.Set(JSON.Number<Swift.Int>())
            Self.record("JSON.Set.shape", expected: 1) { Benchmark.consume(coding.shape) }
        }

        @Test
        func `JSON.Set.parse(_:) reads a set`() {
            let coding = JSON.Set(JSON.Number<Swift.Int>())
            Self.reading("JSON.Set.parse(_:)", Self.countsText, expected: 2) { Benchmark.consume(try coding.parse(&$0)) }
        }

        @Test
        func `JSON.Set.serialize(_:into:) writes a set`() {
            let coding = JSON.Set(JSON.Number<Swift.Int>())
            let value: Swift.Set<Swift.Int> = [1, 2]
            Self.record("JSON.Set.serialize(_:into:)", expected: 4) {
                var buffer: [Swift.UInt8] = []
                do { try coding.serialize(value, into: &buffer) } catch {}
                Benchmark.consume(buffer)
            }
        }
    }
#endif
