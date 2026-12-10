import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public enum CodedMacro {}

extension CodedMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) -> [DeclSyntax] {
        guard let record = declaration.as(StructDeclSyntax.self) else { return [] }
        let name = (Self.owners(in: context) + [record.name.trimmedDescription]).joined(separator: ".")
        let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
        let members = Member.all(of: record, keys: Self.keys(in: node, context: context), nulls: Self.nulls(in: node, context: context))
        let list = members.map(\.expression).joined(separator: ",\n")
        let labels = Member.labels(of: record, for: members)
        let arguments = members.indices.map { "\(labels[$0].map { "\($0): " } ?? "")output\(members.count == 1 ? "" : ".\($0)")" }
        let values = members.map { "output.\($0.name)" }
        let tuple = values.count == 1 ? values[0] : "(\(values.joined(separator: ", ")))"
        return [
            """
            \(raw: access)struct Coder: JSON.Coding {
                \(raw: access)let object = JSON.Object(
                    \(raw: list)
                )

                \(raw: access)init() {}

                \(raw: access)func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> \(raw: name) {
                    \(raw: members.isEmpty ? "_" : "let output") = try object.parse(&input)
                    return \(raw: name)(\(raw: arguments.joined(separator: ", ")))
                }

                \(raw: access)func serialize(_ output: borrowing \(raw: name), into buffer: inout [Swift.UInt8]) throws(JSON.Error) {
                    try object.serialize(\(raw: tuple), into: &buffer)
                }
            }
            """,
            "\(raw: access)static var coder: Self.Coder { Self.Coder() }",
        ]
    }
}

extension CodedMacro {
    static func option(_ label: String, in node: AttributeSyntax) -> String? {
        guard case .argumentList(let arguments) = node.arguments,
            let argument = arguments.first(where: { $0.label?.text == label })
        else { return nil }
        if let member = argument.expression.as(MemberAccessExprSyntax.self) {
            return member.declName.baseName.text
        }
        return argument.expression.trimmedDescription
    }

    static func keys(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Keys {
        switch option("keys", in: node) {
        case nil, "declared": return .declared
        case "snake": return .snake

        case let other?:
            context.diagnose(Diagnostic(node: node, message: Message(text: "@Coded reads `keys:` only as `.declared` or `.snake`, not `\(other)`")))
            return .declared
        }
    }

    static func nulls(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Nulls {
        switch option("nulls", in: node) {
        case nil, "written": return .written
        case "omitted": return .omitted

        case let other?:
            context.diagnose(Diagnostic(node: node, message: Message(text: "@Coded reads `nulls:` only as `.written` or `.omitted`, not `\(other)`")))
            return .written
        }
    }
}

extension CodedMacro {
    static func owners(in context: some MacroExpansionContext) -> [String] {
        context.lexicalContext.reversed().compactMap { node -> String? in
            if let owner = node.as(StructDeclSyntax.self) { return owner.name.trimmedDescription }
            if let owner = node.as(EnumDeclSyntax.self) { return owner.name.trimmedDescription }
            if let owner = node.as(ClassDeclSyntax.self) { return owner.name.trimmedDescription }
            if let owner = node.as(ActorDeclSyntax.self) { return owner.name.trimmedDescription }
            if let owner = node.as(ExtensionDeclSyntax.self) { return owner.extendedType.trimmedDescription }
            return nil
        }
    }
}

extension CodedMacro: ExtensionMacro {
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
