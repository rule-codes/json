import SwiftSyntax

extension CodedMacro {
    struct Member {
        let name: String
        let type: TypeSyntax
        let absent: String?
    }
}

extension CodedMacro.Member {
    static func all(of record: StructDeclSyntax) -> [Self] {
        record.memberBlock.members.flatMap { member -> [Self] in
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                !variable.modifiers.contains(where: { $0.name.text == "static" })
            else { return [] }
            let absent = Self.absent(in: variable.attributes)
            return variable.bindings.compactMap { binding in
                guard binding.accessorBlock == nil,
                    let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.trimmedDescription,
                    let type = binding.typeAnnotation?.type.trimmed
                else { return nil }
                return Self(name: name, type: type, absent: absent)
            }
        }
    }

    static func absent(in attributes: AttributeListSyntax) -> String? {
        attributes.lazy.compactMap { element -> String? in
            guard case .attribute(let attribute) = element,
                attribute.attributeName.trimmedDescription == "Absent",
                case .argumentList(let arguments) = attribute.arguments
            else { return nil }
            return arguments.first?.expression.trimmedDescription
        }.first
    }

    static func coder(for type: TypeSyntax) -> String {
        if let optional = type.as(OptionalTypeSyntax.self) {
            return "JSON.Nullable(\(coder(for: optional.wrappedType.trimmed)))"
        }
        if let array = type.as(ArrayTypeSyntax.self) {
            return "JSON.Elements(\(coder(for: array.element.trimmed)))"
        }
        let name = type.trimmedDescription
        switch name {
        case "String", "Swift.String": return "JSON.Text()"
        case "Bool", "Swift.Bool": return "JSON.Boolean()"

        case "Int", "Int64", "Double", "Float", "Swift.Int", "Swift.Int64", "Swift.Double", "Swift.Float":
            return "JSON.Number<\(name)>()"

        default: return "\(name).coder"
        }
    }

    var expression: String {
        let coder = Self.coder(for: type)
        let fallback = absent ?? (type.is(OptionalTypeSyntax.self) ? ".some(nil)" : nil)
        return "JSON.Member(\"\(name)\", \(coder)\(fallback.map { ", absent: \($0)" } ?? ""))"
    }
}
