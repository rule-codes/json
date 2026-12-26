#if Macros
    import Coder_Macro_Support
    import SwiftSyntax

    extension Macro {
        struct Member {
            let name: String
            let key: String
            let type: TypeSyntax
            let absent: String?
            let nulls: Nulls
            let isRest: Bool
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, keys: Keys = .declared, nulls: Nulls = .written) -> [Self] {
            record.stored.map { name, type, attributes in
                let key = attributes.argument(of: "Named") ?? "\"\(keys == .snake ? name.snake : name)\""
                return Self(name: name, key: key, type: type, absent: attributes.argument(of: "Absent"), nulls: nulls, isRest: attributes.marks("Rest"))
            }
        }

        var restValue: TypeSyntax? {
            guard isRest, let dictionary = type.as(DictionaryTypeSyntax.self),
                ["String", "Swift.String"].contains(dictionary.key.trimmedDescription)
            else { return nil }
            return dictionary.value.trimmed
        }

        static func coder(for type: TypeSyntax, nulls: Nulls = .written) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) {
                let wrapped = coder(for: optional.wrappedType.trimmed)
                return nulls == .omitted ? "JSON::JSON.Optional(\(wrapped), nulls: .omitted)" : "JSON::JSON.Optional(\(wrapped))"
            }
            if let array = type.as(ArrayTypeSyntax.self) {
                return "JSON::JSON.Array(\(coder(for: array.element.trimmed)))"
            }
            if let dictionary = type.as(DictionaryTypeSyntax.self) {
                if ["String", "Swift.String"].contains(dictionary.key.trimmedDescription) {
                    return "JSON::JSON.Dictionary(\(coder(for: dictionary.value.trimmed)))"
                }
                return "JSON::JSON.Dictionary(key: \(coder(for: dictionary.key.trimmed)), value: \(coder(for: dictionary.value.trimmed)))"
            }
            let name = type.trimmedDescription
            switch name {
            case "String", "Swift.String": return "JSON::JSON.String()"
            case "Bool", "Swift.Bool": return "JSON::JSON.Bool()"
            case "Cardinal", "Cardinal.Cardinal": return "JSON::JSON.Count()"
            case "JSON", "JSON.JSON", "JSON::JSON": return "JSON::JSON.Tree()"

            case "Int", "Int64", "Double", "Swift.Int", "Swift.Int64", "Swift.Double":
                return "JSON::JSON.Number<\(name)>()"

            default: return "\(name).coder"
            }
        }

        static func coding(for type: TypeSyntax) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) { return "JSON::JSON.Optional<\(coding(for: optional.wrappedType.trimmed))>" }
            if let array = type.as(ArrayTypeSyntax.self) { return "JSON::JSON.Array<\(coding(for: array.element.trimmed))>" }
            if let dictionary = type.as(DictionaryTypeSyntax.self) {
                return "JSON::JSON.Dictionary<\(coding(for: dictionary.key.trimmed)), \(coding(for: dictionary.value.trimmed))>"
            }
            let name = type.trimmedDescription
            switch name {
            case "String", "Swift.String": return "JSON::JSON.String"
            case "Bool", "Swift.Bool": return "JSON::JSON.Bool"
            case "Cardinal", "Cardinal.Cardinal": return "JSON::JSON.Count"
            case "JSON", "JSON.JSON", "JSON::JSON": return "JSON::JSON.Tree"
            case "Int", "Int64", "Double", "Swift.Int", "Swift.Int64", "Swift.Double": return "JSON::JSON.Number<\(name)>"
            default: return "\(name).Codec"
            }
        }

        static func changes(_ type: TypeSyntax) -> Bool {
            guard let member = type.as(MemberTypeSyntax.self), member.name.text == "Change" else { return false }
            return ["JSON", "JSON.JSON", "JSON::JSON"].contains(member.baseType.trimmedDescription)
        }

        var expression: String {
            let coder = Self.coder(for: type, nulls: nulls)
            let fallback = absent ?? (type.is(OptionalTypeSyntax.self) ? ".some(nil)" : Self.changes(type) ? ".kept" : nil)
            return "JSON::JSON.Member(\(key), \(coder)\(fallback.map { ", absent: \($0)" } ?? ""))"
        }
    }

    extension AttributeListSyntax {
        func marks(_ name: String) -> Bool {
            contains { element in
                guard case .attribute(let attribute) = element else { return false }
                return attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == name
            }
        }
    }
#endif
