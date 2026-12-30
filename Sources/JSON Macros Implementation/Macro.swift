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
            guard let record = declaration.as(StructDeclSyntax.self) else {
                let kind = declaration.introducer.text
                Self.report(Message(text: "@Coded codes only a struct: remove it from this `\(kind)` and write its `coder` by hand"), at: node, in: context)
                return []
            }
            Self.reportUncoded(in: record, context: context)
            let arguments = record.genericParameterClause.map { "<" + $0.parameters.map(\.name.text).joined(separator: ", ") + ">" } ?? ""
            let bare = record.name.trimmedDescription
            let name = (["Coder", "Codec", "Input", "Output", "Buffer", "Failure", "Body"].contains(bare) ? context.owners : []).map { $0 + "." }.joined() + bare + arguments
            let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            let members = Member.all(of: record, keys: Self.keys(in: node, context: context), nulls: Self.nulls(in: node, context: context))
            let labels = record.labels(for: members.map(\.name))
            let lines = { (separator: String, line: (Int, Member) -> String) in
                members.enumerated().map { line($0, $1) }.joined(separator: separator)
            }
            let rests = members.enumerated().filter { $0.element.isRest }
            for (index, member) in rests where member.restValue == nil || index != rests.first?.offset {
                Self.report(Message(text: "@Coded reads `@Rest` on one property of type `[String: Value]`, not on `\(member.name)`"), at: node, in: context)
                return []
            }
            let rest = rests.first
            let restType = rest.flatMap(\.element.restValue)
            let named = members.enumerated().filter { !$0.element.isRest }
            let held = restType.map { "private var rest: JSON::JSON.Rest<\(Member.coding(for: $0))> { JSON::JSON.Rest(\(Member.coder(for: $0))) }" }
            let properties = (named.map { "private var member\($0.offset): JSON::JSON.Member<\(Member.coding(for: $0.element.type))> { \($0.element.expression) }" } + [held].compactMap { $0 })
                .joined(separator: "\n    ")
            let isLarge = named.count > Self.piece
            let prefix = isLarge ? "slots." : ""
            let slots = lines("\n    ") { index, member in
                member.isRest ? "var output\(index): \(member.type.trimmedDescription) = [:]" : "var output\(index): (\(member.type.trimmedDescription))? = nil"
            }
            let unmatched = rest.map { "try rest.read(key, from: &input, into: &\(prefix)output\($0.offset))" } ?? "try input.skip()"
            let keys = named.map { "member\($0.offset).key" }.joined(separator: ", ")
            let writes = lines("\n        ") { index, member in
                member.isRest
                    ? "try rest.write(output.`\(member.name)`, into: &buffer, separator: &separator, except: [\(keys)])"
                    : "try member\(index).write(output.`\(member.name)`, into: &buffer, separator: &separator)"
            }
            let trees = lines("\n        ") { index, member in
                member.isRest
                    ? "try rest.write(output.`\(member.name)`, into: &members, except: [\(keys)])"
                    : "try member\(index).write(output.`\(member.name)`, into: &members)"
            }
            let keyword = members.isEmpty ? "let" : "var"
            let title = bare.filter { $0 != "`" }
            let values = zip(members, labels).enumerated().map { index, pair in
                let label = pair.1.map { "\($0): " } ?? ""
                if pair.0.isRest { return "\(label)\(prefix)output\(index)" }
                return isLarge ? "\(label)slots.output\(index)!" : "\(label)try member\(index).resolve(output\(index), at: input)"
            }
            let construction = "\(name)(\(values.joined(separator: ", ")))"
            let offsets = named.map(\.offset)
            let parsing =
                isLarge
                ? Self.splitParsing(of: name, access: access, offsets: offsets, slots: slots, unmatched: unmatched, construction: construction)
                : """
                \(access)func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> \(name) {
                    \(slots)
                    var place = JSON::JSON.Span.Stream.Place.first
                    while let \(members.isEmpty ? "_" : "key") = try input.member(at: &place) {
                        \(offsets.map { "if try member\($0).read(key, from: &input, into: &output\($0)) { continue }" }.joined(separator: "\n        "))
                        \(unmatched)
                    }
                    return \(construction)
                }
                """
            let shaping = Self.shaping(of: name, titled: title, access: access, offsets: offsets)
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

                        \(Self.nested(parsing))

                        \(access)func serialize(_ output: borrowing \(name), into buffer: inout [Byte::Byte]) throws(JSON::JSON.Error) {
                            \(keyword) separator = ASCII::ASCII.Code.leftBrace.byte
                            \(writes)
                            if separator == ASCII::ASCII.Code.leftBrace.byte { buffer.append(separator) }
                            buffer.append(ASCII::ASCII.Code.rightBrace.byte)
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
            ]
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

        private static func reportUncoded(in record: StructDeclSyntax, context: some MacroExpansionContext) {
            for name in record.unannotated {
                let text = "@Coded cannot code `\(name.text)` without a written type: write `var \(name.text): <its type>`"
                Self.report(Message(text: text), at: name, in: context)
            }
            for name in record.constants {
                let text =
                    "@Coded never writes or reads `\(name.text)`, a `let` with a value: "
                    + "write `var \(name.text): <its type>` to code it, or `static let \(name.text)` if it is no part of the value"
                Self.report(Message(text: text), at: name, in: context)
            }
            for pattern in record.destructured {
                let text = "@Coded cannot code `\(pattern.trimmedDescription)`: declare each name on its own, with its type"
                Self.report(Message(text: text), at: pattern, in: context)
            }
            for name in record.conditional {
                let text = "@Coded cannot code `\(name.text)` inside `#if`: declare it outside the condition"
                Self.report(Message(text: text), at: name, in: context)
            }
        }

        private static func report(_ message: Message, at node: some SyntaxProtocol, in context: some MacroExpansionContext) {
            context.diagnose(Diagnostic(node: node, message: message))
        }
    }

    extension Macro {
        static func keys(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Keys {
            switch node.option("keys") {
            case nil, "declared": return .declared
            case "snake": return .snake

            case let other?:
                Self.report(Message(text: "@Coded reads `keys:` only as `.declared` or `.snake`, not `\(other)`"), at: node, in: context)
                return .declared
            }
        }

        static func nulls(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Nulls {
            switch node.option("nulls") {
            case nil, "written": return .written
            case "omitted": return .omitted

            case let other?:
                Self.report(Message(text: "@Coded reads `nulls:` only as `.written` or `.omitted`, not `\(other)`"), at: node, in: context)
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
