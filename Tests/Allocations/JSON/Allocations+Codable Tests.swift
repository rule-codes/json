#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import JSON
    import JSON_Standard_Library_Integration
    import Testing

    extension Allocations {
        static let one = JSON.number(1)

        @Test
        func `JSON.init(encoding:) makes the encoder's shared node`() {
            Self.record("JSON.init(encoding:)", expected: 1) {
                do {
                    Benchmark.consume(try JSON(encoding: 1))
                } catch {}
            }
        }

        @Test
        func `JSON.encode(_:options:) makes the encoder's shared node and the bytes it returns`() {
            Self.record("JSON.encode(_:options:)", expected: 2) {
                do {
                    Benchmark.consume(try JSON.encode(1))
                } catch {}
            }
        }

        @Test
        func `JSON.decode(_:) boxes the decoder that Decodable's initializer takes`() {
            Self.record("JSON.decode(_:)", expected: 1) {
                do {
                    Benchmark.consume(try Self.one.decode())
                } catch {}
            }
        }
    }
#endif
