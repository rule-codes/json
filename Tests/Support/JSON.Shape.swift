internal import JSON

extension JSON.Shape {

    func admits(_ json: JSON, naming names: [Swift::String: JSON.Shape]) -> Swift::Bool {
        switch self {
        case .any: true
        case .string: json.isString
        case .boolean: json.isBool
        case .integer: json.value.number?.isInteger == true
        case .number: json.isNumber
        case .array(let element): json.array?.allSatisfy { element.admits($0, naming: names) } == true
        case .dictionary(let value): json.object?.allSatisfy { value.admits($0.value, naming: names) } == true
        case .object(let members): json.dictionary.map { object in members.allSatisfy { $0.admits(object, naming: names) } } == true
        case .optional(let wrapped): json.isNull || wrapped.admits(json, naming: names)
        case .choice(let choices): json.value.string.map(choices.contains) == true
        case .union(let shapes): shapes.contains { $0.admits(json, naming: names) }
        case .named(let name, let shape): shape.admits(json, naming: names.merging([name: shape]) { _, new in new })
        case .reference(let name): names[name]?.admits(json, naming: names) == true
        }
    }
}
