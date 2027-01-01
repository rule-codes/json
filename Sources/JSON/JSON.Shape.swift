extension JSON {

    // UNFROZEN: a list of shapes; schema work will add kinds
    public enum Shape: Sendable, Hashable {
        case any
        case string
        case boolean
        case integer
        case number
        indirect case array(Shape)
        indirect case dictionary(Shape)
        case object([Shape.Member])
        indirect case optional(Shape)
        case choice([Swift::String])
        case union([Shape])
        indirect case named(Swift::String, Shape)
        case reference(Swift::String)
    }
}

extension JSON.Shape {

    @inlinable
    public var unnamed: JSON.Shape {
        if case .named(_, let shape) = self { shape } else { self }
    }
}
