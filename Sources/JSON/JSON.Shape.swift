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
    }
}
