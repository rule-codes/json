#if Macros
    import Coder
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    private enum Seconds: Coder::Coder.Conversion {
        static func coded(_ value: Duration) -> Int64 { value.components.seconds }

        static func value(_ coded: Int64) throws(Coder::Coder.Refusal) -> Duration {
            guard coded >= 0 else { throw Coder::Coder.Refusal(expected: "seconds from 0", found: "\(coded)") }
            return .seconds(coded)
        }
    }

    private enum Commas: Coder::Coder.Conversion {
        static func coded(_ value: [String]) -> String { value.joined(separator: ",") }

        static func value(_ coded: String) -> [String] { coded.split(separator: ",").map(String.init) }
    }

    @Coded(keys: .snake, nulls: .omitted)
    private struct Session: Equatable {
        static var usual: Duration { .seconds(60) }

        @By(Coder.Description<UInt64>.self) @Also("id") @Also("number") var sessionID: UInt64
        @By(Seconds.self) var turns: [Duration]?
        @By(Seconds.self) @Absent var limit: Duration = Self.usual
        @By(whole: Commas.self) @Absent([]) var tags: [String]
    }

    @Coded
    private struct Initial: Equatable {
        var plain: Int = 1
        var optional: Int? = 2
        @Absent var taken: Int = 3
        @Absent var none: Int? = nil
        @Absent(4) var given: Int = 9
    }

    @Coded
    private struct Open: Equatable {
        @Also("old") var name: String
        @Rest var others: [String: Int]
    }

    @Suite struct `JSON.Coded Annotation Tests` {

        private func text<T: JSON.Coded>(_ value: T) throws -> String {
            var bytes: [UInt8] = []
            try T.coder.serialize(value, into: &bytes)
            return String(decoding: bytes, as: UTF8.self)
        }

        @Test func `a member without a mark stays required, whatever its initial value`() {
            #expect {
                try Initial.coder.parse("{}")
            } throws: { error in
                "\(error)".contains("plain")
            }
        }

        @Test func `an optional member with an initial value reads as nil when it is missing`() throws {
            #expect(try Initial.coder.parse(#"{"plain":0}"#).optional == nil)
        }

        @Test func `a member marked absent takes its initial value, or the value the mark gives`() throws {
            #expect(try Initial.coder.parse(#"{"plain":0}"#) == Initial(plain: 0, optional: nil, taken: 3, none: nil, given: 4))
            #expect(try Session.coder.parse(#"{"session_id":"1"}"#).limit == .seconds(60))
        }

        @Test func `a conversion codes the member, the elements of its array and the value of its optional`() throws {
            let session = Session(sessionID: .max, turns: [.seconds(1), .seconds(2)], limit: .seconds(3), tags: ["a", "b"])
            let json = #"{"session_id":"18446744073709551615","turns":[1,2],"limit":3,"tags":"a,b"}"#
            #expect(try text(session) == json)
            #expect(try text(Session.coder.parse(json)) == json)
            #expect(try Session(json: session.json) == session)
            #expect(try text(Session(sessionID: 1, turns: nil, limit: .zero, tags: [])) == #"{"session_id":"1","limit":0,"tags":""}"#)
        }

        @Test func `a value that a conversion refuses is named by its path`() {
            #expect {
                try Session.coder.parse(#"{"session_id":"1","turns":[1,-2]}"#)
            } throws: { error in
                let text = "\(error)"
                return text.contains("turns") && text.contains("seconds from 0") && text.contains("-2")
            }
        }

        @Test func `the schema of a converted member is that of its coded form`() {
            guard case .object(let members) = Session.coder.shape else {
                Issue.record("no object")
                return
            }
            #expect(members.map(\.key) == ["session_id", "turns", "limit", "tags"])
            #expect(members.map(\.isRequired) == [true, false, false, false])
            #expect(members.first?.shape == JSON.String().shape)
        }

        @Test(arguments: ["session_id", "id", "number"])
        func `a member is read by each of its names and written by its first`(name: String) throws {
            let session = try Session.coder.parse("{\"\(name)\":\"5\"}")
            #expect(session.sessionID == 5)
            #expect(try text(session).hasPrefix(#"{"session_id":"5""#))
        }

        @Test func `two names of one member count as one name given twice`() throws {
            let twice = try Session.coder.parse(#"{"id":"1","id":"2"}"#)
            #expect(try Session.coder.parse(#"{"session_id":"1","id":"2"}"#) == twice)
        }

        @Test func `a further name is no part of the rest`() throws {
            #expect(try Open.coder.parse(#"{"old":"a","x":1}"#) == Open(name: "a", others: ["x": 1]))
            #expect(try text(Open(name: "a", others: ["old": 1, "x": 2])) == #"{"name":"a","x":2}"#)
        }
    }
#endif
