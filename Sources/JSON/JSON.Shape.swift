extension JSON {

    // UNFROZEN: a list of shapes; schema work will add kinds
    public indirect enum Shape: Sendable, Hashable {
        case any
        case string
        case boolean
        case integer
        case number
        case array(Shape)
        case dictionary(Shape)
        case object([Shape.Member])
        case optional(Shape)
        case choice([Swift::String])
        case union([Shape])
        case named(Swift::String, Shape)
        case reference(Swift::String)
    }
}

extension JSON.Shape {

    @inlinable
    public var unnamed: JSON.Shape {
        if case .named(_, let shape) = self { shape } else { self }
    }
}
