#if ISO_9945 && Macros && !os(Windows)
    import Byte
    import Coder_Macros
    import IETF_RFC_8259
    import ISO_9945_Kernel_Thread
    import JSON
    import JSON_Macros
    import JSON_Standard_Library_Integration
    import Synchronization
    import Testing

    @Coded
    private struct Tree: Codable, Hashable, Sendable {
        var children: [Tree]
    }

    @Coded
    private struct Directory: Codable, Hashable, Sendable {
        var entries: [String: Directory]
    }

    @Coded
    private struct Holder: Hashable {
        var held: JSON
    }

    @Suite struct `JSON Depth Tests` {

        private static func small<Outcome: Sendable>(_ body: @escaping @Sendable () throws -> Outcome) throws -> Outcome {
            let outcome = Mutex<Result<Outcome, any Swift.Error>?>(nil)
            let thread = try ISO.`9945`.Kernel.Thread.create(.init(stack: .init(size: 524_288))) {
                let found = Result { try body() }
                outcome.withLock { $0 = found }
            }
            try thread.join()
            return try #require(outcome.withLock { $0 }).get()
        }

        private static func refusal(_ body: () throws(JSON.Error) -> Void) -> JSON.Error? {
            do throws(JSON.Error) {
                try body()
                return nil
            } catch {
                return error.cause
            }
        }

        private static func repeated(_ opening: String, _ closing: String, _ count: Int) -> String {
            String(repeating: opening, count: count) + String(repeating: closing, count: count)
        }

        @Test(arguments: [("[", "]"), (#"{"a":["#, "]}")])
        func `a tree at the limit is read, compared, hashed, described and written on a small stack`(opening: String, closing: String) throws {
            let levels = 512 / (opening.utf8.count == 1 ? 1 : 2)
            let text = Self.repeated(opening, closing, levels)
            let outcome = try Self.small { () throws -> [Bool] in
                let value = try JSON.parse(text)
                let other = try JSON.coder.parse(text)
                var bytes: [Byte] = []
                try JSON.Coder().serialize(value.value, into: &bytes)
                return [
                    value == other, value.hashValue == other.hashValue,
                    value.value.description.filter { $0 != " " } == text,
                    value.serialize() == text, String(decoding: bytes, as: UTF8.self) == text,
                    try JSON.parse(value.serialize(layout: .indented, keys: .sorted)) == value,
                ]
            }
            #expect(outcome == [true, true, true, true, true, true])
            let refusal = try Self.small { Self.refusal { () throws(JSON.Error) in _ = try JSON.parse("[" + text + "]") } }
            #expect(refusal == .depthExceeded(limit: 512))
        }

        @Test func `a depth that a caller states ends at 1024`() throws {
            let refusal = try Self.small { () throws -> JSON.Error? in
                _ = try JSON.parse.prepared(depth: .max).parse(Self.repeated("[", "]", 1024))
                return Self.refusal { () throws(JSON.Error) in
                    _ = try JSON.parse.prepared(depth: .max).parse(Self.repeated("[", "]", 1025))
                }
            }
            #expect(refusal == .depthExceeded(limit: 1024))
        }

        private static func typed<Value: JSON.Coded & Codable & Hashable & Sendable>(
            _ type: Value.Type,
            text: String,
            past: String
        ) throws -> (isSame: [Bool], refusal: JSON.Error?) {
            let isSame = try small { () throws -> [Bool] in
                let value = try type.from(eventDecodingJsonBytes: [Byte](utf8: text))
                let json = try value.json
                var bytes: [Byte] = []
                try type.coder.serialize(value, into: &bytes)
                return [
                    json == (try JSON.parse(text)), String(decoding: bytes, as: UTF8.self) == text,
                    try type.init(json: json) == value,
                ]
            }
            let refusal = try small {
                refusal { () throws(JSON.Error) in _ = try type.from(eventDecodingJsonBytes: [Byte](utf8: past)) }
            }
            return (isSame, refusal)
        }

        @Test func `a type that holds itself is read and written at the limit on a small stack, and refused past it`() throws {
            let list = try Self.typed(
                Tree.self,
                text: Self.repeated(#"{"children":["#, "]}", 64),
                past: Self.repeated(#"{"children":["#, "]}", 65)
            )
            #expect(list.isSame == [true, true, true])
            #expect(list.refusal == .depthExceeded(limit: 128))
            let dictionary = try Self.typed(
                Directory.self,
                text: Self.repeated(#"{"entries":{"a":"#, "}}", 63).replacing(":}", with: #":{"entries":{}}}"#),
                past: Self.repeated(#"{"entries":{"a":"#, "}}", 64).replacing(":}", with: #":{"entries":{}}}"#)
            )
            #expect(dictionary.isSame == [true, true, true])
            #expect(dictionary.refusal == .depthExceeded(limit: 128))
        }

        @Test func `a tree inside a type is held to the limit of a tree`() throws {
            let text = #"{"held":"# + Self.repeated("[", "]", 511) + "}"
            #expect(try Self.small { try Holder.coder.parse(text).json.serialize() } == text)
            let past = #"{"held":"# + Self.repeated("[", "]", 512) + "}"
            #expect(try Self.small { Self.refusal { () throws(JSON.Error) in _ = try Holder.coder.parse(past) } } == .depthExceeded(limit: 512))
        }

        @Test func `Codable reads and writes at its limit on a small stack, and refuses past it`() throws {
            let text = Self.repeated(#"{"children":["#, "]}", 64)
            let written = try Self.small { () throws -> [Byte] in
                let value = try JSON.decode(Tree.self, from: [Byte](utf8: text))
                guard try JSON.parse(text).decode(Tree.self) == value else { return [] }
                return try JSON.encode(value)
            }
            #expect(written == [Byte](utf8: text))

            let past = Self.repeated(#"{"children":["#, "]}", 65)
            #expect {
                try Self.small { try JSON.decode(Tree.self, from: [Byte](utf8: past)) }
            } throws: { error in
                guard case DecodingError.dataCorrupted(let context) = error else { return false }
                return context.codingPath.count == 129 && context.debugDescription == "The value holds others more than 128 levels deep."
            }
            var deep = Tree(children: [])
            for _ in 0..<65 { deep = Tree(children: [deep]) }
            #expect {
                try Self.small { [deep] in try JSON.encode(deep) }
            } throws: { error in
                guard case EncodingError.invalidValue(_, let context) = error else { return false }
                return context.debugDescription == "The value holds others more than 128 levels deep."
            }
        }
    }
#endif
