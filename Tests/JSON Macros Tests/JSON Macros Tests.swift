import JSON_Macros_Implementation
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacroExpansion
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
            "Coded": MacroSpec(type: CodedMacro.self, conformances: ["JSON.Coded"]),
            "Absent": MacroSpec(type: AbsentMacro.self),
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
                      public let object = JSON.Object(
                          JSON.Member("title", JSON.String()),
                          JSON.Member("count", JSON.Number<Int>()),
                          JSON.Member("tags", JSON.Array(JSON.String())),
                          JSON.Member("note", JSON.Optional(JSON.String()), absent: .some(nil)),
                          JSON.Member("done", JSON.Bool(), absent: false),
                          JSON.Member("owner", Owner.coder)
                      )

                      public init() {
                      }

                      public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Entry {
                          let output = try object.parse(&input)
                          return Entry(title: output.0, count: output.1, tags: output.2, note: output.3, done: output.4, owner: output.5)
                      }

                      public func serialize(_ output: borrowing Entry, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                          try object.serialize((output.title, output.count, output.tags, output.note, output.done, output.owner), into: &buffer)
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

                          func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Library.Find.Input {
                              let output = try object.parse(&input)
                              return Library.Find.Input(output)
                          }

                          func serialize(_ output: borrowing Library.Find.Input, into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                              try object.serialize(output.title, into: &buffer)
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
    }
}
