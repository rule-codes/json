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
            let name = (["Coder", "Codec", "Input", "Output", "Buffer", "Failure", "Body"].contains(bare) ? context.owners : []).map { $0 + "." }.joined() + bare + arguments
            let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            let members = Member.all(of: record, keys: Self.keys(in: node, context: context), nulls: Self.nulls(in: node, context: context))
            let labels = record.labels(for: members.map(\.name))
            let lines = { (indent: Int, line: (Int, Member) -> String) in
                members.enumerated().map { line($0, $1) }.joined(separator: "\n" + String(repeating: " ", count: indent))
            }
            let rests = members.enumerated().filter { $0.element.isRest }
            for (index, member) in rests where member.restValue == nil || index != rests.first?.offset {
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Coded reads `@Rest` on one property of type `[String: Value]`, not on `\(member.name)`")))
                return []
            }
            let rest = rests.first
            let restType = rest.flatMap(\.element.restValue)
            let named = members.enumerated().filter { !$0.element.isRest }
            let each = { (indent: Int, line: (Int, Member) -> String) in
                named.map { line($0.offset, $0.element) }.joined(separator: "\n" + String(repeating: " ", count: indent))
            }
            let held = restType.map { "private var rest: JSON::JSON.Rest<\(Member.coding(for: $0))> { JSON::JSON.Rest(\(Member.coder(for: $0))) }" }
            let properties = (named.map { "private var member\($0.offset): JSON::JSON.Member<\(Member.coding(for: $0.element.type))> { \($0.element.expression) }" } + [held].compactMap { $0 })
                .joined(separator: "\n    ")
            let slots = lines(8) { index, member in
                member.isRest ? "var output\(index): \(member.type.trimmedDescription) = [:]" : "var output\(index): (\(member.type.trimmedDescription))? = nil"
            }
            let reads = each(12) { index, _ in "if try member\(index).read(key, from: &input, into: &output\(index)) { continue }" }
            let unmatched = rest.map { "try rest.read(key, from: &input, into: &output\($0.offset))" } ?? "try input.skip()"
            let keys = named.map { "member\($0.offset).key" }.joined(separator: ", ")
            let writes = lines(8) { index, member in
                member.isRest
                    ? "try rest.write(output.`\(member.name)`, into: &buffer, separator: &separator, except: [\(keys)])"
                    : "try member\(index).write(output.`\(member.name)`, into: &buffer, separator: &separator)"
            }
            let trees = lines(8) { index, member in
                member.isRest
                    ? "try rest.write(output.`\(member.name)`, into: &members, except: [\(keys)])"
                    : "try member\(index).write(output.`\(member.name)`, into: &members)"
            }
            let keyword = members.isEmpty ? "let" : "var"
            let shapes = named.map { "member\($0.offset).shape(in: &trail)" }.joined(separator: ", ")
            let title = bare.filter { $0 != "`" }
            let values = members.indices.map { index in
                let label = labels[index].map { "\($0): " } ?? ""
                return members[index].isRest ? "\(label)output\(index)" : "\(label)try member\(index).resolve(output\(index), at: input)"
            }
            return [
                """
                \(raw: access)struct Coder: JSON::JSON.Coding {
                    \(raw: properties)

                    \(raw: access)init() {}

                    \(raw: access)var shape: JSON::JSON.Shape {
                        var trail = JSON::JSON.Shape.Trail()
                        return shape(in: &trail)
                    }

                    \(raw: access)func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
                        trail.record(\(raw: name).self, named: "\(raw: title)") { \(raw: named.isEmpty ? "_" : "trail") in [\(raw: shapes)] }
                    }

                    \(raw: access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(raw: name) {
                        \(raw: slots)
                        var isFirst = true
                        while let \(raw: members.isEmpty ? "_" : "key") = try input.member(isFirst: &isFirst) {
                            \(raw: reads)
                            \(raw: unmatched)
                        }
                        return \(raw: name)(\(raw: values.joined(separator: ", ")))
                    }

                    \(raw: access)func serialize(_ output: borrowing \(raw: name), into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                        \(raw: keyword) separator = Swift.UInt8(ascii: "{")
                        \(raw: writes)
                        if separator == Swift.UInt8(ascii: "{") { buffer.append(separator) }
                        buffer.append(Swift.UInt8(ascii: "}"))
                    }

                    \(raw: access)func json(_ output: borrowing \(raw: name)) throws(JSON::JSON.Error) -> JSON::JSON {
                        \(raw: keyword) members: [(Swift.String, JSON::JSON)] = []
                        \(raw: trees)
                        return JSON::JSON.object(members)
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
            return [try ExtensionDeclSyntax("extension \(type.trimmed): JSON::JSON.Coded {}")]
        }
    }

    extension Macro {
        public static var formatMode: FormatMode { .disabled }
    }
#endif
