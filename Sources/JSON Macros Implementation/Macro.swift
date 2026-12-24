#if Macros
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros

    public enum Macro {
        public static var formatMode: FormatMode { .disabled }
    }

    extension Macro: MemberMacro {
        public static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            guard let record = declaration.as(StructDeclSyntax.self) else { return [] }
            let arguments = record.genericParameterClause.map { "<" + $0.parameters.map(\.name.text).joined(separator: ", ") + ">" } ?? ""
            let bare = record.name.trimmedDescription
            let name = (["Coder", "Input", "Output", "Buffer", "Failure"].contains(bare) ? context.owners : []).map { $0 + "." }.joined() + bare + arguments
            let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            let members = Member.all(of: record, keys: Self.keys(in: node, context: context), nulls: Self.nulls(in: node, context: context))
            let list = members.map(\.expression).joined(separator: ",\n        ")
            let labels = record.labels(for: members.map(\.name))
            let parts = members.count == 1 ? ["output"] : members.indices.map { "output\($0)" }
            let pattern = members.isEmpty ? "_" : members.count == 1 ? "let output" : "let (\(parts.joined(separator: ", ")))"
            let values = members.indices.map { "\(labels[$0].map { "\($0): " } ?? "")\(parts[$0])" }
            let outputs = members.map { "output.\($0.name)" }
            let tuple = outputs.count == 1 ? outputs[0] : "(\(outputs.joined(separator: ", ")))"
            return [
                """
                \(raw: access)struct Coder: JSON.Coding {
                    let object = JSON.Object(
                        \(raw: list)
                    )

                    \(raw: access)init() {}

                    \(raw: access)var shape: JSON.Shape { object.shape }

                    \(raw: access)func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> \(raw: name) {
                        \(raw: pattern) = try object.parse(&input)
                        return \(raw: name)(\(raw: values.joined(separator: ", ")))
                    }

                    \(raw: access)func serialize(_ output: borrowing \(raw: name), into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                        try object.serialize(\(raw: tuple), into: &buffer)
                    }

                    \(raw: access)func json(_ output: borrowing \(raw: name)) throws(JSON.Error) -> JSON {
                        try object.json(\(raw: tuple))
                    }
                }
                """,
                "\(raw: access)static var coder: Self.Coder { Self.Coder() }",
            ]
        }
    }

    extension Macro {
        static func keys(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Keys {
            switch node.option("keys") {
            case nil, "declared": return .declared
            case "snake": return .snake

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Coded reads `keys:` only as `.declared` or `.snake`, not `\(other)`")))
                return .declared
            }
        }

        static func nulls(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Nulls {
            switch node.option("nulls") {
            case nil, "written": return .written
            case "omitted": return .omitted

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Coded reads `nulls:` only as `.written` or `.omitted`, not `\(other)`")))
                return .written
            }
        }
    }

    extension Macro: ExtensionMacro {
        public static func expansion(
            of node: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws -> [ExtensionDeclSyntax] {
            guard declaration.is(StructDeclSyntax.self), !protocols.isEmpty else { return [] }
            return [try ExtensionDeclSyntax("extension \(type.trimmed): JSON.Coded {}")]
        }
    }
#endif
