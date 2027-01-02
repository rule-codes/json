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
            if let choice = declaration.as(EnumDeclSyntax.self) { return Self.expansion(of: node, for: choice, in: context) }
            guard let record = declaration.as(StructDeclSyntax.self) else {
                let kind = declaration.introducer.text
                Self.report(Message(text: "@Coded codes only a struct or an enum: remove it from this `\(kind)` and write its `coder` by hand"), at: node, in: context)
                return []
            }
            for refusal in Derivation.Refusal.members(of: record) + Derivation.Refusal.options(of: node) + Derivation.Refusal.names(of: record, attribute: node) {
                Self.report(Message(text: refusal.reason), at: refusal.node, in: context)
            }
            let name = Derivation.output(of: record, in: context)
            let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            let members = Member.all(of: record, named: name, keys: Self.keys(in: node), nulls: Self.nulls(in: node))
            let labels = record.labels(for: members.map(\.name))
            let lines = { (separator: String, line: (Int, Member) -> String) in
                members.enumerated().map { line($0, $1) }.joined(separator: separator)
            }
            let rests = members.enumerated().filter { $0.element.isRest }
            for (index, member) in rests where member.restValue == nil || index != rests.first?.offset {
                Self.report(Message(text: "@Coded reads `@Rest` on one property of type `[String: Value]`, not on `\(member.name)`"), at: node, in: context)
                return []
            }
            for (_, member) in rests where !member.others.isEmpty || member.conversion != nil {
                Self.report(Message(text: "@Coded reads no name and no conversion on `\(member.name)`, which takes every other member: remove `@Also` and `@By`"), at: node, in: context)
                return []
            }
            let rest = rests.first
            let restType = rest.flatMap(\.element.restValue)
            let named = members.enumerated().filter { !$0.element.isRest }
            let held = restType.map { "private var rest: JSON::JSON.Rest<\(Member.coding(for: $0))> { JSON::JSON.Rest(\(Member.coder(for: $0))) }" }
            let properties = (named.map { "private var member\($0.offset): JSON::JSON.Format.Part<\($0.element.coding)> { \($0.element.expression) }" } + [held].compactMap { $0 })
                .joined(separator: "\n    ")
            let unmatched = rest.map { "try rest.read(key, from: &input, into: &output\($0.offset))" }
            let keys = named.flatMap { ["member\($0.offset).name.text"] + $0.element.others.map(\.key) }.joined(separator: ", ")
            let trailing = rest.map {
                "try rest.write(output.`\($0.element.name)`, into: &buffer, separator: &writing, except: [\(keys)])"
            }
            let derivation = Derivation(
                format: "JSON::JSON.Format",
                output: name,
                parts: zip(members, labels).enumerated().map { index, pair in
                    .init(
                        index: index,
                        label: pair.1,
                        type: pair.0.type.trimmedDescription,
                        member: "member\(index)",
                        absent: pair.0.fallback,
                        value: "output.`\(pair.0.name)`",
                        isRead: !pair.0.isRest,
                        others: pair.0.others.map(\.text)
                    )
                },
                unmatched: unmatched,
                trailing: trailing
            )
            let trees = lines("\n        ") { index, member in
                member.isRest
                    ? "try rest.write(output.`\(member.name)`, into: &members, except: [\(keys)])"
                    : "try member\(index).write(output.`\(member.name)`, into: &members)"
            }
            let keyword = members.isEmpty ? "let" : "var"
            let title = record.name.trimmedDescription.filter { $0 != "`" }
            let shaping = Self.shaping(of: name, titled: title, access: access, members: named.map { ($0.offset, $0.element.fallback == nil) })
            return [
                Self.declaration(
                    """
                    \(access)struct Coder: JSON::JSON.Coding {
                        \(properties)

                        \(access)init() {}

                        \(access)var shape: JSON::JSON.Shape {
                            var trail = JSON::JSON.Shape.Trail()
                            return shape(in: &trail)
                        }

                        \(Self.nested(shaping))

                        \(access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(name) {
                            \(Self.nested(Self.nested(derivation.parse)))
                        }

                        \(access)func serialize(_ output: borrowing \(name), into buffer: inout [Swift.UInt8]) throws(JSON::JSON.Error) {
                            \(Self.nested(Self.nested(derivation.serialize)))
                        }

                        \(access)func json(_ output: borrowing \(name)) throws(JSON::JSON.Error) -> JSON::JSON {
                            \(keyword) members: [(Swift.String, JSON::JSON)] = []
                            \(trees)
                            return JSON::JSON.object(members)
                        }
                    }
                    """
                ),
                Self.declaration("\(access)static var coder: Self.Coder { Self.Coder() }"),
            ] + Self.others(than: record, named: name, attribute: node, in: context)
        }
    }

    extension Macro {
        private static func expansion(of node: AttributeSyntax, for choice: EnumDeclSyntax, in context: some MacroExpansionContext) -> [DeclSyntax] {
            let name = Derivation.output(of: choice, in: context)
            guard let record = Derivation.Record(choice, named: name, attribute: node), !record.isUninhabited else {
                Self.report(Message(text: "@Coded cannot code `\(choice.name.text)`: an enum without cases has no value"), at: node, in: context)
                return []
            }
            for refusal in Derivation.Refusal.options(of: node) + Derivation.Refusal.cases(of: choice, attribute: node) {
                Self.report(Message(text: refusal.reason), at: refusal.node, in: context)
            }
            let title = choice.name.trimmedDescription.filter { $0 != "`" }
            let own = Choice(record, titled: title).coder.map {
                [Self.declaration($0), Self.declaration("\(record.access)static var coder: Self.Coder { Self.Coder() }")]
            }
            return (own ?? []) + record.functions(for: node.formats).map(Self.declaration)
        }
    }

    extension Macro {
        static func others(than declaration: some DeclGroupSyntax, named name: String, attribute node: AttributeSyntax, in context: some MacroExpansionContext) -> [DeclSyntax] {
            let formats = node.formats
            guard !formats.isEmpty, let record = Derivation.Record(declaration, named: name, attribute: node, owned: ["Rest"]) else { return [] }
            if let foreign = record.foreign {
                Self.report(Message(text: "`@\(foreign)` is read as JSON only: code this type as \(formats[0]) by hand"), at: node, in: context)
                return []
            }
            return record.functions(for: formats).map(Self.declaration)
        }
    }

    extension Macro {
        private static func nested(_ text: String) -> String {
            text.split(separator: "\n", omittingEmptySubsequences: false)
                .enumerated()
                .map { $0.offset == 0 || $0.element.isEmpty ? String($0.element) : "    \($0.element)" }
                .joined(separator: "\n")
        }

        private static func declaration(_ text: String) -> DeclSyntax { "\(raw: text)" }

        private static func report(_ message: Message, at node: some SyntaxProtocol, in context: some MacroExpansionContext) {
            context.diagnose(Diagnostic(node: node, message: message))
        }
    }

    extension Macro {
        static func keys(in node: AttributeSyntax) -> Member.Keys { node.option("keys") == "snake" ? .snake : .declared }

        static func nulls(in node: AttributeSyntax) -> Member.Nulls { node.option("nulls") == "omitted" ? .omitted : .written }
    }

    extension Macro: ExtensionMacro {
        public static func expansion(
            of node: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws -> [ExtensionDeclSyntax] {
            let isCoded = declaration.as(EnumDeclSyntax.self).map { !$0.cases.isEmpty } ?? declaration.is(StructDeclSyntax.self)
            guard isCoded, !protocols.isEmpty else { return [] }
            return [try ExtensionDeclSyntax("extension \(type.trimmed): JSON::JSON.Coded {}")]
        }
    }

    extension Macro {
        public static var formatMode: FormatMode { .disabled }
    }
#endif
