#if Macros
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacros
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import JSON_Macros_Implementation

    private func assertCodedMacro(
        _ source: () -> String,
        expansion: () -> String,
        fileID: StaticString = #fileID,
        file: StaticString = #filePath,
        line: UInt = #line,
        column: UInt = #column
    ) {
        assertMacroExpansion(
            source(),
            expandedSource: expansion(),
            macroSpecs: [
                "Coded": MacroSpec(type: JSON_Macros_Implementation::Macro.self, conformances: ["JSON.Coded"]),
                "Absent": MacroSpec(type: Mark.self),
                "Named": MacroSpec(type: Mark.self),
                "Rest": MacroSpec(type: JSON_Macros_Implementation::Macro.Rest.self),
            ],
            indentationWidth: .spaces(2),
            failureHandler: { failure in
                Issue.record(
                    Comment(rawValue: failure.message),
                    sourceLocation: SourceLocation(
                        fileID: failure.location.fileID,
                        filePath: failure.location.filePath,
                        line: failure.location.line,
                        column: failure.location.column
                    )
                )
            },
            fileID: fileID,
            filePath: file,
            line: line,
            column: column
        )
    }

    private func expansion(_ declaration: DeclSyntax) throws -> String {
        let context = BasicMacroExpansionContext()
        let group = try #require(declaration.asProtocol((any DeclGroupSyntax).self))
        return JSON_Macros_Implementation::Macro.expansion(of: "@Coded", providingMembersOf: group, conformingTo: [], in: context)
            .map(\.description).joined(separator: "\n")
    }

    private func diagnostics(of declaration: DeclSyntax, by node: AttributeSyntax = "@Coded") throws -> [String] {
        let context = BasicMacroExpansionContext()
        let group = try #require(declaration.asProtocol((any DeclGroupSyntax).self))
        _ = JSON_Macros_Implementation::Macro.expansion(of: node, providingMembersOf: group, conformingTo: [], in: context)
        return context.diagnostics.map { "\($0.node.trimmedDescription): \($0.message)" }
    }

    enum `JSON Macros Tests` {}

    private enum Mark: PeerMacro {
        static func expansion(
            of node: AttributeSyntax,
            providingPeersOf declaration: some DeclSyntaxProtocol,
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            []
        }
    }

    extension `JSON Macros Tests` {
        @Suite
        struct `Coded macro` {
            @Test func `an annotation that says nothing is refused with a reason`() throws {
                #expect(
                    try diagnostics(of: "struct S { @Absent var a: Int; @Also(\"a\") var b: Int }") == [
                        "@Absent: @Absent without a value takes the initial value of `a`, which has none: write one after its type, or `@Absent(<value>)`",
                        "@Coded: @Coded cannot tell two members named \"a\" apart: give each its own names with `@Named` and `@Also`",
                    ]
                )
                #expect(
                    try diagnostics(of: "struct S { @Rest @Also(\"a\") var b: [String: Int] }") == [
                        "@Coded: @Coded reads no name and no conversion on `b`, which takes every other member: remove `@Also` and `@By`"
                    ]
                )
            }

            @Test func `a record gets one member per stored property, in their order`() {
                assertCodedMacro {
                    """
                    @Coded
                    public struct Entry {
                      var title: String
                      var count: Int
                      var tags: [String]
                      var note: String?
                      @Absent(false) var done: Bool
                      var owner: Owner
                      static let limit = 3
                      var shown: Bool { done }
                    }
                    """
                } expansion: {
                    #"""
                    public struct Entry {
                      var title: String
                      var count: Int
                      var tags: [String]
                      var note: String?
                      var done: Bool
                      var owner: Owner
                      static let limit = 3
                      var shown: Bool { done }

                      public struct Coder: JSON::JSON.Coding {
                          private var member0: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("title"), JSON::JSON.String()) }
                          private var member1: JSON::JSON.Format.Part<JSON::JSON.Number<Int>> { JSON::JSON.Format.Part(.init("count"), JSON::JSON.Number<Int>()) }
                          private var member2: JSON::JSON.Format.Part<JSON::JSON.Array<JSON::JSON.String>> { JSON::JSON.Format.Part(.init("tags"), JSON::JSON.Array(JSON::JSON.String())) }
                          private var member3: JSON::JSON.Format.Part<JSON::JSON.Optional<JSON::JSON.String>> { JSON::JSON.Format.Part(.init("note"), JSON::JSON.Optional(JSON::JSON.String())) }
                          private var member4: JSON::JSON.Format.Part<JSON::JSON.Bool> { JSON::JSON.Format.Part(.init("done"), JSON::JSON.Bool()) }
                          private var member5: JSON::JSON.Format.Part<Owner.Codec> { JSON::JSON.Format.Part(.init("owner"), Owner.coder) }

                          public init() {}

                          public var shape: JSON::JSON.Shape {
                              var trail = JSON::JSON.Shape.Trail()
                              return shape(in: &trail)
                          }

                          public func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                              trail.record(Entry.self, named: "Entry") { trail in [member0.shape(in: &trail, presence: .required), member1.shape(in: &trail, presence: .required), member2.shape(in: &trail, presence: .required), member3.shape(in: &trail, presence: .optional), member4.shape(in: &trail, presence: .optional), member5.shape(in: &trail, presence: .required)] }
                          }

                          public func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Entry {
                              var output0: (String)? = nil
                              var output1: (Int)? = nil
                              var output2: ([String])? = nil
                              var output3: (String?)? = nil
                              var output4: (Bool)? = nil
                              var output5: (Owner)? = nil
                              var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                              while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  if try member3.read(key, from: &input, into: &output3) { continue }
                                  if try member4.read(key, from: &input, into: &output4) { continue }
                                  if try member5.read(key, from: &input, into: &output5) { continue }
                                  try JSON::JSON.Format.skip(&input)
                              }
                              return Entry(title: try member0.resolve(output0, at: input), count: try member1.resolve(output1, at: input), tags: try member2.resolve(output2, at: input), note: try member3.resolve(output3, absent: .some(nil), at: input), done: try member4.resolve(output4, absent: false, at: input), owner: try member5.resolve(output5, at: input))
                          }

                          public func serialize(_ output: borrowing Entry, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                              var count: Swift.UInt = 0
                              if JSON::JSON.Format.isCounted {
                                  if !member0.omits(output.`title`) { count += 1 }
                                  if !member1.omits(output.`count`) { count += 1 }
                                  if !member2.omits(output.`tags`) { count += 1 }
                                  if !member3.omits(output.`note`) { count += 1 }
                                  if !member4.omits(output.`done`) { count += 1 }
                                  if !member5.omits(output.`owner`) { count += 1 }
                              }
                              var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                              try member0.write(output.`title`, &writing, into: &buffer)
                              try member1.write(output.`count`, &writing, into: &buffer)
                              try member2.write(output.`tags`, &writing, into: &buffer)
                              try member3.write(output.`note`, &writing, into: &buffer)
                              try member4.write(output.`done`, &writing, into: &buffer)
                              try member5.write(output.`owner`, &writing, into: &buffer)
                              try JSON::JSON.Format.end(writing, into: &buffer)
                          }

                          public func json(_ output: borrowing Entry) throws(JSON::JSON.Error) -> JSON::JSON {
                              var members: [(Swift.String, JSON::JSON)] = []
                              try member0.write(output.`title`, into: &members)
                              try member1.write(output.`count`, into: &members)
                              try member2.write(output.`tags`, into: &members)
                              try member3.write(output.`note`, into: &members)
                              try member4.write(output.`done`, into: &members)
                              try member5.write(output.`owner`, into: &members)
                              return JSON::JSON.object(members)
                          }
                      }

                      public static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Entry: JSON::JSON.Coded {}
                    """#
                }
            }

            @Test func `a nested record is named by its full path and built by the initializer it declares`() {
                assertCodedMacro {
                    """
                    enum Library {
                      struct Find {
                        @Coded
                        struct Input {
                          var title: String
                          init(_ title: String) {
                            self.title = title
                          }
                        }
                      }
                    }
                    """
                } expansion: {
                    #"""
                    enum Library {
                      struct Find {
                        struct Input {
                          var title: String
                          init(_ title: String) {
                            self.title = title
                          }

                          struct Coder: JSON::JSON.Coding {
                              private var member0: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("title"), JSON::JSON.String()) }

                              init() {}

                              var shape: JSON::JSON.Shape {
                                  var trail = JSON::JSON.Shape.Trail()
                                  return shape(in: &trail)
                              }

                              func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                                  trail.record(Library.Find.Input.self, named: "Input") { trail in [member0.shape(in: &trail, presence: .required)] }
                              }

                              func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Library.Find.Input {
                                  var output0: (String)? = nil
                                  var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                                  while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                      if try member0.read(key, from: &input, into: &output0) { continue }
                                      try JSON::JSON.Format.skip(&input)
                                  }
                                  return Library.Find.Input(try member0.resolve(output0, at: input))
                              }

                              func serialize(_ output: borrowing Library.Find.Input, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                                  var count: Swift.UInt = 0
                                  if JSON::JSON.Format.isCounted {
                                      if !member0.omits(output.`title`) { count += 1 }
                                  }
                                  var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                                  try member0.write(output.`title`, &writing, into: &buffer)
                                  try JSON::JSON.Format.end(writing, into: &buffer)
                              }

                              func json(_ output: borrowing Library.Find.Input) throws(JSON::JSON.Error) -> JSON::JSON {
                                  var members: [(Swift.String, JSON::JSON)] = []
                                  try member0.write(output.`title`, into: &members)
                                  return JSON::JSON.object(members)
                              }
                          }

                          static var coder: Self.Coder { Self.Coder() }
                        }
                      }
                    }

                    extension Library.Find.Input: JSON::JSON.Coded {}
                    """#
                }
            }
            @Test func `a JSON member and a count member take the whole value and count coders`() {
                assertCodedMacro {
                    """
                    @Coded
                    struct Part {
                      var body: JSON
                      var size: Cardinal
                      var extra: JSON.JSON?
                    }
                    """
                } expansion: {
                    #"""
                    struct Part {
                      var body: JSON
                      var size: Cardinal
                      var extra: JSON.JSON?

                      struct Coder: JSON::JSON.Coding {
                          private var member0: JSON::JSON.Format.Part<JSON::JSON.Tree> { JSON::JSON.Format.Part(.init("body"), JSON::JSON.Tree()) }
                          private var member1: JSON::JSON.Format.Part<JSON::JSON.Count> { JSON::JSON.Format.Part(.init("size"), JSON::JSON.Count()) }
                          private var member2: JSON::JSON.Format.Part<JSON::JSON.Optional<JSON::JSON.Tree>> { JSON::JSON.Format.Part(.init("extra"), JSON::JSON.Optional(JSON::JSON.Tree())) }

                          init() {}

                          var shape: JSON::JSON.Shape {
                              var trail = JSON::JSON.Shape.Trail()
                              return shape(in: &trail)
                          }

                          func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                              trail.record(Part.self, named: "Part") { trail in [member0.shape(in: &trail, presence: .required), member1.shape(in: &trail, presence: .required), member2.shape(in: &trail, presence: .optional)] }
                          }

                          func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Part {
                              var output0: (JSON)? = nil
                              var output1: (Cardinal)? = nil
                              var output2: (JSON.JSON?)? = nil
                              var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                              while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  try JSON::JSON.Format.skip(&input)
                              }
                              return Part(body: try member0.resolve(output0, at: input), size: try member1.resolve(output1, at: input), extra: try member2.resolve(output2, absent: .some(nil), at: input))
                          }

                          func serialize(_ output: borrowing Part, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                              var count: Swift.UInt = 0
                              if JSON::JSON.Format.isCounted {
                                  if !member0.omits(output.`body`) { count += 1 }
                                  if !member1.omits(output.`size`) { count += 1 }
                                  if !member2.omits(output.`extra`) { count += 1 }
                              }
                              var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                              try member0.write(output.`body`, &writing, into: &buffer)
                              try member1.write(output.`size`, &writing, into: &buffer)
                              try member2.write(output.`extra`, &writing, into: &buffer)
                              try JSON::JSON.Format.end(writing, into: &buffer)
                          }

                          func json(_ output: borrowing Part) throws(JSON::JSON.Error) -> JSON::JSON {
                              var members: [(Swift.String, JSON::JSON)] = []
                              try member0.write(output.`body`, into: &members)
                              try member1.write(output.`size`, into: &members)
                              try member2.write(output.`extra`, into: &members)
                              return JSON::JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Part: JSON::JSON.Coded {}
                    """#
                }
            }
            @Test func `a dictionary keyed by another type codes its keys by that type`() {
                assertCodedMacro {
                    """
                    @Coded
                    struct Names {
                      var byLanguage: [Language: String]
                    }
                    """
                } expansion: {
                    #"""
                    struct Names {
                      var byLanguage: [Language: String]

                      struct Coder: JSON::JSON.Coding {
                          private var member0: JSON::JSON.Format.Part<JSON::JSON.Dictionary<Language.Codec, JSON::JSON.String>> { JSON::JSON.Format.Part(.init("byLanguage"), JSON::JSON.Dictionary(key: Language.coder, value: JSON::JSON.String())) }

                          init() {}

                          var shape: JSON::JSON.Shape {
                              var trail = JSON::JSON.Shape.Trail()
                              return shape(in: &trail)
                          }

                          func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                              trail.record(Names.self, named: "Names") { trail in [member0.shape(in: &trail, presence: .required)] }
                          }

                          func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Names {
                              var output0: ([Language: String])? = nil
                              var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                              while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  try JSON::JSON.Format.skip(&input)
                              }
                              return Names(byLanguage: try member0.resolve(output0, at: input))
                          }

                          func serialize(_ output: borrowing Names, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                              var count: Swift.UInt = 0
                              if JSON::JSON.Format.isCounted {
                                  if !member0.omits(output.`byLanguage`) { count += 1 }
                              }
                              var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                              try member0.write(output.`byLanguage`, &writing, into: &buffer)
                              try JSON::JSON.Format.end(writing, into: &buffer)
                          }

                          func json(_ output: borrowing Names) throws(JSON::JSON.Error) -> JSON::JSON {
                              var members: [(Swift.String, JSON::JSON)] = []
                              try member0.write(output.`byLanguage`, into: &members)
                              return JSON::JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Names: JSON::JSON.Coded {}
                    """#
                }
            }

            @Test func `a keyword name is a key and a label without its backticks`() {
                assertCodedMacro {
                    """
                    @Coded
                    struct Firm {
                      var `operator`: String
                      var site: String
                      init(operator: String, site: String) {
                        self.operator = `operator`
                        self.site = site
                      }
                    }
                    """
                } expansion: {
                    #"""
                    struct Firm {
                      var `operator`: String
                      var site: String
                      init(operator: String, site: String) {
                        self.operator = `operator`
                        self.site = site
                      }

                      struct Coder: JSON::JSON.Coding {
                          private var member0: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("operator"), JSON::JSON.String()) }
                          private var member1: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("site"), JSON::JSON.String()) }

                          init() {}

                          var shape: JSON::JSON.Shape {
                              var trail = JSON::JSON.Shape.Trail()
                              return shape(in: &trail)
                          }

                          func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                              trail.record(Firm.self, named: "Firm") { trail in [member0.shape(in: &trail, presence: .required), member1.shape(in: &trail, presence: .required)] }
                          }

                          func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Firm {
                              var output0: (String)? = nil
                              var output1: (String)? = nil
                              var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                              while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  try JSON::JSON.Format.skip(&input)
                              }
                              return Firm(operator: try member0.resolve(output0, at: input), site: try member1.resolve(output1, at: input))
                          }

                          func serialize(_ output: borrowing Firm, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                              var count: Swift.UInt = 0
                              if JSON::JSON.Format.isCounted {
                                  if !member0.omits(output.`operator`) { count += 1 }
                                  if !member1.omits(output.`site`) { count += 1 }
                              }
                              var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                              try member0.write(output.`operator`, &writing, into: &buffer)
                              try member1.write(output.`site`, &writing, into: &buffer)
                              try JSON::JSON.Format.end(writing, into: &buffer)
                          }

                          func json(_ output: borrowing Firm) throws(JSON::JSON.Error) -> JSON::JSON {
                              var members: [(Swift.String, JSON::JSON)] = []
                              try member0.write(output.`operator`, into: &members)
                              try member1.write(output.`site`, into: &members)
                              return JSON::JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Firm: JSON::JSON.Coded {}
                    """#
                }
            }

            @Test func `snake case keys, a named key, a dictionary and omitted nulls`() {
                assertCodedMacro {
                    """
                    @Coded(keys: .snake, nulls: .omitted)
                    struct Session {
                      var successURL: String
                      var lineItems: [Item]
                      var line1: String
                      var metadata: [String: String]
                      var customerEmail: String?
                      @Named("url") var link: String?
                    }
                    """
                } expansion: {
                    #"""
                    struct Session {
                      var successURL: String
                      var lineItems: [Item]
                      var line1: String
                      var metadata: [String: String]
                      var customerEmail: String?
                      var link: String?

                      struct Coder: JSON::JSON.Coding {
                          private var member0: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("success_url"), JSON::JSON.String()) }
                          private var member1: JSON::JSON.Format.Part<JSON::JSON.Array<Item.Codec>> { JSON::JSON.Format.Part(.init("line_items"), JSON::JSON.Array(Item.coder)) }
                          private var member2: JSON::JSON.Format.Part<JSON::JSON.String> { JSON::JSON.Format.Part(.init("line1"), JSON::JSON.String()) }
                          private var member3: JSON::JSON.Format.Part<JSON::JSON.Dictionary<JSON::JSON.String, JSON::JSON.String>> { JSON::JSON.Format.Part(.init("metadata"), JSON::JSON.Dictionary(JSON::JSON.String())) }
                          private var member4: JSON::JSON.Format.Part<JSON::JSON.Optional<JSON::JSON.String>> { JSON::JSON.Format.Part(.init("customer_email"), JSON::JSON.Optional(JSON::JSON.String(), nulls: .omitted)) }
                          private var member5: JSON::JSON.Format.Part<JSON::JSON.Optional<JSON::JSON.String>> { JSON::JSON.Format.Part(.init("url"), JSON::JSON.Optional(JSON::JSON.String(), nulls: .omitted)) }

                          init() {}

                          var shape: JSON::JSON.Shape {
                              var trail = JSON::JSON.Shape.Trail()
                              return shape(in: &trail)
                          }

                          func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                              trail.record(Session.self, named: "Session") { trail in [member0.shape(in: &trail, presence: .required), member1.shape(in: &trail, presence: .required), member2.shape(in: &trail, presence: .required), member3.shape(in: &trail, presence: .required), member4.shape(in: &trail, presence: .optional), member5.shape(in: &trail, presence: .optional)] }
                          }

                          func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Session {
                              var output0: (String)? = nil
                              var output1: ([Item])? = nil
                              var output2: (String)? = nil
                              var output3: ([String: String])? = nil
                              var output4: (String?)? = nil
                              var output5: (String?)? = nil
                              var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                              while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  if try member3.read(key, from: &input, into: &output3) { continue }
                                  if try member4.read(key, from: &input, into: &output4) { continue }
                                  if try member5.read(key, from: &input, into: &output5) { continue }
                                  try JSON::JSON.Format.skip(&input)
                              }
                              return Session(successURL: try member0.resolve(output0, at: input), lineItems: try member1.resolve(output1, at: input), line1: try member2.resolve(output2, at: input), metadata: try member3.resolve(output3, at: input), customerEmail: try member4.resolve(output4, absent: .some(nil), at: input), link: try member5.resolve(output5, absent: .some(nil), at: input))
                          }

                          func serialize(_ output: borrowing Session, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                              var count: Swift.UInt = 0
                              if JSON::JSON.Format.isCounted {
                                  if !member0.omits(output.`successURL`) { count += 1 }
                                  if !member1.omits(output.`lineItems`) { count += 1 }
                                  if !member2.omits(output.`line1`) { count += 1 }
                                  if !member3.omits(output.`metadata`) { count += 1 }
                                  if !member4.omits(output.`customerEmail`) { count += 1 }
                                  if !member5.omits(output.`link`) { count += 1 }
                              }
                              var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                              try member0.write(output.`successURL`, &writing, into: &buffer)
                              try member1.write(output.`lineItems`, &writing, into: &buffer)
                              try member2.write(output.`line1`, &writing, into: &buffer)
                              try member3.write(output.`metadata`, &writing, into: &buffer)
                              try member4.write(output.`customerEmail`, &writing, into: &buffer)
                              try member5.write(output.`link`, &writing, into: &buffer)
                              try JSON::JSON.Format.end(writing, into: &buffer)
                          }

                          func json(_ output: borrowing Session) throws(JSON::JSON.Error) -> JSON::JSON {
                              var members: [(Swift.String, JSON::JSON)] = []
                              try member0.write(output.`successURL`, into: &members)
                              try member1.write(output.`lineItems`, into: &members)
                              try member2.write(output.`line1`, into: &members)
                              try member3.write(output.`metadata`, into: &members)
                              try member4.write(output.`customerEmail`, into: &members)
                              try member5.write(output.`link`, into: &members)
                              return JSON::JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Session: JSON::JSON.Coded {}
                    """#
                }
            }

            @Test func `a stored property without a written type is diagnosed at its name`() throws {
                let found = try diagnostics(of: "struct S { var retries = 3 }")

                #expect(found == ["retries: @Coded cannot code `retries` without a written type: write `var retries: <its type>`"])
            }

            @Test func `a constant with a value is diagnosed, and a static one is not`() throws {
                let found = try diagnostics(of: "struct S { let version: Int = 1; static let limit = 3 }")

                #expect(
                    found == [
                        "version: @Coded never writes or reads `version`, a `let` with a value: "
                            + "write `var version: <its type>` to code it, or `static let version` if it is no part of the value"
                    ]
                )
            }

            @Test func `a property inside a condition is diagnosed`() throws {
                let found = try diagnostics(of: "struct S {\n#if DEBUG\nvar trace: String\n#endif\n}")

                #expect(found == ["trace: @Coded cannot code `trace` inside `#if`: declare it outside the condition"])
            }

            @Test func `a tuple of properties is diagnosed`() throws {
                let found = try diagnostics(of: "struct S { var (low, high): (Int, Int) }")

                #expect(found == ["(low, high): @Coded cannot code `(low, high)`: declare each name on its own, with its type"])
            }

            @Test func `a generic record with a change and a rest keeps its arguments, its access and its unknown keys`() throws {
                let made = try expansion("package struct Box<Item> { var item: Item; var change: JSON.Change<String>; @Rest var others: [String: Int] }")
                #expect(
                    made == #"""
                        package struct Coder: JSON::JSON.Coding {
                            private var member0: JSON::JSON.Format.Part<Item.Codec> { JSON::JSON.Format.Part(.init("item"), Item.coder) }
                            private var member1: JSON::JSON.Format.Part<JSON.Change<String>.Codec> { JSON::JSON.Format.Part(.init("change"), JSON.Change<String>.coder) }
                            private var rest: JSON::JSON.Rest<JSON::JSON.Number<Int>> { JSON::JSON.Rest(JSON::JSON.Number<Int>()) }

                            package init() {}

                            package var shape: JSON::JSON.Shape {
                                var trail = JSON::JSON.Shape.Trail()
                                return shape(in: &trail)
                            }

                            package func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                                trail.record(Box<Item>.self, named: "Box") { trail in [member0.shape(in: &trail, presence: .required), member1.shape(in: &trail, presence: .optional)] }
                            }

                            package func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Box<Item> {
                                var output0: (Item)? = nil
                                var output1: (JSON.Change<String>)? = nil
                                var output2: [String: Int] = [:]
                                var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                                while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                    if try member0.read(key, from: &input, into: &output0) { continue }
                                    if try member1.read(key, from: &input, into: &output1) { continue }
                                    try rest.read(key, from: &input, into: &output2)
                                }
                                return Box<Item>(item: try member0.resolve(output0, at: input), change: try member1.resolve(output1, absent: .kept, at: input), others: output2)
                            }

                            package func serialize(_ output: borrowing Box<Item>, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                                var count: Swift.UInt = 0
                                if JSON::JSON.Format.isCounted {
                                    if !member0.omits(output.`item`) { count += 1 }
                                    if !member1.omits(output.`change`) { count += 1 }
                                }
                                var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                                try member0.write(output.`item`, &writing, into: &buffer)
                                try member1.write(output.`change`, &writing, into: &buffer)
                                try rest.write(output.`others`, into: &buffer, separator: &writing, except: [member0.name.text, member1.name.text])
                                try JSON::JSON.Format.end(writing, into: &buffer)
                            }

                            package func json(_ output: borrowing Box<Item>) throws(JSON::JSON.Error) -> JSON::JSON {
                                var members: [(Swift.String, JSON::JSON)] = []
                                try member0.write(output.`item`, into: &members)
                                try member1.write(output.`change`, into: &members)
                                try rest.write(output.`others`, into: &members, except: [member0.name.text, member1.name.text])
                                return JSON::JSON.object(members)
                            }
                        }
                        package static var coder: Self.Coder { Self.Coder() }
                        """#
                )
            }

            @Test func `a record of more than thirty-two members is shaped and read in pieces`() throws {
                let lines = { (indent: String, line: (Int) -> String) in (0..<33).map(line).joined(separator: "\n" + indent) }
                let keys = (0..<33).map { "member\($0).name.text" }.joined(separator: ", ")
                let made = try expansion("struct Wide { \(raw: lines("") { "var p\($0): Int" }); @Rest var others: [String: Bool] }")
                #expect(
                    made == """
                        struct Coder: JSON::JSON.Coding {
                            \(lines("    ") { "private var member\($0): JSON::JSON.Format.Part<JSON::JSON.Number<Int>> { JSON::JSON.Format.Part(.init(\"p\($0)\"), JSON::JSON.Number<Int>()) }" })
                            private var rest: JSON::JSON.Rest<JSON::JSON.Bool> { JSON::JSON.Rest(JSON::JSON.Bool()) }

                            init() {}

                            var shape: JSON::JSON.Shape {
                                var trail = JSON::JSON.Shape.Trail()
                                return shape(in: &trail)
                            }

                            func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                                trail.record(Wide.self, named: "Wide") { trail in var shapes: [JSON::JSON.Shape.Member] = []
                            shapes += self.shapes0(in: &trail)
                                    shapes += self.shapes1(in: &trail)
                            return shapes }
                            }

                            private func shapes0(in trail: inout JSON::JSON.Shape.Trail) -> [JSON::JSON.Shape.Member] {
                                [\((0..<32).map { "member\($0).shape(in: &trail, presence: .required)" }.joined(separator: ", "))]
                            }

                            private func shapes1(in trail: inout JSON::JSON.Shape.Trail) -> [JSON::JSON.Shape.Member] {
                                [member32.shape(in: &trail, presence: .required)]
                            }

                            func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Wide {
                                struct Slots {
                                    \(lines("            ") { "var output\($0): (Int)? = nil" })
                                    var output33: [String: Bool] = [:]
                                }
                                @inline(never)
                                func read(_ key: JSON::JSON.Format.Key, from input: inout JSON::JSON.Format.Input, into slots: inout Slots) throws(JSON::JSON.Format.Failure) -> Swift.Bool {
                                    \(lines("            ") { "if try member\($0).read(key, from: &input, into: &slots.output\($0)) { return true }" })
                                    return false
                                }
                                @inline(never)
                                func resolve(_ slots: inout Slots, at input: borrowing JSON::JSON.Format.Input) throws(JSON::JSON.Format.Failure) {
                                    \(lines("            ") { "slots.output\($0) = try member\($0).resolve(slots.output\($0), at: input)" })
                                }
                                @inline(never)
                                func record(_ slots: consuming Slots) -> Wide {
                                    Wide(\((0..<33).map { "p\($0): slots.output\($0)!" }.joined(separator: ", ")), others: slots.output33)
                                }
                                var slots = Slots()
                                var reading: JSON::JSON.Format.Reading = try JSON::JSON.Format.reading(&input)
                                while let key = try JSON::JSON.Format.key(&reading, from: &input) {
                                    if try read(key, from: &input, into: &slots) { continue }
                                    try rest.read(key, from: &input, into: &slots.output33)
                                }
                                try resolve(&slots, at: input)
                                return record(slots)
                            }

                            func serialize(_ output: borrowing Wide, into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                                var count: Swift.UInt = 0
                                if JSON::JSON.Format.isCounted {
                                    \(lines("            ") { "if !member\($0).omits(output.`p\($0)`) { count += 1 }" })
                                }
                                var writing: JSON::JSON.Format.Writing = try JSON::JSON.Format.writing(count: .init(count), into: &buffer)
                                \(lines("        ") { "try member\($0).write(output.`p\($0)`, &writing, into: &buffer)" })
                                try rest.write(output.`others`, into: &buffer, separator: &writing, except: [\(keys)])
                                try JSON::JSON.Format.end(writing, into: &buffer)
                            }

                            func json(_ output: borrowing Wide) throws(JSON::JSON.Error) -> JSON::JSON {
                                var members: [(Swift.String, JSON::JSON)] = []
                                \(lines("        ") { "try member\($0).write(output.`p\($0)`, into: &members)" })
                                try rest.write(output.`others`, into: &members, except: [\(keys)])
                                return JSON::JSON.object(members)
                            }
                        }
                        static var coder: Self.Coder { Self.Coder() }
                        """
                )
            }

            @Test func `the mark of a rest adds nothing of its own`() {
                let made = JSON_Macros_Implementation::Macro.Rest.expansion(
                    of: "@Rest",
                    providingPeersOf: "var others: [String: Int]" as DeclSyntax,
                    in: BasicMacroExpansionContext()
                )
                #expect(made.isEmpty)
            }

            @Test func `the plugin offers the coded and the rest macro`() {
                #expect(Plugin().providingMacros.map { "\($0)" } == ["Macro", "Rest"])
            }

            @Test func `rest on a property that is no dictionary of texts, or on two, is diagnosed`() throws {
                let reason = "@Coded: @Coded reads `@Rest` on one property of type `[String: Value]`, not on"
                #expect(try diagnostics(of: "struct S { @Rest var all: [Int: Int] }") == ["\(reason) `all`"])
                #expect(try diagnostics(of: "struct S { @Rest var one: [String: Int]; @Rest var two: [String: Int] }") == ["\(reason) `two`"])
            }

            @Test func `a rest on a type that names another format is diagnosed`() throws {
                let found = try diagnostics(of: "struct S { @Rest var others: [String: Int] }", by: "@Coded(CBOR.Format.self)")
                #expect(found == ["@Coded(CBOR.Format.self): `@Rest` is read as JSON only: code this type as CBOR.Format by hand"])
            }

            @Test func `an option the macro does not know is diagnosed`() throws {
                #expect(
                    try diagnostics(of: "struct S { var a: Int }", by: "@Coded(keys: .kebab)")
                        == ["@Coded(keys: .kebab): @Coded reads `keys:` only as `.declared` or `.snake`, not `kebab`"]
                )
                #expect(
                    try diagnostics(of: "struct S { var a: Int }", by: "@Coded(nulls: .kept)")
                        == ["@Coded(nulls: .kept): @Coded reads `nulls:` only as `.written` or `.omitted`, not `kept`"]
                )
            }

            @Test func `a diagnostic is an error of its own name`() throws {
                let context = BasicMacroExpansionContext()
                let group = try #require(("enum S {}" as DeclSyntax).asProtocol((any DeclGroupSyntax).self))
                _ = JSON_Macros_Implementation::Macro.expansion(of: "@Coded", providingMembersOf: group, conformingTo: [], in: context)
                let message = try #require(context.diagnostics.first?.diagMessage)
                #expect(message.severity == .error)
                #expect(message.diagnosticID == MessageID(domain: "JSON", id: "Coded"))
            }

            @Test func `a declaration that is no struct gets no conformance`() throws {
                let group = try #require(("enum S {}" as DeclSyntax).asProtocol((any DeclGroupSyntax).self))
                let made = try JSON_Macros_Implementation::Macro.expansion(
                    of: "@Coded",
                    attachedTo: group,
                    providingExtensionsOf: "S" as TypeSyntax,
                    conformingTo: ["JSON.Coded"],
                    in: BasicMacroExpansionContext()
                )
                #expect(made.isEmpty)
            }

            @Test(arguments: ["class", "actor"])
            func `a declaration that is no struct or enum is diagnosed`(kind: String) throws {
                let found = try diagnostics(of: "\(raw: kind) S {}")

                #expect(found == ["@Coded: @Coded codes only a struct or an enum: remove it from this `\(kind)` and write its `coder` by hand"])
            }

            @Test func `an enum without cases, and a case that cannot be told apart, is diagnosed`() throws {
                #expect(try diagnostics(of: "enum S {}") == ["@Coded: @Coded cannot code `S`: an enum without cases has no value"])
                #expect(
                    try diagnostics(of: "enum S { case a(x: Int); case a(y: Int) }")
                        == ["@Coded: @Coded cannot tell two cases named \"a\" apart: give each its own name with `@Named`"]
                )
            }

            @Test func `an enum with cases gets a conformance`() throws {
                let group = try #require(("enum S { case a }" as DeclSyntax).asProtocol((any DeclGroupSyntax).self))
                let made = try JSON_Macros_Implementation::Macro.expansion(
                    of: "@Coded",
                    attachedTo: group,
                    providingExtensionsOf: "S" as TypeSyntax,
                    conformingTo: ["JSON.Coded"],
                    in: BasicMacroExpansionContext()
                )
                #expect(made.count == 1)
            }

            @Test func `an enum with a raw value that is no text has the coder of that value`() throws {
                #expect(try expansion("enum S: Int { case a, b }").isEmpty)
            }

            @Test func `a public enum gives its coder its access`() throws {
                let made = try expansion("public enum S { case a; case b(Int) }")
                #expect(made.contains("public struct Coder: JSON::JSON.Coding {"))
                #expect(made.contains("public static var coder: Self.Coder { Self.Coder() }"))
                #expect(try expansion("package enum S { case a }").contains("package struct Coder: JSON::JSON.Keying {"))
            }
        }
    }
#endif
