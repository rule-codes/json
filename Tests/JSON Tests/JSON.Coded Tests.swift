import Testing

@testable import JSON

#if Macros
    import Coder_Macros
    import JSON_Macros
#endif

enum `JSON.Coded Tests` {}

extension `JSON.Coded Tests` {
    @Suite
    struct Test {

        @Test
        func `String round-trips via from eventDecodingJsonBytes`() throws {
            let bytes: [Byte] = #""hello world""#.utf8.map(Byte.init(bitPattern:))
            let result = try String.from(eventDecodingJsonBytes: bytes)
            #expect(result == "hello world")
        }

        @Test
        func `Int round-trips via from eventDecodingJsonBytes`() throws {
            let bytes: [Byte] = "42".utf8.map(Byte.init(bitPattern:))
            let result = try Int.from(eventDecodingJsonBytes: bytes)
            #expect(result == 42)
        }

        @Test
        func `Int64 round-trips via from eventDecodingJsonBytes`() throws {
            let bytes: [Byte] = "9223372036854775807".utf8.map(Byte.init(bitPattern:))
            let result = try Int64.from(eventDecodingJsonBytes: bytes)
            #expect(result == 9_223_372_036_854_775_807)
        }

        @Test
        func `Double round-trips via from eventDecodingJsonBytes`() throws {
            let bytes: [Byte] = "3.14159".utf8.map(Byte.init(bitPattern:))
            let result = try Double.from(eventDecodingJsonBytes: bytes)
            #expect(result == 3.14159)
        }

        @Test
        func `Bool true round-trips via event-grain`() throws {
            let bytes: [Byte] = "true".utf8.map(Byte.init(bitPattern:))
            let result = try Bool.from(eventDecodingJsonBytes: bytes)
            #expect(result == true)
        }

        @Test
        func `Bool false round-trips via event-grain`() throws {
            let bytes: [Byte] = "false".utf8.map(Byte.init(bitPattern:))
            let result = try Bool.from(eventDecodingJsonBytes: bytes)
            #expect(result == false)
        }

        @Test
        func `Optional nil round-trips via event-grain`() throws {
            let bytes: [Byte] = "null".utf8.map(Byte.init(bitPattern:))
            let result: Int? = try Int?.from(eventDecodingJsonBytes: bytes)
            #expect(result == nil)
        }

        @Test
        func `Optional value round-trips via event-grain`() throws {
            let bytes: [Byte] = "42".utf8.map(Byte.init(bitPattern:))
            let result: Int? = try Int?.from(eventDecodingJsonBytes: bytes)
            #expect(result == 42)
        }

        @Test
        func `Array of Int round-trips via event-grain`() throws {
            let bytes: [Byte] = "[1,2,3,4,5]".utf8.map(Byte.init(bitPattern:))
            let result: [Int] = try [Int].from(eventDecodingJsonBytes: bytes)
            #expect(result == [1, 2, 3, 4, 5])
        }

        @Test
        func `Empty array round-trips via event-grain`() throws {
            let bytes: [Byte] = "[]".utf8.map(Byte.init(bitPattern:))
            let result: [Int] = try [Int].from(eventDecodingJsonBytes: bytes)
            #expect(result.isEmpty)
        }

        @Test
        func `Array of String round-trips via event-grain`() throws {
            let bytes: [Byte] = #"["a","b","c"]"#.utf8.map(Byte.init(bitPattern:))
            let result: [String] = try [String].from(eventDecodingJsonBytes: bytes)
            #expect(result == ["a", "b", "c"])
        }

        @Test
        func `Dictionary of String Int round-trips via event-grain`() throws {
            let bytes: [Byte] = #"{"a":1,"b":2,"c":3}"#.utf8.map(Byte.init(bitPattern:))
            let result: [String: Int] = try [String: Int].from(eventDecodingJsonBytes: bytes)
            #expect(result["a"] == 1)
            #expect(result["b"] == 2)
            #expect(result["c"] == 3)
            #expect(result.count == 3)
        }

        @Test
        func `Empty dictionary round-trips via event-grain`() throws {
            let bytes: [Byte] = "{}".utf8.map(Byte.init(bitPattern:))
            let result: [String: Int] = try [String: Int].from(eventDecodingJsonBytes: bytes)
            #expect(result.isEmpty)
        }

        @Test
        func `Nested Array of Array round-trips via event-grain`() throws {
            let bytes: [Byte] = "[[1,2],[3,4],[5,6]]".utf8.map(Byte.init(bitPattern:))
            let result: [[Int]] = try [[Int]].from(eventDecodingJsonBytes: bytes)
            #expect(result == [[1, 2], [3, 4], [5, 6]])
        }

        @Test
        func `JSON itself round-trips via event-grain`() throws {
            let bytes: [Byte] = #"{"key":"value","number":42}"#.utf8.map(Byte.init(bitPattern:))
            let result = try JSON.from(eventDecodingJsonBytes: bytes)
            #expect(String(result["key"]) == "value")
            #expect(Int(result["number"]) == 42)
        }

        @Test
        func `Event path refuses content after the value`() {
            let bytes: [Byte] = "42 x".utf8.map(Byte.init(bitPattern:))
            #expect {
                try Int.from(eventDecodingJsonBytes: bytes)
            } throws: { error in
                guard case JSON.Error.invalidSyntax(let message, _) = error else { return false }
                return message == "Trailing content after JSON value"
            }
        }

        @Test
        func `Event path refuses a second value`() {
            let bytes: [Byte] = "42 43".utf8.map(Byte.init(bitPattern:))
            #expect(throws: JSON.Error.self) {
                try Int.from(eventDecodingJsonBytes: bytes)
            }
        }

        @Test
        func `Event path accepts trailing whitespace`() throws {
            let bytes: [Byte] = "[1, 2] \n\t".utf8.map(Byte.init(bitPattern:))
            #expect(try [Int].from(eventDecodingJsonBytes: bytes) == [1, 2])
        }

        struct Record: JSON.Coded {
            let name: String

            static var coder: Record.Coder { Record.Coder() }
        }

        @Test
        func `Opt-in event-grain reads only declared fields`() throws {
            let input = #"{"name":"Alice","age":30,"extra":[1,2,3,{"nested":true}],"ignored":"x"}"#
            let bytes: [Byte] = input.utf8.map(Byte.init(bitPattern:))

            let result = try Record.from(eventDecodingJsonBytes: bytes)
            #expect(result.name == "Alice")
        }

        @Test
        func `Opt-in event-grain handles missing declared field`() throws {
            let input = #"{"age":30,"extra":[1,2,3]}"#
            let bytes: [Byte] = input.utf8.map(Byte.init(bitPattern:))

            let thrown = #expect(throws: JSON.Error.self) {
                _ = try Record.from(eventDecodingJsonBytes: bytes)
            }
            guard case .missingKey(let key) = thrown else {
                Issue.record("Wrong error: \(String(describing: thrown))")
                return
            }
            #expect(key == "name")
        }

        @Test
        func `from eventDecodingJsonBytes works with contiguous ArraySlice`() throws {
            let bytes: [Byte] = "42".utf8.map(Byte.init(bitPattern:))
            let slice = bytes[0..<2]
            let result = try Int.from(eventDecodingJsonBytes: slice)
            #expect(result == 42)
        }

        @Test
        func `from eventDecodingJsonBytes works with ContiguousArray`() throws {
            let bytes = ContiguousArray<Byte>("42".utf8.map(Byte.init(bitPattern:)))
            let result = try Int.from(eventDecodingJsonBytes: bytes)
            #expect(result == 42)
        }

    }
}

extension `JSON.Coded Tests`.Test.Record {
    struct Coder: JSON.Coding {
        typealias Input = JSON.Span.Stream
        typealias Output = `JSON.Coded Tests`.Test.Record
        typealias Buffer = [UInt8]
        typealias Failure = JSON.Error

        func serialize(
            _ output: borrowing `JSON.Coded Tests`.Test.Record,
            into buffer: inout [UInt8]
        ) throws(JSON.Error) {
            JSON.Encode.encode(JSON(["name": .string(output.name)]).value, into: &buffer)
        }

        func parse(
            _ events: inout JSON.Span.Stream
        ) throws(JSON.Error) -> `JSON.Coded Tests`.Test.Record {
            try events.expect(.objectStart)
            var name: String? = nil
            while let token = try events.next() {
                if token == .objectEnd { break }
                guard token == .string else {
                    if token == .comma { continue }
                    throw .invalidSyntax(message: "expected key", location: events.position().location)
                }
                let key = try events.string()
                try events.expect(.colon)
                switch key {
                case "name":
                    name = try String.coder.parse(&events)

                default:
                    try events.skip()
                }
            }
            guard let name else {
                throw .missingKey("name")
            }
            return `JSON.Coded Tests`.Test.Record(name: name)
        }
    }
}

#if Macros
    extension `JSON.Coded Tests` {
        @Coded(nulls: .omitted)
        struct Wide: Equatable, Sendable {
            var p1: String
            var p2: String?
            var p3: String?
            var p4: String?
            var p5: String?
            var p6: String?
            var p7: String?
            var p8: String?
            var p9: String?
            var p10: String?
            var p11: String?
            var p12: String?
            var p13: String?
            var p14: String?
            var p15: String?
            var p16: String?
            var p17: String?
            var p18: String?
            var p19: String?
            var p20: String?
            var p21: String?
            var p22: String?
            var p23: String?
            var p24: String?
            var p25: String?
            var p26: String?
            var p27: String?
            var p28: String?
            var p29: String?
            var p30: String?
            var p31: String?
            var p32: String?
            @Named("renamed") var p33: Int
            var p34: String?
            var p35: String?
            var p36: String?
            var p37: String?
            var p38: String?
            var p39: String?
            @Absent(false) var p40: Bool
            var p41: String?
            var p42: String?
            var p43: String?
            var p44: String?
            var p45: String?
            var p46: String?
            var p47: String?
            var p48: String?
            var p49: String?
            var p50: String?
            var p51: String?
            var p52: String?
            var p53: String?
            var p54: String?
            var p55: String?
            var p56: String?
            var p57: String?
            var p58: String?
            var p59: String?
            var p60: String?
            var p61: String?
            var p62: String?
            var p63: String?
            var p64: String?
            var p65: String?
            var p66: String?
            var p67: String?
            var p68: String?
            var p69: String?
            var p70: Int
            @Rest var others: [String: String]
        }
    }

    extension `JSON.Coded Tests`.Test {
        @Test
        func `A large record reads every piece and writes it back`() throws {
            let text = #"{"p1":"a","p2":"b","renamed":3,"p40":true,"p69":"c","p70":4,"other":"d"}"#
            let record = try `JSON.Coded Tests`.Wide.coder.parse(text)
            #expect(record.p1 == "a")
            #expect(record.p2 == "b")
            #expect(record.p3 == nil)
            #expect(record.p33 == 3)
            #expect(record.p40)
            #expect(record.p69 == "c")
            #expect(record.p70 == 4)
            #expect(record.others == ["other": "d"])
            var bytes: [UInt8] = []
            try `JSON.Coded Tests`.Wide.coder.serialize(record, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == text)
        }

        @Test
        func `A large record takes the default of a member that is absent`() throws {
            let record = try `JSON.Coded Tests`.Wide.coder.parse(#"{"p1":"a","renamed":3,"p70":4}"#)
            #expect(!record.p40)
            #expect(record.p69 == nil)
            #expect(record.others.isEmpty)
        }

        @Test(arguments: [(#"{"renamed":3,"p70":4}"#, "p1"), (#"{"p1":"a","p70":4}"#, "renamed"), (#"{"p1":"a","renamed":3}"#, "p70")])
        func `A large record names the required key that is missing`(text: String, key: String) {
            let error = #expect(throws: JSON.Error.self) { try `JSON.Coded Tests`.Wide.coder.parse(text) }
            #expect(error.map { "\($0)" }?.contains(key) == true)
        }

        @Test
        func `A large record's shape holds every member in order`() {
            guard case .object(let members) = `JSON.Coded Tests`.Wide.coder.shape else {
                Issue.record("The shape of a record is an object")
                return
            }
            #expect(members.map(\.key) == (1...70).map { $0 == 33 ? "renamed" : "p\($0)" })
        }
    }
#endif
