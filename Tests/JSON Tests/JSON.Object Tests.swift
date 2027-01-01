#if Macros
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    enum `JSON.Object Tests` {}

    extension `JSON.Object Tests`.Box {
        @Coded
        struct Slot: Equatable, Sendable {
            var value: Value
        }
    }

    extension `JSON.Object Tests` {
        @Coded
        struct Entry: Equatable, Sendable {
            var id: String
            var count: Int
            @Absent(false) var active: Bool
            var note: String?
            var tags: [String]
        }

        @Coded
        struct Single: Equatable, Sendable {
            var value: String
        }

        @Coded
        struct Empty: Equatable, Sendable {}

        @Coded
        public struct Measure: Equatable, Sendable {
            public var count: Int64
            public var ratio: Double
        }

        @Coded
        struct Nested: Equatable, Sendable {
            var inner: Single
            var items: [Single]
            var last: Single?
        }

        @Coded
        struct Tally: Equatable, Sendable {
            var count: Cardinal
            var limit: Cardinal?
        }

        @Coded
        struct Box<Value: JSON.Coded & Equatable & Sendable>: Equatable, Sendable {
            var items: [Value]
            var last: Value?
        }

        struct Pair: Equatable, Sendable {
            var a: String
            var b: Int
        }

        @Suite
        struct Test {
            @Test
            func `A record's coder gives its keys, their shapes and which are required`() {
                #expect(
                    Entry.coder.shape
                        == .object([
                            JSON.Shape.Member(key: "id", shape: .string, isRequired: true),
                            JSON.Shape.Member(key: "count", shape: .integer, isRequired: true),
                            JSON.Shape.Member(key: "active", shape: .boolean, isRequired: false),
                            JSON.Shape.Member(key: "note", shape: .optional(.string), isRequired: false),
                            JSON.Shape.Member(key: "tags", shape: .array(.string), isRequired: true),
                        ])
                )
                #expect(Measure.coder.shape == .object([.init(key: "count", shape: .integer, isRequired: true), .init(key: "ratio", shape: .number, isRequired: true)]))
                #expect(
                    Nested.coder.shape
                        == .object([
                            .init(key: "inner", shape: Single.coder.shape, isRequired: true),
                            .init(key: "items", shape: .array(Single.coder.shape), isRequired: true),
                            .init(key: "last", shape: .optional(Single.coder.shape), isRequired: false),
                        ])
                )
                #expect(Empty.coder.shape == .object([]))
            }

            @Test(arguments: [
                #"{"value":"a","x":]}"#, #"{"value":"a","x":[1 2,,}]}"#, #"{"value":"a","x":[01]}"#, #"{"value":"a","x":[{[{]}]}]}"#,
                #"{"value":"a","x":["\uDEAD"]}"#, #"{"value":"a","x":1e400}"#,
            ])
            func `An unknown key's value is checked for the whole grammar`(_ text: String) {
                #expect(throws: JSON.Error.self) { try Single.coder.parse(text) }
            }

            @Test
            func `An octet outside a string in an unknown key's value is refused`() {
                let bytes = [Byte](utf8: #"{"value":"a","x":["#) + [Byte(bitPattern: 0xFF)] + [Byte](utf8: "]}")
                #expect(throws: JSON.Error.self) { try Single.coder.parse(bytes.span) }
            }

            @Test
            func `Keys are read in any order, unknown keys are skipped, absent keys take their stated value`() throws {
                let entry = try Entry.coder.parse(#"{"extra":[1,2,{"a":true}],"tags":["a","b"],"id":"u-1","count":42}"#)
                #expect(entry == Entry(id: "u-1", count: 42, active: false, note: nil, tags: ["a", "b"]))
            }

            @Test
            func `Members are written in declared order`() throws {
                let entry = Entry(id: "u-2", count: 7, active: true, note: "a \"b\"\nc", tags: ["x", "y"])
                let text = String(decoding: try Entry.coder.serialize(entry), as: UTF8.self)
                #expect(text == #"{"id":"u-2","count":7,"active":true,"note":"a \"b\"\nc","tags":["x","y"]}"#)
                #expect(try Entry.coder.parse(text) == entry)
            }

            @Test
            func `A key without a stated absent value is required`() {
                do throws(JSON.Error) {
                    _ = try Entry.coder.parse(#"{"id":"u-1"}"#)
                    Issue.record("a record without its required key was read")
                } catch {
                    #expect(error.cause == .missingKey("count"))
                }
            }

            @Test
            func `A failure says the path from the root and the byte where the reader stopped`() {
                do throws(JSON.Error) {
                    _ = try Entry.coder.parse(#"{"id":"u","count":1,"tags":["a",7]}"#)
                    Issue.record("a number was read as a string")
                } catch {
                    guard case .at(let path, let position, _) = error else {
                        Issue.record("the failure has no place: \(error)")
                        return
                    }
                    #expect(path == JSON.Path([.member("tags"), .index(1)]))
                    #expect("\(path)" == "tags[1]")
                    #expect(position.map { "\($0.offset)" } == "32")
                    #expect("\(error)".hasPrefix("at tags[1], byte 32: "))
                    #expect(error.cause != error)
                }
                do throws(JSON.Error) {
                    _ = try Entry.coder.parse(#"{"id":"u"}"#)
                    Issue.record("a record without its required key was read")
                } catch {
                    guard case .at(let path, _, let cause) = error else {
                        Issue.record("the failure has no place: \(error)")
                        return
                    }
                    #expect(path == JSON.Path())
                    #expect(cause == .missingKey("count"))
                }
            }

            @Test
            func `Text after the value is refused`() {
                #expect(throws: JSON.Error.self) {
                    _ = try Single.coder.parse(#"{"value":"a"} x"#)
                }
            }

            @Test
            func `An object or array that is not closed is refused`() {
                #expect(throws: JSON.Error.self) {
                    _ = try Single.coder.parse(#"{"value":"a""#)
                }
                #expect(throws: JSON.Error.self) {
                    _ = try Entry.coder.parse(#"{"id":"u","count":1,"tags":["a""#)
                }
                #expect(throws: JSON.Error.self) {
                    _ = try Entry.coder.parse(#"{"id":"u","count":1,"tags":["a"}"#)
                }
            }

            @Test
            func `A record without members is the empty object`() throws {
                #expect(String(decoding: try Empty.coder.serialize(Empty()), as: UTF8.self) == "{}")
                #expect(try Empty.coder.parse(#"{"a":1}"#) == Empty())
            }

            @Test
            func `A public record codes its numbers`() throws {
                let measure = Measure(count: 9_007_199_254_740_993, ratio: 0.5)
                let text = String(decoding: try Measure.coder.serialize(measure), as: UTF8.self)
                #expect(try Measure.coder.parse(text) == measure)
                #expect((text == #"{"count":9007199254740993,"ratio":0.5}"#))
            }

            @Test
            func `A number that is not finite is refused on writing`() {
                #expect(throws: JSON.Error.self) {
                    _ = try Measure.coder.serialize(Measure(count: 0, ratio: .nan))
                }
                #expect(throws: JSON.Error.self) {
                    _ = try Measure.coder.serialize(Measure(count: 0, ratio: -.infinity))
                }
            }

            @Test
            func `A nested record is written by its own coder`() throws {
                let nested = Nested(inner: Single(value: "one"), items: [Single(value: "two")], last: nil)
                let text = String(decoding: try Nested.coder.serialize(nested), as: UTF8.self)
                #expect(text == #"{"inner":{"value":"one"},"items":[{"value":"two"}],"last":null}"#)
                #expect(try Nested.coder.parse(text) == nested)
                #expect(try Nested.coder.parse(#"{"items":[],"inner":{"value":"one"}}"#).last == nil)
            }

            @Test
            func `A coded record is written as a tree and read back from it`() throws {
                let nested = Nested(inner: Single(value: "one"), items: [], last: Single(value: "z"))
                #expect(try Nested.serialize(nested)["inner"]["value"] == "one")
                #expect(try Nested.deserialize(Nested.serialize(nested)) == nested)
                #expect(try Nested.serialize(nested) == (JSON.parse(String(decoding: Nested.coder.serialize(nested), as: UTF8.self))))
            }

            @Test
            func `A generic record is coded with its parameters`() throws {
                let box = Box(items: [Single(value: "a")], last: Single(value: "b"))
                let text = #"{"items":[{"value":"a"}],"last":{"value":"b"}}"#
                #expect(String(decoding: try Box<Single>.coder.serialize(box), as: UTF8.self) == text)
                #expect(try Box<Single>.coder.parse(text) == box)
            }

            @Test
            func `A count is coded as a whole number from 0`() throws {
                let tally = Tally(count: 3, limit: nil)
                #expect(
                    Tally.coder.shape
                        == .object([
                            JSON.Shape.Member(key: "count", shape: .integer, isRequired: true),
                            JSON.Shape.Member(key: "limit", shape: .optional(.integer), isRequired: false),
                        ])
                )
                #expect(String(decoding: try Tally.coder.serialize(tally), as: UTF8.self) == #"{"count":3,"limit":null}"#)
                #expect(try Tally.coder.parse(#"{"count":3}"#) == tally)
                #expect(try Cardinal.coder.parse("18446744073709551615") == Cardinal.max)
                #expect(throws: JSON.Error.self) { try Tally.coder.parse(#"{"count":-1}"#) }
                #expect(throws: JSON.Error.self) { try Tally.coder.parse(#"{"count":1.5}"#) }
            }

            @Test
            func `A record nested in a generic record is coded`() throws {
                let slot = Box<Single>.Slot(value: Single(value: "a"))
                let text = #"{"value":{"value":"a"}}"#
                #expect(String(decoding: try Box<Single>.Slot.coder.serialize(slot), as: UTF8.self) == text)
                #expect(try Box<Single>.Slot.coder.parse(text) == slot)
            }

            @Test
            func `A record coder is written by hand over an object coder`() throws {
                let coder = Pair.Coder()
                let pair = try coder.parse(#"{"a":"hi"}"#)
                #expect(pair == Pair(a: "hi", b: 99))
                #expect(String(decoding: try coder.serialize(pair), as: UTF8.self) == #"{"a":"hi","b":99}"#)
            }
        }
    }

    extension `JSON.Object Tests`.Pair {
        struct Coder: JSON.Coding {
            let object = JSON.Object(
                JSON.Member("a", JSON.String()),
                JSON.Member("b", JSON.Number<Int>(), absent: 99)
            )

            func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> `JSON.Object Tests`.Pair {
                let output = try object.parse(&input)
                return .init(a: output.0, b: output.1)
            }

            func serialize(_ output: borrowing `JSON.Object Tests`.Pair, into buffer: inout [UInt8]) throws(JSON.Error) {
                try object.serialize((output.a, output.b), into: &buffer)
            }
        }
    }
#endif
