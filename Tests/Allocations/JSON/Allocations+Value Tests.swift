#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_8259
    import JSON
    import Testing

    private enum Tone: Swift.String, Swift.CaseIterable, Swift.LosslessStringConvertible {
        case warm
        case cool

        init?(_ description: Swift.String) { self.init(rawValue: description) }

        var description: Swift.String { rawValue }
    }

    private struct Leaf: JSON.Treed {
        init(tree: JSON) throws(JSON.Error) {}

        func tree() throws(JSON.Error) -> JSON { .null }
    }

    extension Allocations {
        static let choice = JSON.Choice<Swift.Int>(Self.three)
        static let members: [Swift.String: Swift.Bool] = ["a": true]
        static let flags: [Swift.Bool] = [true]
        static let elements: [JSON] = [JSON.null]
        static let pairs: [(Swift.String, JSON)] = [("a", JSON.null)]

        @Test
        func `JSON.Choice.shape writes the names of its values`() {
            Self.record("JSON.Choice.shape", expected: 1) { Benchmark.consume(Self.choice.shape) }
        }

        @Test
        func `JSON.Choice.serialize(_:into:) writes a value into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Choice.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try Self.choice.serialize(1, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Coder.serialize(_:into:) writes a value into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Coder.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try JSON.Coder().serialize(IETF.RFC.`8259`.Value.null, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Encode.encode(_:into:options:) writes a value into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Encode.encode(_:into:options:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(JSON.Encode.encode(IETF.RFC.`8259`.Value.null, into: &buffer))
            }
        }

        @Test
        func `JSON.Tree.serialize(_:into:) writes a value into a buffer that has room`() {
            var buffer = Self.buffer()
            Self.record("JSON.Tree.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    Benchmark.consume(try JSON.Tree().serialize(JSON.null, into: &buffer))
                } catch {}
            }
        }

        @Test
        func `JSON.Decode.parse(_:depth:) reads a collection of bytes`() {
            Self.record("JSON.Decode.parse(_: C, depth: Cardinal)", expected: 0) {
                do {
                    Benchmark.consume(try JSON.Decode.parse(Self.trueText))
                } catch {}
            }
        }

        @Test
        func `JSON.array(_:) owns the array it takes`() {
            Self.record("JSON.array(_:)", expected: 1) { Benchmark.consume(JSON.array(Self.elements)) }
        }

        @Test
        func `JSON.object(_:) owns the members it takes`() {
            Self.record("JSON.object(_:)", expected: 1) { Benchmark.consume(JSON.object(Self.pairs)) }
        }

        @Test
        func `JSON.init(arrayLiteral:) owns the array it takes`() {
            Self.record("JSON.init(arrayLiteral:)", expected: 1) { Benchmark.consume(JSON(arrayLiteral: JSON.null)) }
        }

        @Test
        func `JSON.init(dictionaryLiteral:) owns the members it takes`() {
            Self.record("JSON.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(JSON(dictionaryLiteral: ("a", JSON.null)))
            }
        }

        @Test
        func `Swift.Array.shape owns the shape of its element`() {
            Self.record("Swift.Array.shape", expected: 1) { Benchmark.consume([Swift.Bool].shape) }
        }

        @Test
        func `Swift.Array.serialize(_:) owns the array it makes`() {
            Self.record("Swift.Array.serialize(_:)", expected: 1) { do { Benchmark.consume(try [Swift.Bool].serialize(Self.flags)) } catch {} }
        }

        @Test
        func `Dictionary.shape owns the shape of its value`() {
            Self.record("Dictionary.shape", expected: 1) { Benchmark.consume([Swift.String: Swift.Bool].shape) }
        }

        @Test
        func `Dictionary.serialize(_:) owns the members it makes`() {
            Self.record("Dictionary.serialize(_:)", expected: 1) { do { Benchmark.consume(try [Swift.String: Swift.Bool].serialize(Self.members)) } catch {} }
        }

        @Test
        func `Optional.shape owns the shape of its wrapped value`() {
            Self.record("Optional.shape", expected: 1) { Benchmark.consume(Swift.Bool?.shape) }
        }

        @Test
        func `JSON.Array.shape(in:) owns the shape it holds`() {
            let coding = JSON.Array(JSON.Bool())
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Array.shape(in:)", expected: 1) { Benchmark.consume(coding.shape(in: &trail)) }
        }

        @Test
        func `JSON.Set.shape(in:) owns the shape it holds`() {
            let coding = JSON.Set(JSON.Bool())
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Set.shape(in:)", expected: 1) { Benchmark.consume(coding.shape(in: &trail)) }
        }

        @Test
        func `JSON.Dictionary.shape(in:) owns the shape it holds`() {
            let coding = JSON.Dictionary(JSON.Bool())
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Dictionary.shape(in:)", expected: 1) { Benchmark.consume(coding.shape(in: &trail)) }
        }

        @Test
        func `JSON.Optional.shape(in:) owns the shape it holds`() {
            let coding = JSON.Optional(JSON.Bool())
            var trail = JSON.Shape.Trail()
            Self.record("JSON.Optional.shape(in:)", expected: 1) { Benchmark.consume(coding.shape(in: &trail)) }
        }

        @Test
        func `JSON.Shape.Trail.record(_:named:members:) owns the shape of the members`() {
            var trail = JSON.Shape.Trail()
            _ = trail.record(Tone.self, named: "Tone") { _ in [] }
            Self.record("JSON.Shape.Trail.record(_:named:members:)", expected: 1) {
                Benchmark.consume(trail.record(Tone.self, named: "Tone") { _ in [] })
            }
        }

        @Test
        func `JSON.Shape.Trail.union(_:named:names:members:) owns the shape of its cases`() {
            var trail = JSON.Shape.Trail()
            _ = trail.union(Tone.self, named: "Tone", names: ["warm"]) { _ in [] }
            // CEILING: The returned shape owns what it holds.
            Self.record("JSON.Shape.Trail.union(_:named:names:members:)", expected: 1) {
                Benchmark.consume(trail.union(Tone.self, named: "Tone", names: ["warm"]) { _ in [] })
            }
        }

        @Test
        func `JSON.Treed.coder codes a value through its tree`() {
            Self.record("JSON.Treed.coder", expected: 0) { Benchmark.consume(Leaf.coder) }
        }

        @Test
        func `JSON.Choice.init() lists the cases of its value`() {
            Self.record("JSON.Choice.init()", expected: 0) { Benchmark.consume(JSON.Choice<Tone>()) }
        }
    }
#endif
