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
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, keys: Keys = .declared, nulls: Nulls = .written) -> [Self] {
            record.stored.map { name, type, attributes in
                let key = attributes.argument(of: "Named") ?? "\"\(keys == .snake ? name.snake : name)\""
                return Self(name: name, key: key, type: type, absent: attributes.argument(of: "Absent"), nulls: nulls)
            }
        }

        static func coder(for type: TypeSyntax, nulls: Nulls = .written) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) {
                let wrapped = coder(for: optional.wrappedType.trimmed)
                return nulls == .omitted ? "JSON.Optional(\(wrapped), nulls: .omitted)" : "JSON.Optional(\(wrapped))"
            }
            if let array = type.as(ArrayTypeSyntax.self) {
                return "JSON.Array(\(coder(for: array.element.trimmed)))"
            }
            if let dictionary = type.as(DictionaryTypeSyntax.self) {
                if ["String", "Swift.String"].contains(dictionary.key.trimmedDescription) {
                    return "JSON.Dictionary(\(coder(for: dictionary.value.trimmed)))"
                }
                return "JSON.Dictionary(key: \(coder(for: dictionary.key.trimmed)), value: \(coder(for: dictionary.value.trimmed)))"
            }
            let name = type.trimmedDescription
            switch name {
            case "String", "Swift.String": return "JSON.String()"
            case "Bool", "Swift.Bool": return "JSON.Bool()"
            case "Cardinal", "Cardinal.Cardinal": return "JSON.Count()"
            case "JSON", "JSON.JSON": return "JSON.Tree()"

            case "Int", "Int64", "Double", "Swift.Int", "Swift.Int64", "Swift.Double":
                return "JSON.Number<\(name)>()"

            default: return "\(name).coder"
            }
        }

        static func coding(for type: TypeSyntax) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) { return "JSON.Optional<\(coding(for: optional.wrappedType.trimmed))>" }
            if let array = type.as(ArrayTypeSyntax.self) { return "JSON.Array<\(coding(for: array.element.trimmed))>" }
            if let dictionary = type.as(DictionaryTypeSyntax.self) {
                return "JSON.Dictionary<\(coding(for: dictionary.key.trimmed)), \(coding(for: dictionary.value.trimmed))>"
            }
            let name = type.trimmedDescription
            switch name {
            case "String", "Swift.String": return "JSON.String"
            case "Bool", "Swift.Bool": return "JSON.Bool"
            case "Cardinal", "Cardinal.Cardinal": return "JSON.Count"
            case "JSON", "JSON.JSON": return "JSON.Tree"
            case "Int", "Int64", "Double", "Swift.Int", "Swift.Int64", "Swift.Double": return "JSON.Number<\(name)>"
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
            return "JSON.Member(\(key), \(coder)\(fallback.map { ", absent: \($0)" } ?? ""))"
        }
    }
#endif
