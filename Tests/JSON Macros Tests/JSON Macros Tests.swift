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
                          let object = JSON.Object(
                              JSON.Member("title", JSON.String()),
                              JSON.Member("count", JSON.Number<Int>()),
                              JSON.Member("tags", JSON.Array(JSON.String())),
                              JSON.Member("note", JSON.Optional(JSON.String()), absent: .some(nil)),
                              JSON.Member("done", JSON.Bool(), absent: false),
                              JSON.Member("owner", Owner.coder)
                          )

                          public init() {
                          }

                          public var shape: JSON.Shape {
                            object.shape
                          }

                          public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Entry {
                              let output = try object.parse(&input)
                              return Entry(title: output.0, count: output.1, tags: output.2, note: output.3, done: output.4, owner: output.5)
                          }

                          public func serialize(_ output: borrowing Entry, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize((output.title, output.count, output.tags, output.note, output.done, output.owner), into: &buffer)
                          }

                          public func json(_ output: borrowing Entry) throws(JSON.Error) -> JSON {
                              try object.json((output.title, output.count, output.tags, output.note, output.done, output.owner))
                          }
                      }

                      public static var coder: Self.Coder {
                        Self.Coder()
                      }
                    }

                    extension Entry: JSON.Coded {
                    }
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
                              let object = JSON.Object(
                                  JSON.Member("title", JSON.String())
                              )

                              init() {
                              }

                              var shape: JSON.Shape {
                                object.shape
                              }

                              func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Library.Find.Input {
                                  let output = try object.parse(&input)
                                  return Library.Find.Input(output)
                              }

                              func serialize(_ output: borrowing Library.Find.Input, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                                  try object.serialize(output.title, into: &buffer)
                              }

                              func json(_ output: borrowing Library.Find.Input) throws(JSON.Error) -> JSON {
                                  try object.json(output.title)
                              }
                          }

                          static var coder: Self.Coder {
                            Self.Coder()
                          }
                        }
                      }
                    }

                    extension Library.Find.Input: JSON.Coded {
                    }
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
                          let object = JSON.Object(
                              JSON.Member("body", JSON.Tree()),
                              JSON.Member("size", JSON.Count()),
                              JSON.Member("extra", JSON.Optional(JSON.Tree()), absent: .some(nil))
                          )

                          init() {
                          }

                          var shape: JSON.Shape {
                            object.shape
                          }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Part {
                              let output = try object.parse(&input)
                              return Part(body: output.0, size: output.1, extra: output.2)
                          }

                          func serialize(_ output: borrowing Part, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize((output.body, output.size, output.extra), into: &buffer)
                          }

                          func json(_ output: borrowing Part) throws(JSON.Error) -> JSON {
                              try object.json((output.body, output.size, output.extra))
                          }
                      }

                      static var coder: Self.Coder {
                        Self.Coder()
                      }
                    }

                    extension Part: JSON.Coded {
                    }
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
                          let object = JSON.Object(
                              JSON.Member("byLanguage", JSON.Dictionary(key: Language.coder, value: JSON.String()))
                          )

                          init() {
                          }

                          var shape: JSON.Shape {
                            object.shape
                          }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Names {
                              let output = try object.parse(&input)
                              return Names(byLanguage: output)
                          }

                          func serialize(_ output: borrowing Names, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize(output.byLanguage, into: &buffer)
                          }

                          func json(_ output: borrowing Names) throws(JSON.Error) -> JSON {
                              try object.json(output.byLanguage)
                          }
                      }

                      static var coder: Self.Coder {
                        Self.Coder()
                      }
                    }

                    extension Names: JSON.Coded {
                    }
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
                          let object = JSON.Object(
                              JSON.Member("operator", JSON.String()),
                              JSON.Member("site", JSON.String())
                          )

                          init() {
                          }

                          var shape: JSON.Shape {
                            object.shape
                          }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Firm {
                              let output = try object.parse(&input)
                              return Firm(operator: output.0, site: output.1)
                          }

                          func serialize(_ output: borrowing Firm, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize((output.operator, output.site), into: &buffer)
                          }

                          func json(_ output: borrowing Firm) throws(JSON.Error) -> JSON {
                              try object.json((output.operator, output.site))
                          }
                      }

                      static var coder: Self.Coder {
                        Self.Coder()
                      }
                    }

                    extension Firm: JSON.Coded {
                    }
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
                          let object = JSON.Object(
                              JSON.Member("success_url", JSON.String()),
                              JSON.Member("line_items", JSON.Array(Item.coder)),
                              JSON.Member("line1", JSON.String()),
                              JSON.Member("metadata", JSON.Dictionary(JSON.String())),
                              JSON.Member("customer_email", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil)),
                              JSON.Member("url", JSON.Optional(JSON.String(), nulls: .omitted), absent: .some(nil))
                          )

                          init() {
                          }

                          var shape: JSON.Shape {
                            object.shape
                          }

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Session {
                              let output = try object.parse(&input)
                              return Session(successURL: output.0, lineItems: output.1, line1: output.2, metadata: output.3, customerEmail: output.4, link: output.5)
                          }

                          func serialize(_ output: borrowing Session, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize((output.successURL, output.lineItems, output.line1, output.metadata, output.customerEmail, output.link), into: &buffer)
                          }

                          func json(_ output: borrowing Session) throws(JSON.Error) -> JSON {
                              try object.json((output.successURL, output.lineItems, output.line1, output.metadata, output.customerEmail, output.link))
                          }
                      }

                      static var coder: Self.Coder {
                        Self.Coder()
                      }
                    }

                    extension Session: JSON.Coded {
                    }
                    """#
                }
            }
        }
    }
#endif
