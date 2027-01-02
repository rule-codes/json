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
            Self.record("JSON.encode(_:options:)", expected: 17) {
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
    }
#endif
