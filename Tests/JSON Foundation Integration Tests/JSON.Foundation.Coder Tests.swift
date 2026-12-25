#if Foundation
    import JSON
    import Testing

    @testable import JSON_Foundation_Integration

    enum `JSON.Foundation Tests` {}

    extension `JSON.Foundation Tests` {
        @Suite
        struct Test {
            @Test
            func `default codec preserves Foundation wire format and consumes input`() throws {
                let coder = JSON.Foundation.Coder<[String: String]>()

                let parsed = try Fixture.parse(coder, #"{"value":"blob"}"#)

                #expect(parsed.value == ["value": "blob"])
                #expect(parsed.remaining == 0)

                let output = try Fixture.serialize(coder, parsed.value)
                #expect(output == Array(#"{"value":"blob"}"#.utf8))
            }

            @Test
            func `decode failure has the typed owner error`() {
                let coder = JSON.Foundation.Coder<[String: String]>()

                do throws(JSON.Foundation.Error) {
                    _ = try Fixture.parse(coder, "{")
                    Issue.record("Expected malformed JSON to fail")
                } catch {
                    guard case .decoding(.dataCorrupted) = error else {
                        Issue.record("Expected corrupted data, got \(error)")
                        return
                    }
                }
            }

            @Test
            func `encode failure has the typed owner error`() {
                let coder = JSON.Foundation.Coder<Double>()

                do throws(JSON.Foundation.Error) {
                    _ = try Fixture.serialize(coder, .nan)
                    Issue.record("Expected nonconforming floating-point value to fail")
                } catch {
                    guard case .encoding(.invalidValue) = error else {
                        Issue.record("Expected an invalid value, got \(error)")
                        return
                    }
                }
            }
        }
    }
#endif
