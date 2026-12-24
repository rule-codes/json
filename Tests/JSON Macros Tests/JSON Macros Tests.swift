#if Macros
    import JSON_Macros_Implementation
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacros
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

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

                      public struct Coder: JSON.Coding {
                          private var member0: JSON.Member<JSON.String> { JSON.Member("title", JSON.String()) }
                          private var member1: JSON.Member<JSON.Number<Int>> { JSON.Member("count", JSON.Number<Int>()) }
                          private var member2: JSON.Member<JSON.Array<JSON.String>> { JSON.Member("tags", JSON.Array(JSON.String())) }
                          private var member3: JSON.Member<JSON.Optional<JSON.String>> { JSON.Member("note", JSON.Optional(JSON.String()), absent: .some(nil)) }
                          private var member4: JSON.Member<JSON.Bool> { JSON.Member("done", JSON.Bool(), absent: false) }
                          private var member5: JSON.Member<Owner.Codec> { JSON.Member("owner", Owner.coder) }

                          public init() {}

                          public var shape: JSON.Shape { .object([member0.shape, member1.shape, member2.shape, member3.shape, member4.shape, member5.shape]) }

                          public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Entry {
                              var output0: (String)? = nil
                              var output1: (Int)? = nil
                              var output2: ([String])? = nil
                              var output3: (String?)? = nil
                              var output4: (Bool)? = nil
                              var output5: (Owner)? = nil
                              var isFirst = true
                              while let key = try input.member(isFirst: &isFirst) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  if try member3.read(key, from: &input, into: &output3) { continue }
                                  if try member4.read(key, from: &input, into: &output4) { continue }
                                  if try member5.read(key, from: &input, into: &output5) { continue }
                                  try input.skip()
                              }
                              return Entry(title: try member0.resolve(output0, at: input), count: try member1.resolve(output1, at: input), tags: try member2.resolve(output2, at: input), note: try member3.resolve(output3, at: input), done: try member4.resolve(output4, at: input), owner: try member5.resolve(output5, at: input))
                          }

                          public func serialize(_ output: borrowing Entry, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              var separator = Swift.UInt8(ascii: "{")
                              try member0.write(output.title, into: &buffer, separator: &separator)
                              try member1.write(output.count, into: &buffer, separator: &separator)
                              try member2.write(output.tags, into: &buffer, separator: &separator)
                              try member3.write(output.note, into: &buffer, separator: &separator)
                              try member4.write(output.done, into: &buffer, separator: &separator)
                              try member5.write(output.owner, into: &buffer, separator: &separator)
                              if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                              buffer.append(Swift.UInt8(ascii: "}"))
                          }

                          public func json(_ output: borrowing Entry) throws(JSON.Error) -> JSON {
                              var members: [(Swift.String, JSON)] = []
                              try member0.write(output.title, into: &members)
                              try member1.write(output.count, into: &members)
                              try member2.write(output.tags, into: &members)
                              try member3.write(output.note, into: &members)
                              try member4.write(output.done, into: &members)
                              try member5.write(output.owner, into: &members)
                              return JSON.object(members)
                          }
                      }

                      public static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Entry: JSON.Coded {}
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

                          struct Coder: JSON.Coding {
                              private var member0: JSON.Member<JSON.String> { JSON.Member("title", JSON.String()) }

                              init() {}

                              var shape: JSON.Shape { .object([member0.shape]) }

                              func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Library.Find.Input {
                                  var output0: (String)? = nil
                                  var isFirst = true
                                  while let key = try input.member(isFirst: &isFirst) {
                                      if try member0.read(key, from: &input, into: &output0) { continue }
                                      try input.skip()
                                  }
                                  return Library.Find.Input(try member0.resolve(output0, at: input))
                              }

                              func serialize(_ output: borrowing Library.Find.Input, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                                  var separator = Swift.UInt8(ascii: "{")
                                  try member0.write(output.title, into: &buffer, separator: &separator)
                                  if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                                  buffer.append(Swift.UInt8(ascii: "}"))
                              }

                              func json(_ output: borrowing Library.Find.Input) throws(JSON.Error) -> JSON {
                                  var members: [(Swift.String, JSON)] = []
                                  try member0.write(output.title, into: &members)
                                  return JSON.object(members)
                              }
                          }

                          static var coder: Self.Coder { Self.Coder() }
                        }
                      }
                    }

                    extension Library.Find.Input: JSON.Coded {}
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

                      struct Coder: JSON.Coding {
                          private var member0: JSON.Member<JSON.Tree> { JSON.Member("body", JSON.Tree()) }
                          private var member1: JSON.Member<JSON.Count> { JSON.Member("size", JSON.Count()) }
                          private var member2: JSON.Member<JSON.Optional<JSON.Tree>> { JSON.Member("extra", JSON.Optional(JSON.Tree()), absent: .some(nil)) }

                          init() {}

                          var shape: JSON.Shape { .object([member0.shape, member1.shape, member2.shape]) }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Part {
                              var output0: (JSON)? = nil
                              var output1: (Cardinal)? = nil
                              var output2: (JSON.JSON?)? = nil
                              var isFirst = true
                              while let key = try input.member(isFirst: &isFirst) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  try input.skip()
                              }
                              return Part(body: try member0.resolve(output0, at: input), size: try member1.resolve(output1, at: input), extra: try member2.resolve(output2, at: input))
                          }

                          func serialize(_ output: borrowing Part, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              var separator = Swift.UInt8(ascii: "{")
                              try member0.write(output.body, into: &buffer, separator: &separator)
                              try member1.write(output.size, into: &buffer, separator: &separator)
                              try member2.write(output.extra, into: &buffer, separator: &separator)
                              if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                              buffer.append(Swift.UInt8(ascii: "}"))
                          }

                          func json(_ output: borrowing Part) throws(JSON.Error) -> JSON {
                              var members: [(Swift.String, JSON)] = []
                              try member0.write(output.body, into: &members)
                              try member1.write(output.size, into: &members)
                              try member2.write(output.extra, into: &members)
                              return JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Part: JSON.Coded {}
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

                      struct Coder: JSON.Coding {
                          private var member0: JSON.Member<JSON.Dictionary<Language.Codec, JSON.String>> { JSON.Member("byLanguage", JSON.Dictionary(key: Language.coder, value: JSON.String())) }

                          init() {}

                          var shape: JSON.Shape { .object([member0.shape]) }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Names {
                              var output0: ([Language: String])? = nil
                              var isFirst = true
                              while let key = try input.member(isFirst: &isFirst) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  try input.skip()
                              }
                              return Names(byLanguage: try member0.resolve(output0, at: input))
                          }

                          func serialize(_ output: borrowing Names, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              var separator = Swift.UInt8(ascii: "{")
                              try member0.write(output.byLanguage, into: &buffer, separator: &separator)
                              if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                              buffer.append(Swift.UInt8(ascii: "}"))
                          }

                          func json(_ output: borrowing Names) throws(JSON.Error) -> JSON {
                              var members: [(Swift.String, JSON)] = []
                              try member0.write(output.byLanguage, into: &members)
                              return JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Names: JSON.Coded {}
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

                      struct Coder: JSON.Coding {
                          private var member0: JSON.Member<JSON.String> { JSON.Member("operator", JSON.String()) }
                          private var member1: JSON.Member<JSON.String> { JSON.Member("site", JSON.String()) }

                          init() {}

                          var shape: JSON.Shape { .object([member0.shape, member1.shape]) }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Firm {
                              var output0: (String)? = nil
                              var output1: (String)? = nil
                              var isFirst = true
                              while let key = try input.member(isFirst: &isFirst) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  try input.skip()
                              }
                              return Firm(operator: try member0.resolve(output0, at: input), site: try member1.resolve(output1, at: input))
                          }

                          func serialize(_ output: borrowing Firm, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              var separator = Swift.UInt8(ascii: "{")
                              try member0.write(output.operator, into: &buffer, separator: &separator)
                              try member1.write(output.site, into: &buffer, separator: &separator)
                              if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                              buffer.append(Swift.UInt8(ascii: "}"))
                          }

                          func json(_ output: borrowing Firm) throws(JSON.Error) -> JSON {
                              var members: [(Swift.String, JSON)] = []
                              try member0.write(output.operator, into: &members)
                              try member1.write(output.site, into: &members)
                              return JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Firm: JSON.Coded {}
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

                      struct Coder: JSON.Coding {
                          private var member0: JSON.Member<JSON.String> { JSON.Member("success_url", JSON.String()) }
                          private var member1: JSON.Member<JSON.Array<Item.Codec>> { JSON.Member("line_items", JSON.Array(Item.coder)) }
                          private var member2: JSON.Member<JSON.String> { JSON.Member("line1", JSON.String()) }
                          private var member3: JSON.Member<JSON.Dictionary<JSON.String, JSON.String>> { JSON.Member("metadata", JSON.Dictionary(JSON.String())) }
                          private var member4: JSON.Member<JSON.Optional<JSON.String>> { JSON.Member("customer_email", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil)) }
                          private var member5: JSON.Member<JSON.Optional<JSON.String>> { JSON.Member("url", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil)) }

                          init() {}

                          var shape: JSON.Shape { .object([member0.shape, member1.shape, member2.shape, member3.shape, member4.shape, member5.shape]) }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Session {
                              var output0: (String)? = nil
                              var output1: ([Item])? = nil
                              var output2: (String)? = nil
                              var output3: ([String: String])? = nil
                              var output4: (String?)? = nil
                              var output5: (String?)? = nil
                              var isFirst = true
                              while let key = try input.member(isFirst: &isFirst) {
                                  if try member0.read(key, from: &input, into: &output0) { continue }
                                  if try member1.read(key, from: &input, into: &output1) { continue }
                                  if try member2.read(key, from: &input, into: &output2) { continue }
                                  if try member3.read(key, from: &input, into: &output3) { continue }
                                  if try member4.read(key, from: &input, into: &output4) { continue }
                                  if try member5.read(key, from: &input, into: &output5) { continue }
                                  try input.skip()
                              }
                              return Session(successURL: try member0.resolve(output0, at: input), lineItems: try member1.resolve(output1, at: input), line1: try member2.resolve(output2, at: input), metadata: try member3.resolve(output3, at: input), customerEmail: try member4.resolve(output4, at: input), link: try member5.resolve(output5, at: input))
                          }

                          func serialize(_ output: borrowing Session, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              var separator = Swift.UInt8(ascii: "{")
                              try member0.write(output.successURL, into: &buffer, separator: &separator)
                              try member1.write(output.lineItems, into: &buffer, separator: &separator)
                              try member2.write(output.line1, into: &buffer, separator: &separator)
                              try member3.write(output.metadata, into: &buffer, separator: &separator)
                              try member4.write(output.customerEmail, into: &buffer, separator: &separator)
                              try member5.write(output.link, into: &buffer, separator: &separator)
                              if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                              buffer.append(Swift.UInt8(ascii: "}"))
                          }

                          func json(_ output: borrowing Session) throws(JSON.Error) -> JSON {
                              var members: [(Swift.String, JSON)] = []
                              try member0.write(output.successURL, into: &members)
                              try member1.write(output.lineItems, into: &members)
                              try member2.write(output.line1, into: &members)
                              try member3.write(output.metadata, into: &members)
                              try member4.write(output.customerEmail, into: &members)
                              try member5.write(output.link, into: &members)
                              return JSON.object(members)
                          }
                      }

                      static var coder: Self.Coder { Self.Coder() }
                    }

                    extension Session: JSON.Coded {}
                    """#
                }
            }
        }
    }
#endif
