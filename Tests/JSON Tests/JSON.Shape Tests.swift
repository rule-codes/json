#if Macros
    import Coder_Macros
    import JSON
    import JSON_Macros
    import Testing

    enum `JSON.Shape Tests` {}

    extension `JSON.Shape Tests` {
        enum Unit: String, JSON.Coded {
            case metre

            static var coder: JSON.Raw<Unit, JSON.String> { JSON.Raw(JSON.String()) }
        }

        @Coded
        struct Node: Equatable, Sendable {
            var children: [Node]
        }

        @Coded
        struct Directory: Equatable, Sendable {
            var entries: [String: Directory]
        }

        @Coded
        struct Branch: Equatable, Sendable {
            var leaves: [Leaf]
        }

        @Coded
        struct Leaf: Equatable, Sendable {
            var branches: [Branch]
        }

        @Coded
        struct Forest: Equatable, Sendable {
            var first: Node
            var second: Node
        }

        @Coded
        struct Point: Equatable, Sendable {
            var x: Int
        }

        @Coded
        struct Segment: Equatable, Sendable {
            var from: Point
            var to: Point
        }
    }

    extension `JSON.Shape Tests` {
        static func member(_ key: String, _ shape: JSON.Shape) -> JSON.Shape.Member {
            JSON.Shape.Member(key: key, shape: shape, isRequired: true)
        }

        static var node: JSON.Shape {
            .named("Node", .object([member("children", .array(.reference("Node")))]))
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test
            static func `the shape of a type that holds itself ends`() async {
                await #expect(processExitsWith: .success) {
                    _ = `JSON.Shape Tests`.Node.shape
                    _ = `JSON.Shape Tests`.Directory.shape
                    _ = `JSON.Shape Tests`.Branch.shape
                }
            }
        #endif

        @Test
        static func `a type that holds a list of itself refers to its own name`() {
            #expect(Node.shape == node)
            #expect([Node].shape == .array(node))
        }

        @Test
        static func `a type that holds a dictionary of itself refers to its own name`() {
            let entries = JSON.Shape.dictionary(.reference("Directory"))
            #expect(Directory.shape == .named("Directory", .object([member("entries", entries)])))
        }

        @Test
        static func `two types that hold each other are both named`() {
            let branches = JSON.Shape.array(.reference("Branch"))
            let leaf = JSON.Shape.named("Leaf", .object([member("branches", branches)]))
            #expect(Branch.shape == .named("Branch", .object([member("leaves", .array(leaf))])))
        }

        @Test
        static func `a type that holds itself is named once`() {
            #expect(Forest.shape == .object([member("first", node), member("second", .reference("Node"))]))
        }

        @Test
        static func `a type that does not hold itself has no name`() {
            let point = JSON.Shape.object([member("x", .integer)])
            #expect(Segment.shape == .object([member("from", point), member("to", point)]))
        }

        @Test
        static func `a coder of one value states that value's shape`() {
            #expect(JSON.Optional(JSON.String()).shape == .optional(.string))
            #expect(JSON.Dictionary(JSON.Bool()).shape == .dictionary(.boolean))
            #expect(JSON.Raw<Unit, JSON.String>(JSON.String()).shape == .string)
            #expect(JSON.Member("a", JSON.String()).shape == member("a", .string))
        }

        @Test
        static func `every integer width is an integer`() {
            #expect(Int32.shape == .integer)
            #expect(UInt.shape == .integer)
            #expect(UInt32.shape == .integer)
            #expect(UInt64.shape == .integer)
        }

        @Test
        static func `the shape without its name is the shape itself`() {
            #expect(JSON.Shape.named("Word", .string).unnamed == .string)
            #expect(JSON.Shape.string.unnamed == .string)
        }

        @Test
        static func `two types of one name are told apart`() {
            var trail = JSON.Shape.Trail()
            #expect(trail.name("Point", for: ObjectIdentifier(Point.self)) == "Point")
            #expect(trail.name("Point", for: ObjectIdentifier(Segment.self)) == "Point_2")
            #expect(trail.name("Point", for: ObjectIdentifier(Point.self)) == "Point")
        }
    }
#endif
