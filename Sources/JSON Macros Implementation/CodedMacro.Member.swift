import SwiftSyntax

extension CodedMacro {
    struct Member {
        let name: String
        let key: String
        let type: TypeSyntax
        let absent: String?
        let nulls: Nulls
    }
}

extension CodedMacro.Member {
    static func all(of record: StructDeclSyntax, keys: Keys = .declared, nulls: Nulls = .written) -> [Self] {
        record.memberBlock.members.flatMap { member -> [Self] in
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                !variable.modifiers.contains(where: { $0.name.text == "static" })
            else { return [] }
            let absent = Self.argument(of: "Absent", in: variable.attributes)
            let named = Self.argument(of: "Named", in: variable.attributes)
            return variable.bindings.compactMap { binding in
                guard binding.accessorBlock == nil,
                    let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.trimmedDescription,
                    let type = binding.typeAnnotation?.type.trimmed
                else { return nil }
                let key = named ?? (keys == .snake ? Self.snake(name) : "\"\(name)\"")
                return Self(name: name, key: key, type: type, absent: absent, nulls: nulls)
            }
        }
    }

    static func labels(of record: StructDeclSyntax, for members: [Self]) -> [String?] {
        let declared = record.memberBlock.members.lazy
            .compactMap { $0.decl.as(InitializerDeclSyntax.self)?.signature.parameterClause.parameters }
            .first { parameters in
                parameters.count == members.count
                    && zip(parameters, members).allSatisfy { ($0.secondName ?? $0.firstName).text == $1.name }
            }
        guard let declared else { return members.map(\.name) }
        return declared.map { $0.firstName.tokenKind == .wildcard ? nil : $0.firstName.text }
    }

    static func argument(of name: String, in attributes: AttributeListSyntax) -> String? {
        attributes.lazy.compactMap { element -> String? in
            guard case .attribute(let attribute) = element,
                attribute.attributeName.trimmedDescription == name,
                case .argumentList(let arguments) = attribute.arguments
            else { return nil }
            return arguments.first?.expression.trimmedDescription
        }.first
    }

    static func snake(_ name: String) -> String {
        let characters = Array(name)
        var key = ""
        for (index, character) in characters.enumerated() {
            if character.isUppercase, index > 0 {
                let previous = characters[index - 1]
                let next = index + 1 < characters.count ? characters[index + 1] : nil
                if previous.isLowercase || previous.isNumber || (previous.isUppercase && next?.isLowercase == true) {
                    key.append("_")
                }
            }
            key.append(contentsOf: character.lowercased())
        }
        return "\"\(key)\""
    }

    static func coder(for type: TypeSyntax, nulls: Nulls = .written) -> String {
        if let optional = type.as(OptionalTypeSyntax.self) {
            let wrapped = coder(for: optional.wrappedType.trimmed)
            return nulls == .omitted ? "JSON.Optional(\(wrapped), nulls: .omitted)" : "JSON.Optional(\(wrapped))"
        }
        if let array = type.as(ArrayTypeSyntax.self) {
            return "JSON.Array(\(coder(for: array.element.trimmed)))"
        }
        if let dictionary = type.as(DictionaryTypeSyntax.self),
            ["String", "Swift.String"].contains(dictionary.key.trimmedDescription)
        {
            return "JSON.Dictionary(\(coder(for: dictionary.value.trimmed)))"
        }
        let name = type.trimmedDescription
        switch name {
        case "String", "Swift.String": return "JSON.String()"
        case "Bool", "Swift.Bool": return "JSON.Bool()"

        case "Int", "Int64", "Double", "Swift.Int", "Swift.Int64", "Swift.Double":
            return "JSON.Number<\(name)>()"

        default: return "\(name).coder"
        }
    }

    var expression: String {
        let coder = Self.coder(for: type, nulls: nulls)
        let fallback = absent ?? (type.is(OptionalTypeSyntax.self) ? ".some(nil)" : nil)
        return "JSON.Member(\(key), \(coder)\(fallback.map { ", absent: \($0)" } ?? ""))"
    }
}
