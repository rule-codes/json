internal import JSON

extension JSON.Shape.Member {

    func admits(_ object: [Swift::String: JSON], naming names: [Swift::String: JSON.Shape]) -> Swift::Bool {
        object[key].map { shape.admits($0, naming: names) } ?? !isRequired
    }
}
