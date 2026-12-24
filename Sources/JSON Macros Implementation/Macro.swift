#if Macros
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros

    public enum Macro {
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
            let labels = record.labels(for: members.map(\.name))
            let lines = { (indent: Int, line: (Int, Member) -> String) in
                members.enumerated().map { line($0, $1) }.joined(separator: "\n" + String(repeating: " ", count: indent))
            }
            let properties = lines(4) { "private var member\($0): JSON.Member<\(Member.coding(for: $1.type))> { \($1.expression) }" }
            let slots = lines(8) { "var output\($0): (\($1.type.trimmedDescription))? = nil" }
            let reads = lines(12) { index, _ in "if try member\(index).read(key, from: &input, into: &output\(index)) { continue }" }
            let writes = lines(8) { "try member\($0).write(output.\($1.name), into: &buffer, separator: &separator)" }
            let trees = lines(8) { "try member\($0).write(output.\($1.name), into: &members)" }
            let keyword = members.isEmpty ? "let" : "var"
            let shapes = members.indices.map { "member\($0).shape" }.joined(separator: ", ")
            let values = members.indices.map { "\(labels[$0].map { "\($0): " } ?? "")try member\($0).resolve(output\($0), at: input)" }
            return [
                """
                \(raw: access)struct Coder: JSON.Coding {
                    \(raw: properties)

                    \(raw: access)init() {}

                    \(raw: access)var shape: JSON.Shape { .object([\(raw: shapes)]) }

                    \(raw: access)func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> \(raw: name) {
                        \(raw: slots)
                        var isFirst = true
                        while let \(raw: members.isEmpty ? "_" : "key") = try input.member(isFirst: &isFirst) {
                            \(raw: reads)
                            try input.skip()
                        }
                        return \(raw: name)(\(raw: values.joined(separator: ", ")))
                    }

                    \(raw: access)func serialize(_ output: borrowing \(raw: name), into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                        \(raw: keyword) separator = Swift.UInt8(ascii: "{")
                        \(raw: writes)
                        if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                        buffer.append(Swift.UInt8(ascii: "}"))
                    }

                    \(raw: access)func json(_ output: borrowing \(raw: name)) throws(JSON.Error) -> JSON {
                        \(raw: keyword) members: [(Swift.String, JSON)] = []
                        \(raw: trees)
                        return JSON.object(members)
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

    extension Macro {
        public static var formatMode: FormatMode { .disabled }
    }
#endif
