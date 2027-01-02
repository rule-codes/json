#if Macros
    import Coder
    import Coder_Macros
    import JSON
    import JSON_Macros
    import JSON_Standard_Library_Integration
    import JSON_Test_Support
    import Testing

    private struct Address: Codable, Equatable {
        var street: String
        var numbers: [Int]
    }

    extension Address: JSON.Coded {
        static var coder: JSON.Conformance<Self> { JSON.Conformance() }
    }

    @Coded
    private struct Person: Equatable {
        var name: String
        var address: Address
        var former: [Address]
        var work: Address?
    }

    @Coded
    private struct Team: Equatable {
        var people: [Person]
    }

    private struct Ratio: Codable, Equatable {
        var parts: [Double]
    }

    private struct Nest: Codable {
        var inner: [Nest]
    }

    @Suite struct `JSON.Conformance Tests` {
        static let text =
            #"{"people":[{"name":"A","address":{"street":"S","numbers":[1,2]},"former":[],"work":null},{"name":"B","address":{"street":"T","numbers":[]},"former":[{"street":"U","numbers":[3]}],"work":null}]}"#

        fileprivate static let team = Team(people: [
            Person(name: "A", address: Address(street: "S", numbers: [1, 2]), former: [], work: nil),
            Person(name: "B", address: Address(street: "T", numbers: []), former: [Address(street: "U", numbers: [3])], work: nil),
        ])

        static func failure(_ body: () throws(JSON.Error) -> Void) -> JSON.Error? {
            do throws(JSON.Error) {
                try body()
                return nil
            } catch {
                return error
            }
        }

        @Test func `a Codable type inside a coded type inside an array reads back what it wrote`() throws {
            let written = String(decoding: try Team.coder.serialize(Self.team).map(\.underlying), as: UTF8.self)
            #expect(written == Self.text)
            #expect(try Team(jsonString: written) == Self.team)
            #expect(try Team(json: Self.team.json) == Self.team)
        }

        @Test func `keeps the laws of a coder`() throws {
            let coder = JSON.Conformance<Address>()
            let address = Address(street: "S", numbers: [1, 2])
            #expect(try JSON.Laws.writes(address, alikeInTextAndTreeBy: coder))
            #expect(try JSON.Laws.restores(address, by: coder))
            #expect(try JSON.Laws.describes(address, inTheShapeOf: coder))
            #expect(JSON.Laws.reads(try coder.json(address), alikeInTextAndTreeBy: coder))
        }

        @Test(arguments: [
            (#"[3]"#, #"["x"]"#, "people[1].former[0].numbers[0]", #""x""#, JSON.Error.typeMismatch(expected: "Int", got: "a string")),
            (#""numbers":[3]"#, #""other":[3]"#, "people[1].former[0]", #"{"street":"U""#, .missingKey("numbers")),
            (#""U""#, "null", "people[1].former[0].street", "null,\"numbers\":[3]", .typeMismatch(expected: "String", got: "null")),
            (#"[3]"#, "7", "people[1].former[0].numbers", "7}", .typeMismatch(expected: "array", got: "a number")),
            (#"{"street":"U","numbers":[3]}"#, "[8]", "people[1].former[0]", "[8]", .typeMismatch(expected: "object", got: "an array")),
        ])
        func `an error inside the member names its full path and its place in the caller's text`(
            part: String,
            wrong: String,
            path: String,
            place: String,
            cause: JSON.Error
        ) throws {
            let text = Self.text.replacing(part, with: wrong)
            let found = try #require(Self.failure { () throws(JSON.Error) in _ = try Team(jsonString: text) })
            guard case .at(let steps, let position?, let inner) = found else {
                Issue.record("no place: \(found)")
                return
            }
            #expect("\(steps)" == path)
            #expect(inner == cause)
            let start = try #require(text.firstRange(of: place)).lowerBound
            #expect("\(position.offset)" == "\(text.utf8.distance(from: text.startIndex, to: start))")
        }

        @Test func `an error in a tree names the same path, without a place`() throws {
            let json = try JSON.Tree().parse(Self.text.replacing("[3]", with: "[true]"))
            let found = try #require(Self.failure { () throws(JSON.Error) in _ = try Team(json: json) })
            guard case .at(let path, nil, let cause) = found else {
                Issue.record("a place in a tree: \(found)")
                return
            }
            #expect("\(path)" == "people[1].former[0].numbers[0]")
            #expect(cause == .typeMismatch(expected: "Int", got: "a boolean"))
        }

        @Test func `a value that JSON cannot hold names its path on writing`() throws {
            let coder = JSON.Array(JSON.Conformance<Ratio>())
            let found = try #require(Self.failure { () throws(JSON.Error) in _ = try coder.json([Ratio(parts: [1]), Ratio(parts: [1, .nan])]) })
            guard case .at(let path, nil, _) = found else {
                Issue.record("no path: \(found)")
                return
            }
            #expect("\(path)" == "[1].parts[1]")
        }

        @Test func `the text after the member is read on`() throws {
            let coder = JSON.Array(JSON.Conformance<Ratio>())
            #expect(try coder.parse(#" [ { "parts" : [ 1.5 ] } , {"parts":[]} ] "#) == [Ratio(parts: [1.5]), Ratio(parts: [])])
            #expect(Self.failure { () throws(JSON.Error) in _ = try coder.parse(#"[{"parts":[1,]}]"#) } != nil)
        }

        @Test func `the depth of the member counts on from the document around it`() throws {
            func nested(_ count: Int) -> String {
                String(repeating: #"{"inner":["#, count: count) + String(repeating: "]}", count: count)
            }
            let coder = JSON.Conformance<Nest>()
            #expect(throws: Never.self) { _ = try coder.parse(nested(60)) }
            #expect(Self.failure { () throws(JSON.Error) in _ = try coder.parse(nested(70)) } != nil)
            func around(_ count: Int) throws(JSON.Error) {
                let text = String(repeating: "[", count: count) + nested(40) + String(repeating: "]", count: count)
                try text.utf8.span.bytes { (bytes: borrowing Span<Byte>) throws(JSON.Error) in
                    var stream = JSON.Span.Stream(bytes)
                    for _ in 0..<count { try stream.expect(.arrayStart) }
                    _ = try coder.parse(&stream)
                }
            }
            #expect(Self.failure { () throws(JSON.Error) in try around(10) } == nil)
            #expect(Self.failure { () throws(JSON.Error) in try around(100) } != nil)
        }
    }
#endif
