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
            let others: [Derivation.Annotation.Name]
            let conversion: Derivation.Annotation.Conversion?
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, named output: String, keys: Keys = .declared, nulls: Nulls = .written) -> [Self] {
            zip(record.stored, record.annotations(in: output)).map { member, annotation in
                Self(
                    name: member.name,
                    key: annotation.name?.key ?? "\"\(keys == .snake ? member.name.snake : member.name)\"",
                    type: member.type,
                    absent: annotation.fallback,
                    nulls: nulls,
                    isRest: member.attributes.marks("Rest"),
                    others: annotation.others,
                    conversion: annotation.conversion
                )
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

        private static func converted(_ type: TypeSyntax, by conversion: Derivation.Annotation.Conversion, nulls: Nulls = .written) -> (coding: String, coder: String) {
            if !conversion.isWhole, let wrapped = type.wrapped {
                let inner = converted(wrapped, by: conversion)
                return ("JSON::JSON.Optional<\(inner.coding)>", "JSON::JSON.Optional(\(inner.coder)\(nulls == .omitted ? ", nulls: .omitted" : ""))")
            }
            if !conversion.isWhole, let element = type.element {
                let inner = converted(element, by: conversion)
                return ("JSON::JSON.Array<\(inner.coding)>", "JSON::JSON.Array(\(inner.coder))")
            }
            let coding = "JSON::JSON.Converted<\(conversion.type)>"
            return (coding, "\(coding)(\(conversion.type).self)")
        }

        var coding: String { conversion.map { Self.converted(type, by: $0).coding } ?? Self.coding(for: type) }

        static func changes(_ type: TypeSyntax) -> Bool {
            guard let member = type.as(MemberTypeSyntax.self), member.name.text == "Change" else { return false }
            return ["JSON", "JSON.JSON", "JSON::JSON"].contains(member.baseType.trimmedDescription)
        }

        var fallback: String? {
            absent ?? (type.is(OptionalTypeSyntax.self) ? ".some(nil)" : Self.changes(type) ? ".kept" : nil)
        }

        var expression: String {
            let coder = conversion.map { Self.converted(type, by: $0, nulls: nulls).coder } ?? Self.coder(for: type, nulls: nulls)
            return "JSON::JSON.Format.Part(.init(\(key)), \(coder))"
        }
    }

    extension AttributeListSyntax {
        func marks(_ name: String) -> Bool {
            contains { $0.as(AttributeSyntax.self)?.attributeName.as(IdentifierTypeSyntax.self)?.name.text == name }
        }
    }
#endif
