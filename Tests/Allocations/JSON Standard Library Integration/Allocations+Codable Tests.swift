#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import JSON
    import JSON_Standard_Library_Integration
    import Testing

    private enum Kind: Swift.String, Codable {
        case note
    }

    private struct Body: Codable {
        let text: Swift.String
    }

    private struct Line: Codable {
        let kind: Kind
        let body: Body
    }

    extension Allocations {
        static let one = JSON.number(1)
        private static let line = Line(kind: .note, body: Body(text: "a"))
        private static let lineText: [Byte] = [Byte](utf8: #"{"kind":"note","body":{"text":"a"}}"#)

        @Test
        func `JSON.init(encoding:) makes the encoder's shared node`() {
            Self.record("JSON.init(encoding:)", expected: 1) {
                do {
                    Benchmark.consume(try JSON(encoding: 1))
                } catch {}
            }
        }

        @Test
        func `JSON.encode(_:options:) keeps the encoders of nested values unboxed`() {
            Self.record("JSON.encode(_:options:)", expected: 19) {
                do {
                    Benchmark.consume(try JSON.encode(Self.line))
                } catch {}
            }
        }

        @Test
        func `JSON.decode(_:) boxes the decoder that Decodable's initializer takes`() {
            Self.record("JSON.decode(_:)", expected: 1) {
                do {
                    Benchmark.consume(try Self.one.decode(Int.self))
                } catch {}
            }
        }

        @Test
        func `JSON.decode(_:from:) keeps the decoders of nested values unboxed`() {
            Self.record("JSON.decode(_:from:)", expected: 18) {
                do {
                    Benchmark.consume(try JSON.decode(Line.self, from: Self.lineText))
                } catch {}
            }
        }

        @Test
        func `JSON.Conformance.json(_:) makes the encoder's shared node`() {
            Self.record("JSON.Conformance.json(_:)", expected: 1) {
                do {
                    Benchmark.consume(try JSON.Conformance<Int>().json(1))
                } catch {}
            }
        }

        @Test
        func `JSON.Conformance.serialize(_:into:) writes the member without a document around it`() {
            Self.record("JSON.Conformance.serialize(_:into:)", expected: 2) {
                do {
                    var buffer: [UInt8] = []
                    try JSON.Conformance<Int>().serialize(1, into: &buffer)
                    Benchmark.consume(buffer)
                } catch {}
            }
        }

        @Test
        func `JSON.Conformance.parse(json:) boxes the decoder that Decodable's initializer takes`() {
            Self.record("JSON.Conformance.parse(json:)", expected: 1) {
                do {
                    Benchmark.consume(try JSON.Conformance<Int>().parse(json: Self.one))
                } catch {}
            }
        }

        @Test
        func `JSON.Conformance.parse(_:) reads the member's own text`() {
            Self.record("JSON.Conformance.parse(_:)", expected: 19) {
                let bytes = Self.lineText
                let span = bytes.span
                var events = JSON.Span.Stream(span)
                do {
                    Benchmark.consume(try JSON.Conformance<Line>().parse(&events))
                } catch {}
            }
        }
    }
#endif
