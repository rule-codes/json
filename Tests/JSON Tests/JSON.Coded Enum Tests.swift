#if Macros
    import Byte
    import Coder
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    @Coded
    private enum Figure: Equatable {
        case circle(radius: Double)
        case label(Swift::String, at: Int?)
        @Named("none") case nothing
    }

    @Coded(keys: .snake)
    private enum Signal: Equatable, Hashable {
        case darkRed
        case `default`
    }

    @Coded
    private enum Word: Swift::String {
        case low
        case high = "the highest"
    }

    @Coded
    private enum Number: Int {
        case low
        case high = 9
    }

    @Coded
    private indirect enum Tree: Equatable {
        case leaf(Int)
        case node([Tree])
    }

    @Coded
    private enum Result<Value: JSON.Coded> {
        case value(Value)
        case missing
    }

    @Coded
    private enum Only {
        case one(Int)
    }

    @Coded
    private struct Drawing {
        var figure: Figure
        var signals: [Signal: Int]
        var words: [Word: Number]
    }

    @Suite struct `JSON.Coded Enum Tests` {

        private func text<T: JSON.Coded>(_ value: T) throws -> Swift::String {
            var bytes: [Byte] = []
            try T.coder.serialize(value, into: &bytes)
            return Swift::String(decoding: bytes, as: UTF8.self)
        }

        private func cause<T: JSON.Coded>(_ text: Swift::String, as type: T.Type) -> JSON.Error? {
            do throws(JSON.Error) {
                _ = try T.coder.parse(text)
                return nil
            } catch {
                return error.cause
            }
        }

        @Test func `a case with values is an object from its name to its values, and one without is its name`() throws {
            let figures: [(Figure, Swift::String)] = [
                (.circle(radius: 2.5), #"{"circle":{"radius":2.5}}"#),
                (.label("x", at: 1), #"{"label":{"_0":"x","at":1}}"#),
                (.label("x", at: nil), #"{"label":{"_0":"x","at":null}}"#),
                (.nothing, #""none""#),
            ]
            for (figure, written) in figures {
                #expect(try text(figure) == written)
                #expect(try Figure.coder.parse(written) == figure)
                #expect(try figure.json.serialize() == written)
                #expect(try Figure(json: figure.json) == figure)
            }
            #expect(try Figure.coder.parse(#" { "label" : { "_0" : "x", "more" : [1] } } "#) == .label("x", at: nil))
        }

        @Test func `an enum without values is a string, and one with a raw value is that value`() throws {
            #expect(try [Signal.darkRed, .default].map(text) == [#""dark_red""#, #""default""#])
            #expect(try Signal.coder.parse(#""dark_red""#) == .darkRed)
            #expect(try Signal(json: .string("default")) == .default)
            #expect(try Signal.default.json.serialize() == #""default""#)
            #expect(try [Word.low, .high].map(text) == [#""low""#, #""the highest""#])
            #expect(try Word.coder.parse(#""the highest""#) == .high)
            #expect(try [Number.low, .high].map(text) == ["0", "9"])
            #expect(try Number.coder.parse("9") == .high)
        }

        @Test func `a case without values is the key of a dictionary`() throws {
            let drawing = Drawing(figure: .nothing, signals: [.darkRed: 1], words: [.high: .high])
            let written = #"{"figure":"none","signals":{"dark_red":1},"words":{"the highest":9}}"#
            #expect(try text(drawing) == written)
            #expect(try text(Drawing.coder.parse(written)) == written)
        }

        @Test func `an unknown case is an error that names it`() {
            #expect(cause(#"{"square":{}}"#, as: Figure.self) == .typeMismatch(expected: "one of the cases", got: "square"))
            #expect(cause(#""square""#, as: Figure.self) == .typeMismatch(expected: "one of the cases", got: "square"))
            #expect(cause(#""blue""#, as: Signal.self) == .typeMismatch(expected: #"one of ["dark_red", "default"]"#, got: #""blue""#))
            #expect(cause(#""middle""#, as: Word.self) == .typeMismatch(expected: #"one of ["low", "the highest"]"#, got: #""middle""#))
            #expect(cause("4", as: Number.self) == .typeMismatch(expected: "\(Number.self)", got: "4"))
        }

        @Test func `a value of a case is refused at its path, and a second or no case is refused`() {
            #expect(throws: JSON.Error.self) { try Figure.coder.parse(#"{"circle":{"radius":1},"none":{}}"#) }
            #expect(cause("{}", as: Figure.self) == .typeMismatch(expected: "one of the cases", got: "no case"))
            #expect(cause("5", as: Signal.self) == .typeMismatch(expected: "string", got: "number"))
            #expect(cause(#"{"circle":{}}"#, as: Figure.self) == .missingKey("radius"))
            do throws(JSON.Error) {
                _ = try Figure.coder.parse(#"{"circle":{"radius":"x"}}"#)
                Issue.record("read a text as a radius")
            } catch {
                #expect("\(error)".hasPrefix("at circle.radius"))
            }
        }

        @Test func `an enum may hold itself or a generic value`() throws {
            let tree = Tree.node([.leaf(1), .node([.leaf(2)])])
            let written = #"{"node":{"_0":[{"leaf":{"_0":1}},{"node":{"_0":[{"leaf":{"_0":2}}]}}]}}"#
            #expect(try text(tree) == written)
            #expect(try Tree.coder.parse(written) == tree)
            #expect(try text(Result.value([1])) == #"{"value":{"_0":[1]}}"#)
            #expect(try text(Result<Int>.missing) == #""missing""#)
        }

        @Test func `the schema of an enum states its forms`() {
            let circle = JSON.Shape.Member(key: "circle", shape: .object([.init(key: "radius", shape: .number, isRequired: true)]), isRequired: true)
            let label = JSON.Shape.Member(
                key: "label",
                shape: .object([.init(key: "_0", shape: .string, isRequired: true), .init(key: "at", shape: .optional(.integer), isRequired: false)]),
                isRequired: true
            )
            #expect(Figure.shape == .union([.choice(["none"]), .object([circle]), .object([label])]))
            #expect(Signal.shape == .choice(["dark_red", "default"]))
            #expect(Word.shape == .choice(["low", "the highest"]))
            #expect(Number.shape == .integer)
            #expect(Only.shape == .object([.init(key: "one", shape: .object([.init(key: "_0", shape: .integer, isRequired: true)]), isRequired: true)]))
        }

        @Test func `the schema of an enum that holds itself refers to itself by name`() {
            let leaf = JSON.Shape.Member(key: "leaf", shape: .object([.init(key: "_0", shape: .integer, isRequired: true)]), isRequired: true)
            let node = JSON.Shape.Member(key: "node", shape: .object([.init(key: "_0", shape: .array(.reference("Tree")), isRequired: true)]), isRequired: true)
            #expect(Tree.shape == .named("Tree", .union([.object([leaf]), .object([node])])))
        }
    }
#endif
